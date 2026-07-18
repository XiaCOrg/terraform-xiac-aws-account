mock_provider "aws" {
  mock_data "aws_region" {
    defaults = {
      region = "eu-west-1"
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

mock_provider "xiac" {
  mock_resource "xiac_aws_account" {
    defaults = {
      id         = "provider-created-by-xiac"
      account_id = "123456789012"
      status     = "connected"
    }
  }
}

run "inherits_configured_aws_provider_region" {
  command = plan

  variables {
    xiac_platform_principal_arn = "arn:aws:iam::999999999999:root"
  }

  assert {
    condition     = output.sts_region == "eu-west-1"
    error_message = "Empty sts_region must inherit data.aws_region.current.region."
  }

  assert {
    condition     = output.external_id == "61b43604-9d0b-4822-bdaa-00a7e1edb2b5"
    error_message = "Standalone onboarding must expose the module-generated External ID."
  }

  assert {
    condition     = aws_iam_role.xiac.name == "xiac-readonly"
    error_message = "The default role name must remain xiac-readonly."
  }
}

run "rejects_partial_adoption" {
  command = plan

  variables {
    xiac_platform_principal_arn = "arn:aws:iam::999999999999:root"
    provider_id                 = "61b43604-9d0b-4822-bdaa-00a7e1edb2b5"
  }

  expect_failures = [xiac_aws_account.this]
}

run "uses_supplied_adoption_values" {
  command = plan

  variables {
    xiac_platform_principal_arn = "arn:aws:iam::999999999999:root"
    provider_id                 = "61b43604-9d0b-4822-bdaa-00a7e1edb2b5"
    external_id                 = "05ac28bb-968f-40a6-bf17-cd0347163ed8"
    sts_region                  = "ap-southeast-2"
    regions                     = ["ap-southeast-2", "us-east-1"]
    role_name                   = "xiac-discovery"
  }

  assert {
    condition     = output.provider_id == "61b43604-9d0b-4822-bdaa-00a7e1edb2b5"
    error_message = "Adoption must preserve the supplied provider ID."
  }

  assert {
    condition     = output.external_id == "05ac28bb-968f-40a6-bf17-cd0347163ed8"
    error_message = "Adoption must preserve the supplied External ID."
  }

  assert {
    condition     = output.sts_region == "ap-southeast-2"
    error_message = "An explicit sts_region must override the AWS provider region."
  }
}
