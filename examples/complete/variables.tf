variable "xiac_api_key" {
  type        = string
  sensitive   = true
  description = "Tenant API key for the XIaC provider. Prefer setting XIAC_API_KEY."
}

variable "xiac_platform_principal_arn" {
  type        = string
  description = "Real AWS principal ARN published by XIaC."
}

variable "aws_region" {
  type        = string
  default     = "us-east-1"
  description = "Region configured on the root AWS provider."
}

variable "sts_region" {
  type        = string
  default     = ""
  description = "STS region override. Empty inherits aws_region through the AWS provider."
}

variable "regions" {
  type        = list(string)
  default     = []
  description = "AWS regions XIaC scans."
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Tags applied to the XIaC IAM role."
}
