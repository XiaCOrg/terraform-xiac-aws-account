variable "xiac_platform_principal_arn" {
  type        = string
  description = "AWS principal ARN published by XIaC and trusted to assume the discovery role."

  validation {
    condition     = can(regex("^arn:(aws|aws-us-gov|aws-cn):iam::[0-9]{12}:(root|role/.+)$", var.xiac_platform_principal_arn))
    error_message = "xiac_platform_principal_arn must be an AWS account root or IAM role ARN."
  }
}

variable "provider_id" {
  type        = string
  default     = null
  nullable    = true
  description = "Existing tenant-scoped XIaC provider ID created by app onboarding. Set with external_id to adopt it."

  validation {
    condition     = var.provider_id == null || can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.provider_id))
    error_message = "provider_id must be null or a UUID."
  }
}

variable "external_id" {
  type        = string
  default     = null
  nullable    = true
  description = "Client-owned External ID. Set with provider_id for adoption; omit both for standalone creation."

  validation {
    condition     = var.external_id == null || can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", var.external_id))
    error_message = "external_id must be null or a UUID."
  }
}

variable "sts_region" {
  type        = string
  default     = ""
  description = "AWS region XIaC uses for STS AssumeRole. Empty inherits the configured AWS provider region."

  validation {
    condition     = trimspace(var.sts_region) == "" || can(regex("^[a-z]{2}(-gov)?-[a-z]+-[0-9]+$", var.sts_region))
    error_message = "sts_region must be empty or a valid AWS region identifier."
  }
}

variable "regions" {
  type        = list(string)
  default     = []
  description = "AWS regions XIaC scans. Empty lets XIaC resolve enabled regions; this is independent from sts_region."

  validation {
    condition     = alltrue([for region in var.regions : can(regex("^[a-z]{2}(-gov)?-[a-z]+-[0-9]+$", region))])
    error_message = "Every regions entry must be a valid AWS region identifier."
  }
}

variable "role_name" {
  type        = string
  default     = "xiac-readonly"
  description = "Name of the cross-account AWS IAM discovery role."

  validation {
    condition     = length(var.role_name) >= 1 && length(var.role_name) <= 64 && can(regex("^[A-Za-z0-9+=,.@_-]+$", var.role_name))
    error_message = "role_name must be 1-64 characters using AWS IAM role-name characters."
  }
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Tags applied to the XIaC AWS IAM role."
}
