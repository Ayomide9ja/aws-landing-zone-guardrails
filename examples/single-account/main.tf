# Author: Ayomide Olaniran Timothy (@Ayomide9ja)
#
# Minimal wiring for trying the guardrails in a small organization.
# Replace the placeholder IDs, then: terraform init && terraform plan

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "eu-west-1"
}

module "guardrails" {
  source = "../../"

  aws_region      = "eu-west-1"
  organization_id = "o-example12345"

  # Sandbox OU only, until the SCPs have soaked.
  target_ou_ids   = ["ou-example-sandbox"]
  allowed_regions = ["eu-west-1", "us-east-1"]

  security_hub_standards = ["cis", "fsbp"]
  log_retention_days     = 400
}

output "scp_ids" {
  value = module.guardrails.scp_ids
}

output "cloudtrail_bucket" {
  value = module.guardrails.cloudtrail_bucket
}
