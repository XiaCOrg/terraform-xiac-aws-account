data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}
data "aws_region" "current" {}

resource "random_uuid" "external_id" {
  count = var.external_id == null ? 1 : 0
}

locals {
  account_id  = data.aws_caller_identity.current.account_id
  external_id = var.external_id != null ? var.external_id : random_uuid.external_id[0].result
  sts_region  = trimspace(var.sts_region) != "" ? var.sts_region : data.aws_region.current.region

  default_read_only_policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/ReadOnlyAccess"
  read_only_policy_arns = var.read_only_policy_arns != null ? var.read_only_policy_arns : toset([
    local.default_read_only_policy_arn,
  ])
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

resource "aws_iam_role_policy_attachment" "read_only" {
  for_each = local.read_only_policy_arns

  role       = aws_iam_role.xiac.name
  policy_arn = each.value
}

resource "xiac_aws_account" "this" {
  account_id  = local.account_id
  iam_role    = aws_iam_role.xiac.arn
  external_id = local.external_id
  sts_region  = local.sts_region
  regions     = var.regions
  readonly    = true

  depends_on = [aws_iam_role_policy_attachment.read_only]
}
