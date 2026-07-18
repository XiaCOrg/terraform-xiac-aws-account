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

mock_provider "xiac" {
  mock_resource "xiac_aws_account" {
    defaults = {
      status = "connected"
    }
  }
}

run "zero_variable_default" {
  command = plan

  assert {
    condition     = output.account_id == "123456789012"
    error_message = "The module must derive account_id from the active AWS provider."
  }

  assert {
    condition     = output.sts_region == "eu-west-1"
    error_message = "Empty sts_region must inherit the AWS provider region."
  }

  assert {
    condition     = output.external_id == "61b43604-9d0b-4822-bdaa-00a7e1edb2b5"
    error_message = "The zero-variable module must generate a client-owned External ID."
  }

  assert {
    condition     = aws_iam_role.xiac.name == "xiac-readonly"
    error_message = "The default role name must remain xiac-readonly."
  }

  assert {
    condition     = jsondecode(aws_iam_role.xiac.assume_role_policy).Statement[0].Principal.AWS == "arn:aws:iam::999999999999:root"
    error_message = "The zero-variable module must trust the published XIaC principal."
  }

  assert {
    condition     = one(values(aws_iam_role_policy_attachment.read_only)).policy_arn == "arn:aws:iam::aws:policy/ReadOnlyAccess"
    error_message = "The zero-variable module must attach AWS ReadOnlyAccess."
  }
}

run "optional_overrides" {
  command = plan

  variables {
    xiac_platform_principal_arn = "arn:aws:iam::888888888888:role/xiac-platform"
    external_id                 = "05ac28bb-968f-40a6-bf17-cd0347163ed8"
    sts_region                  = "ap-southeast-2"
    regions                     = ["ap-southeast-2", "us-east-1"]
    role_name                   = "xiac-discovery"
    read_only_policy_arns = [
      "arn:aws:iam::aws:policy/SecurityAudit",
      "arn:aws:iam::aws:policy/job-function/ViewOnlyAccess",
    ]
    tags = {
      owner = "platform"
    }
  }

  assert {
    condition     = output.external_id == "05ac28bb-968f-40a6-bf17-cd0347163ed8"
    error_message = "An explicit External ID must override generation."
  }

  assert {
    condition     = output.sts_region == "ap-southeast-2"
    error_message = "An explicit STS region must override the provider region."
  }

  assert {
    condition     = aws_iam_role.xiac.name == "xiac-discovery"
    error_message = "An explicit role name must be honored."
  }

  assert {
    condition = toset([
      for attachment in values(aws_iam_role_policy_attachment.read_only) : attachment.policy_arn
      ]) == toset([
      "arn:aws:iam::aws:policy/SecurityAudit",
      "arn:aws:iam::aws:policy/job-function/ViewOnlyAccess",
    ])
    error_message = "Explicit read-only policy ARNs must replace the default."
  }
}
