variable "xiac_platform_principal_arn" {
  type        = string
  description = "AWS principal ARN published by XIaC and trusted to assume the discovery role."
  default     = "arn:aws:iam::999999999999:root"

  validation {
    condition     = can(regex("^arn:(aws|aws-us-gov|aws-cn):iam::[0-9]{12}:(root|role/.+)$", var.xiac_platform_principal_arn))
    error_message = "xiac_platform_principal_arn must be an AWS account root or IAM role ARN."
  }
}

variable "external_id" {
  type        = string
  default     = null
  nullable    = true
  description = "Client-owned External ID. Omit to generate a UUID inside the module."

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

variable "read_only_policy_arns" {
  type        = set(string)
  default     = null
  nullable    = true
  description = "Managed policy ARNs attached to the XIaC role. Null uses partition-aware AWS ReadOnlyAccess."

  validation {
    condition = var.read_only_policy_arns == null || (
      length(var.read_only_policy_arns) > 0 && alltrue([
        for arn in var.read_only_policy_arns : can(regex("^arn:(aws|aws-us-gov|aws-cn):iam::(aws|[0-9]{12}):policy/.+$", arn))
      ])
    )
    error_message = "read_only_policy_arns must be null or a non-empty set of IAM managed policy ARNs."
  }
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Tags applied to the XIaC AWS IAM role."
}
