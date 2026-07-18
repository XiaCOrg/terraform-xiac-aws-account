output "provider_id" {
  value       = module.xiac_aws_account.provider_id
  description = "XIaC provider ID."
}

output "external_id" {
  value       = module.xiac_aws_account.external_id
  description = "Client-owned External ID."
}

output "role_arn" {
  value       = module.xiac_aws_account.role_arn
  description = "XIaC discovery role ARN."
}

output "account_id" {
  value       = module.xiac_aws_account.account_id
  description = "AWS account ID discovered by XIaC."
}
