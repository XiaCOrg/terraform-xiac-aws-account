terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.6"
    }
    xiac = {
      source  = "DevWingOfficial/xiac"
      version = ">= 1.0"
    }
  }
}
