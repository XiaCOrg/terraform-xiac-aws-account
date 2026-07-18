# This test uses the real XIaC provider binary and mocks only AWS and random.
# It catches interface drift between the module and xiac_aws_account without
# contacting AWS or creating infrastructure.
mock_provider "aws" {
  mock_data "aws_region" {
    defaults = {
      region = "eu-west-1"
    }
  }

  mock_data "aws_partition" {
    defaults = {
      partition = "aws"
    }
  }

  mock_data "aws_caller_identity" {
    defaults = {
      account_id = "123456789012"
      arn        = "arn:aws:iam::123456789012:user/test"
      user_id    = "AIDATEST"
    }
  }

  mock_resource "aws_iam_role" {
    defaults = {
      arn = "arn:aws:iam::123456789012:role/xiac-readonly"
      id  = "xiac-readonly"
    }
  }
}

mock_provider "random" {
  mock_resource "random_uuid" {
    defaults = {
      result = "61b43604-9d0b-4822-bdaa-00a7e1edb2b5"
    }
  }
}

run "scope_native_provider_contract" {
  command = plan

  assert {
    condition     = xiac_aws_account.this.account_id == "123456789012"
    error_message = "The module must pass the provider-native AWS account identity."
  }

  assert {
    condition     = xiac_aws_account.this.external_id == "61b43604-9d0b-4822-bdaa-00a7e1edb2b5"
    error_message = "The module and real provider must share the client-owned External ID."
  }

  assert {
    condition     = xiac_aws_account.this.sts_region == "eu-west-1"
    error_message = "The module must pass its resolved STS region to the real provider."
  }
}
