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

# XIAC_API_KEY supplies tenant authentication. XIAC_ENDPOINT optionally
# selects a non-production platform URL.
provider "xiac" {}

module "xiac_aws_account" {
  #checkov:skip=CKV_TF_1:Registry consumers pin a semantic version constraint.
  source  = "XiaCOrg/xiac-aws-account/aws"
  version = "~> 1.0"
}
