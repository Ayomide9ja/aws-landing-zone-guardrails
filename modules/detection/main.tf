# Author: Ayomide Olaniran Timothy (@Ayomide9ja)

# Detective controls: GuardDuty for threat detection, Security Hub as the
# single pane that aggregates findings and scores the account against CIS /
# AWS Foundational Security Best Practices.
#
# Note on regions: GuardDuty and Security Hub are regional. This module
# enables them in the home region and turns on organization auto-enable so
# new member accounts are enrolled automatically; repeat the detector +
# Security Hub resources per region (or use a StackSet) for full coverage.

resource "aws_guardduty_detector" "this" {
  enable                       = true
  finding_publishing_frequency = "FIFTEEN_MINUTES"

  datasources {
    s3_logs {
      enable = true
    }
    kubernetes {
      audit_logs {
        enable = true
      }
    }
    malware_protection {
      scan_ec2_instance_with_findings {
        ebs_volumes {
          enable = true
        }
      }
    }
  }

  tags = var.tags
}

resource "aws_guardduty_organization_admin_account" "this" {
  count = var.delegated_admin_account_id == "" ? 0 : 1

  admin_account_id = var.delegated_admin_account_id
}

resource "aws_guardduty_organization_configuration" "this" {
  detector_id                      = aws_guardduty_detector.this.id
  auto_enable_organization_members = "ALL"

  datasources {
    s3_logs {
      auto_enable = true
    }
    kubernetes {
      audit_logs {
        auto_enable = true
      }
    }
    malware_protection {
      scan_ec2_instance_with_findings {
        ebs_volumes {
          auto_enable = true
        }
      }
    }
  }
}

resource "aws_securityhub_account" "this" {
  enable_default_standards = false
}

locals {
  standard_arns = {
    cis  = "arn:aws:securityhub:${var.aws_region}::standards/cis-aws-foundations-benchmark/v/1.4.0"
    fsbp = "arn:aws:securityhub:${var.aws_region}::standards/aws-foundational-security-best-practices/v/1.0.0"
    pci  = "arn:aws:securityhub:${var.aws_region}::standards/pci-dss/v/3.2.1"
  }
}

resource "aws_securityhub_standards_subscription" "this" {
  for_each = toset(var.security_hub_standards)

  standards_arn = local.standard_arns[each.key]

  depends_on = [aws_securityhub_account.this]
}

resource "aws_securityhub_organization_admin_account" "this" {
  count = var.delegated_admin_account_id == "" ? 0 : 1

  admin_account_id = var.delegated_admin_account_id

  depends_on = [aws_securityhub_account.this]
}

resource "aws_securityhub_organization_configuration" "this" {
  auto_enable = true

  depends_on = [aws_securityhub_account.this]
}
