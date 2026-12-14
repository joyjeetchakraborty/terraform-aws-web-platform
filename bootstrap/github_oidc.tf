# GitHub Actions -> AWS via OIDC: short-lived credentials, no stored keys.

data "aws_partition" "current" {}

locals {
  gh_owner = split("/", var.github_repository)[0]
  gh_repo  = split("/", var.github_repository)[1]
  # GitHub immutable OIDC subject: repo:<owner>@<owner_id>/<repo>@<repo_id>
  gh_sub    = "repo:${local.gh_owner}@${var.github_owner_id}/${local.gh_repo}@${var.github_repository_id}"
  iam_arn   = "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}"
  aws_pol   = "arn:${data.aws_partition.current.partition}:iam::aws:policy"
  env_names = ["dev", "prod"]
}

resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]

  tags = { Name = "github-actions" }
}

# --- Plan role: read-only + state lock files ---------------------------------

data "aws_iam_policy_document" "gh_plan_trust" {
  statement {
    sid     = "GitHubActionsPlan"
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values = [
        "${local.gh_sub}:pull_request",
        "${local.gh_sub}:ref:refs/heads/develop",
        "${local.gh_sub}:ref:refs/heads/main",
      ]
    }
  }
}

resource "aws_iam_role" "gh_plan" {
  name                 = "twp-github-plan"
  description          = "GitHub Actions: terraform plan (read-only) for ${var.github_repository}."
  assume_role_policy   = data.aws_iam_policy_document.gh_plan_trust.json
  max_session_duration = 3600
}

resource "aws_iam_role_policy_attachment" "gh_plan_readonly" {
  role       = aws_iam_role.gh_plan.name
  policy_arn = "${local.aws_pol}/ReadOnlyAccess"
}

data "aws_iam_policy_document" "gh_plan_state_lock" {
  statement {
    sid       = "WriteOnlyLockFiles"
    effect    = "Allow"
    actions   = ["s3:PutObject", "s3:DeleteObject"]
    resources = ["${aws_s3_bucket.state.arn}/*.tflock"]
  }
}

resource "aws_iam_role_policy" "gh_plan_state_lock" {
  name   = "state-lock-files"
  role   = aws_iam_role.gh_plan.id
  policy = data.aws_iam_policy_document.gh_plan_state_lock.json
}

# --- Apply role: only from the protected GitHub environment ------------------

data "aws_iam_policy_document" "gh_apply_trust" {
  statement {
    sid     = "GitHubActionsApplyFromProtectedEnvironment"
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["${local.gh_sub}:environment:${var.ci_apply_environment}"]
    }
  }
}

resource "aws_iam_role" "gh_apply" {
  name                 = "twp-github-apply"
  description          = "GitHub Actions: terraform apply/destroy via protected environment for ${var.github_repository}."
  assume_role_policy   = data.aws_iam_policy_document.gh_apply_trust.json
  max_session_duration = 3600
}

resource "aws_iam_role_policy_attachment" "gh_apply_poweruser" {
  role       = aws_iam_role.gh_apply.name
  policy_arn = "${local.aws_pol}/PowerUserAccess"
}

# PowerUserAccess has no IAM write. Allow only what the modules need, only on
# project roles (twp-dev-*, twp-prod-*), never on the CI roles themselves.
data "aws_iam_policy_document" "gh_apply_iam" {
  statement {
    sid    = "ManageProjectRolesAndProfiles"
    effect = "Allow"
    actions = [
      "iam:CreateRole", "iam:DeleteRole", "iam:GetRole", "iam:UpdateRole",
      "iam:UpdateRoleDescription", "iam:UpdateAssumeRolePolicy",
      "iam:TagRole", "iam:UntagRole", "iam:ListRoleTags",
      "iam:ListAttachedRolePolicies", "iam:ListRolePolicies", "iam:ListInstanceProfilesForRole",
      "iam:CreateInstanceProfile", "iam:DeleteInstanceProfile", "iam:GetInstanceProfile",
      "iam:TagInstanceProfile", "iam:UntagInstanceProfile",
      "iam:AddRoleToInstanceProfile", "iam:RemoveRoleFromInstanceProfile",
    ]
    resources = flatten([
      for e in local.env_names : [
        "${local.iam_arn}:role/twp-${e}-*",
        "${local.iam_arn}:instance-profile/twp-${e}-*",
      ]
    ])
  }

  statement {
    sid       = "AttachOnlyApprovedManagedPolicies"
    effect    = "Allow"
    actions   = ["iam:AttachRolePolicy", "iam:DetachRolePolicy"]
    resources = [for e in local.env_names : "${local.iam_arn}:role/twp-${e}-*"]

    condition {
      test     = "ArnEquals"
      variable = "iam:PolicyARN"
      values = [
        "${local.aws_pol}/AmazonSSMManagedInstanceCore",
        "${local.aws_pol}/service-role/AWSDataLifecycleManagerServiceRole",
      ]
    }
  }

  statement {
    sid       = "PassProjectRolesToEc2AndDlm"
    effect    = "Allow"
    actions   = ["iam:PassRole"]
    resources = [for e in local.env_names : "${local.iam_arn}:role/twp-${e}-*"]

    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = ["ec2.amazonaws.com", "dlm.amazonaws.com"]
    }
  }
}

resource "aws_iam_role_policy" "gh_apply_iam" {
  name   = "scoped-iam-for-project-roles"
  role   = aws_iam_role.gh_apply.id
  policy = data.aws_iam_policy_document.gh_apply_iam.json
}
