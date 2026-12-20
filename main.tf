# Author: Ayomide Olaniran Timothy (@Ayomide9ja)

# Baseline guardrails for an AWS Organization: preventive controls (SCPs),
# an organization-wide audit trail (CloudTrail), detective controls
# (GuardDuty + Security Hub) and continuous configuration checks (AWS Config).
#
# Run this from the management account, or from a delegated administrator
# account for the services that support it. SCPs can only be managed from
# the management account.

module "scps" {
  source = "./modules/scps"
  count  = var.enable_scps ? 1 : 0

  target_ou_ids   = var.target_ou_ids
  allowed_regions = var.allowed_regions
  tags            = local.common_tags
}

module "cloudtrail" {
  source = "./modules/cloudtrail"
  count  = var.enable_cloudtrail ? 1 : 0

  organization_id    = var.organization_id
  log_retention_days = var.log_retention_days
  tags               = local.common_tags
}

module "detection" {
  source = "./modules/detection"
  count  = var.enable_detection ? 1 : 0

  aws_region                 = var.aws_region
  delegated_admin_account_id = var.delegated_admin_account_id
  security_hub_standards     = var.security_hub_standards
  tags                       = local.common_tags
}

module "config" {
  source = "./modules/config"
  count  = var.enable_config ? 1 : 0

  organization_id            = var.organization_id
  delegated_admin_account_id = var.delegated_admin_account_id
  tags                       = local.common_tags
}
