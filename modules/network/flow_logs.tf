# VPC flow logs to S3: no CloudWatch Logs ingestion cost and no IAM role needed.
data "aws_caller_identity" "flow_logs" {}
data "aws_region" "flow_logs" {}
data "aws_partition" "flow_logs" {}

locals {
  fl_account = data.aws_caller_identity.flow_logs.account_id
  fl_region  = data.aws_region.flow_logs.region
  fl_bucket  = "${var.name}-flow-logs-${local.fl_account}-${local.fl_region}"
  fl_count   = var.enable_flow_logs ? 1 : 0
}

resource "aws_s3_bucket" "flow_logs" {
  #checkov:skip=CKV2_AWS_62:Event notifications not needed for a log archive
  #checkov:skip=CKV_AWS_144:Cross-region replication out of scope for cost
  #checkov:skip=CKV_AWS_18:Access logging of a log bucket would recurse; not needed for a demo
  #checkov:skip=CKV_AWS_145:SSE-S3 by design (no KMS key costs)
  count         = local.fl_count
  bucket        = local.fl_bucket
  force_destroy = var.flow_logs_force_destroy
  tags          = { Name = "${var.name}-flow-logs" }
}

resource "aws_s3_bucket_ownership_controls" "flow_logs" {
  count  = local.fl_count
  bucket = aws_s3_bucket.flow_logs[0].id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "flow_logs" {
  count                   = local.fl_count
  bucket                  = aws_s3_bucket.flow_logs[0].id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "flow_logs" {
  count  = local.fl_count
  bucket = aws_s3_bucket.flow_logs[0].id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "flow_logs" {
  count  = local.fl_count
  bucket = aws_s3_bucket.flow_logs[0].id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "flow_logs" {
  count  = local.fl_count
  bucket = aws_s3_bucket.flow_logs[0].id

  rule {
    id     = "expire-flow-logs"
    status = "Enabled"
    filter {}

    expiration {
      days = var.flow_logs_retention_days
    }
    noncurrent_version_expiration {
      noncurrent_days = 7
    }
    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  depends_on = [aws_s3_bucket_versioning.flow_logs]
}

data "aws_iam_policy_document" "flow_logs" {
  count = local.fl_count

  statement {
    sid       = "AWSLogDeliveryWrite"
    actions   = ["s3:PutObject"]
    resources = ["${aws_s3_bucket.flow_logs[0].arn}/AWSLogs/${local.fl_account}/*"]

    principals {
      type        = "Service"
      identifiers = ["delivery.logs.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "s3:x-amz-acl"
      values   = ["bucket-owner-full-control"]
    }
    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [local.fl_account]
    }
    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = ["arn:${data.aws_partition.flow_logs.partition}:logs:${local.fl_region}:${local.fl_account}:*"]
    }
  }

  statement {
    sid       = "AWSLogDeliveryAclCheck"
    actions   = ["s3:GetBucketAcl"]
    resources = [aws_s3_bucket.flow_logs[0].arn]

    principals {
      type        = "Service"
      identifiers = ["delivery.logs.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [local.fl_account]
    }
    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = ["arn:${data.aws_partition.flow_logs.partition}:logs:${local.fl_region}:${local.fl_account}:*"]
    }
  }

  statement {
    sid       = "DenyInsecureTransport"
    effect    = "Deny"
    actions   = ["s3:*"]
    resources = [aws_s3_bucket.flow_logs[0].arn, "${aws_s3_bucket.flow_logs[0].arn}/*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }
    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "flow_logs" {
  count  = local.fl_count
  bucket = aws_s3_bucket.flow_logs[0].id
  policy = data.aws_iam_policy_document.flow_logs[0].json

  depends_on = [aws_s3_bucket_public_access_block.flow_logs]
}

resource "aws_flow_log" "this" {
  count                    = local.fl_count
  vpc_id                   = aws_vpc.this.id
  traffic_type             = var.flow_logs_traffic_type
  log_destination_type     = "s3"
  log_destination          = aws_s3_bucket.flow_logs[0].arn
  max_aggregation_interval = 600

  destination_options {
    file_format        = "plain-text"
    per_hour_partition = true
  }

  tags = { Name = "${var.name}-vpc-flow-log" }

  # The bucket policy must exist first, or AWS tries to add its own.
  depends_on = [aws_s3_bucket_policy.flow_logs]
}
