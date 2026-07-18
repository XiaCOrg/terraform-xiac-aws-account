# XIaC AWS account Terraform module

Creates a cross-account AWS IAM role and registers the current AWS account
with XIaC. The default module call has no required variables.

Planned Terraform Registry address:

```hcl
source = "XiaCOrg/xiac-aws-account/aws"
```

The first Registry tag is intentionally held until the XIaC provider and this
module are verified together.

## Zero-variable usage

Provider configurations belong in the root module. Credentials use the normal
AWS credential chain and `XIAC_API_KEY`; the module never accepts API keys.

```hcl
terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
    xiac = {
      source = "DevWingOfficial/xiac"
    }
  }
}

provider "aws" {}
provider "xiac" {}

module "xiac_aws_account" {
  source  = "XiaCOrg/xiac-aws-account/aws"
  version = "~> 1.0"
}
```

The module derives:

- `account_id` from `data.aws_caller_identity.current.account_id`;
- AWS partition from `data.aws_partition.current.partition`;
- STS region from `data.aws_region.current.region` when `sts_region` is empty;
- a client-owned External ID from `random_uuid` when none is supplied;
- the default managed policy ARN for partition-aware AWS `ReadOnlyAccess`.

The XIaC principal defaults to `arn:aws:iam::999999999999:root`.

## Optional overrides

```hcl
module "xiac_aws_account" {
  source  = "XiaCOrg/xiac-aws-account/aws"
  version = "~> 1.0"

  xiac_platform_principal_arn = "arn:aws:iam::888888888888:role/xiac-platform"
  external_id                 = "05ac28bb-968f-40a6-bf17-cd0347163ed8"
  sts_region                  = "eu-west-1"
  regions                     = ["eu-west-1", "us-east-1"]
  role_name                   = "xiac-discovery"
  read_only_policy_arns       = ["arn:aws:iam::aws:policy/SecurityAudit"]
  tags                        = { owner = "platform" }
}
```

| Name | Type | Default | Description |
| --- | --- | --- | --- |
| `xiac_platform_principal_arn` | `string` | `"arn:aws:iam::999999999999:root"` | XIaC AWS principal trusted by the role. |
| `external_id` | `string` | `null` | Client-owned UUID; generated when omitted. |
| `sts_region` | `string` | `""` | STS region; empty inherits the AWS provider region. |
| `regions` | `list(string)` | `[]` | Scan regions; empty lets XIaC resolve enabled regions. |
| `role_name` | `string` | `"xiac-readonly"` | Cross-account IAM role name. |
| `read_only_policy_arns` | `set(string)` | `null` | Managed policies; null uses partition-aware `ReadOnlyAccess`. |
| `tags` | `map(string)` | `{}` | IAM role tags. |

## Outputs

- `account_id`
- `role_arn`
- `external_id`
- `status`
- `sts_region`

No XIaC database UUID is accepted or returned.

## Security

- The same client-owned External ID is placed in the AWS trust policy and XIaC
  registration.
- The role attaches AWS managed `ReadOnlyAccess` by default. Override policy
  ARNs only with managed policies that remain read-only.
- XIaC verifies the role with STS and rejects account-ID mismatches and roles
  proven to allow writes.
- Put XIaC credentials in provider configuration or `XIAC_API_KEY`, never in
  this module or committed variable files.

See [`examples/complete`](examples/complete) for a root-module example.
