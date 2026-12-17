data "aws_caller_identity" "current" {}

resource "aws_sns_topic" "alarms" {
  #checkov:skip=CKV_AWS_26:CloudWatch alarms cannot publish to a topic encrypted with the AWS-managed aws/sns key; a customer-managed KMS key is out of scope for cost
  name = "${var.name}-alarms"
}

data "aws_iam_policy_document" "alarms_topic" {
  statement {
    sid       = "AllowCloudWatchAlarms"
    actions   = ["sns:Publish"]
    resources = [aws_sns_topic.alarms.arn]

    principals {
      type        = "Service"
      identifiers = ["cloudwatch.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }

  statement {
    sid       = "DenyInsecureTransport"
    effect    = "Deny"
    actions   = ["sns:Publish"]
    resources = [aws_sns_topic.alarms.arn]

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

resource "aws_sns_topic_policy" "alarms" {
  arn    = aws_sns_topic.alarms.arn
  policy = data.aws_iam_policy_document.alarms_topic.json
}

resource "aws_sns_topic_subscription" "email" {
  count     = var.alarm_email == null ? 0 : 1
  topic_arn = aws_sns_topic.alarms.arn
  protocol  = "email"
  endpoint  = var.alarm_email
}

# Status checks are published every minute for free, even with basic monitoring.
# t3 already has simplified automatic recovery, so this alarm only notifies.
resource "aws_cloudwatch_metric_alarm" "status_check" {
  alarm_name          = "${var.name}-ec2-status-check"
  alarm_description   = "EC2 instance or system status check failed."
  namespace           = "AWS/EC2"
  metric_name         = "StatusCheckFailed"
  dimensions          = { InstanceId = var.instance_id }
  statistic           = "Maximum"
  period              = 60
  evaluation_periods  = 2
  threshold           = 1
  comparison_operator = "GreaterThanOrEqualToThreshold"
  treat_missing_data  = "missing"
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
}

# Basic monitoring = 5-minute CPU datapoints.
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "${var.name}-ec2-cpu-high"
  alarm_description   = "Average CPU above ${var.cpu_high_threshold}% for 15 minutes."
  namespace           = "AWS/EC2"
  metric_name         = "CPUUtilization"
  dimensions          = { InstanceId = var.instance_id }
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 3
  threshold           = var.cpu_high_threshold
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "missing"
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]
}

# cpu_credits = "standard": the instance is throttled to baseline when credits run out.
# t3 starts with 0 credits, so balance alone would alarm after every launch.
# Alarm only when the balance is low AND the CPU is above baseline (credits are being spent).
resource "aws_cloudwatch_metric_alarm" "cpu_credit_low" {
  alarm_name          = "${var.name}-ec2-cpu-credit-low"
  alarm_description   = "CPU credits below ${var.cpu_credit_low_threshold} while CPU is above the ${var.cpu_baseline_percent}% baseline; throttling is near."
  comparison_operator = "GreaterThanOrEqualToThreshold"
  threshold           = 1
  evaluation_periods  = 2
  treat_missing_data  = "missing"
  alarm_actions       = [aws_sns_topic.alarms.arn]
  ok_actions          = [aws_sns_topic.alarms.arn]

  metric_query {
    id          = "throttle_risk"
    expression  = "IF(credits < ${var.cpu_credit_low_threshold} AND cpu > ${var.cpu_baseline_percent}, 1, 0)"
    label       = "Throttling risk (1 = yes)"
    return_data = true
  }

  metric_query {
    id = "credits"
    metric {
      namespace   = "AWS/EC2"
      metric_name = "CPUCreditBalance"
      dimensions  = { InstanceId = var.instance_id }
      period      = 300
      stat        = "Minimum"
    }
  }

  metric_query {
    id = "cpu"
    metric {
      namespace   = "AWS/EC2"
      metric_name = "CPUUtilization"
      dimensions  = { InstanceId = var.instance_id }
      period      = 300
      stat        = "Average"
    }
  }
}
