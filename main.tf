data "aws_region" "current" {}

resource "random_uuid" "external_id" {
  count = var.external_id == null ? 1 : 0
}

locals {
  external_id = var.external_id != null ? var.external_id : random_uuid.external_id[0].result
  sts_region  = trimspace(var.sts_region) != "" ? var.sts_region : data.aws_region.current.region

  discovery_actions = [
    "ec2:DescribeInstances",
    "ec2:DescribeInternetGateways",
    "ec2:DescribeNatGateways",
    "ec2:DescribeRegions",
    "ec2:DescribeRouteTables",
    "ec2:DescribeSecurityGroups",
    "ec2:DescribeSubnets",
    "ec2:DescribeVpcs",
    "iam:ListAccountAliases",
    "s3:GetBucketLocation",
    "s3:GetBucketTagging",
    "s3:ListAllMyBuckets",
    "sts:GetCallerIdentity",
  ]
}

resource "aws_iam_role" "xiac" {
  name = var.role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "XIaCAssumeRole"
        Effect = "Allow"
        Principal = {
          AWS = var.xiac_platform_principal_arn
        }
        Action = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "sts:ExternalId" = local.external_id
          }
        }
      }
    ]
  })

  tags = var.tags
}

resource "aws_iam_role_policy" "discovery" {
  #checkov:skip=CKV_AWS_355:XIaC discovers resources not known before the scan; these explicit read-only list, describe, and get actions require account-wide scope.
  name = "${var.role_name}-discovery"
  role = aws_iam_role.xiac.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "XIaCReadOnlyDiscovery"
        Effect   = "Allow"
        Action   = local.discovery_actions
        Resource = "*"
      }
    ]
  })
}

resource "xiac_aws_account" "this" {
  provider_id = var.provider_id
  iam_role    = aws_iam_role.xiac.arn
  external_id = local.external_id
  sts_region  = local.sts_region
  regions     = var.regions
  readonly    = true

  depends_on = [aws_iam_role_policy.discovery]

  lifecycle {
    precondition {
      condition     = (var.provider_id == null) == (var.external_id == null)
      error_message = "provider_id and external_id must either both be set for adoption or both be null for standalone creation."
    }
  }
}
