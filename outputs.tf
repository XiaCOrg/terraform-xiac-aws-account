output "provider_id" {
  description = "Tenant-scoped XIaC provider ID created or adopted by this module."
  value       = var.provider_id != null ? var.provider_id : xiac_aws_account.this.id
}

output "role_arn" {
  description = "ARN of the least-privilege AWS IAM role XIaC assumes."
  value       = aws_iam_role.xiac.arn
}

output "external_id" {
  description = "Client-owned External ID registered with XIaC and placed in the AWS trust policy."
  value       = local.external_id
}

output "account_id" {
  description = "AWS account ID discovered by XIaC after connection."
  value       = xiac_aws_account.this.account_id
}

output "status" {
  description = "Current XIaC AWS account connection status."
  value       = xiac_aws_account.this.status
}

output "sts_region" {
  description = "Effective AWS region XIaC uses for STS AssumeRole."
  value       = local.sts_region
}
