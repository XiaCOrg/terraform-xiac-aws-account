output "external_id" {
  value       = module.xiac_aws_account.external_id
  description = "Client-owned External ID."
}

output "role_arn" {
  value       = module.xiac_aws_account.role_arn
  description = "XIaC read-only discovery role ARN."
}

output "account_id" {
  value       = module.xiac_aws_account.account_id
  description = "AWS account ID registered with XIaC."
}

output "status" {
  value       = module.xiac_aws_account.status
  description = "Current XIaC connection status."
}
