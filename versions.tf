# Author: Ayomide Olaniran Timothy (@Ayomide9ja)

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Remote state is intentionally left to the caller: a landing zone should
  # keep its state in the management (or a dedicated log/archive) account.
  # See examples/single-account for a starting point and uncomment a backend
  # block like the one below in your own root module.
  #
  # backend "s3" {
  #   bucket         = "my-org-tfstate"
  #   key            = "landing-zone-guardrails/terraform.tfstate"
  #   region         = "eu-west-1"
  #   dynamodb_table = "my-org-tfstate-locks"
  #   encrypt        = true
  # }
}
