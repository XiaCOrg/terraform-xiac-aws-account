terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
    xiac = {
      source  = "DevWingOfficial/xiac"
      version = ">= 1.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

provider "xiac" {
  api_key = var.xiac_api_key
}

module "xiac_aws_account" {
  #checkov:skip=CKV_TF_1:Public Registry consumers use a semantic version constraint rather than a Git commit hash.
  source  = "XiaCOrg/xiac-aws-account/aws"
  version = "~> 1.0"

  xiac_platform_principal_arn = var.xiac_platform_principal_arn
  sts_region                  = var.sts_region
  regions                     = var.regions
  tags                        = var.tags
}
