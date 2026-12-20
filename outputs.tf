# Author: Ayomide Olaniran Timothy (@Ayomide9ja)

output "scp_ids" {
  description = "Map of SCP name to policy ID (empty when SCPs are disabled)."
  value       = var.enable_scps ? module.scps[0].policy_ids : {}
}

output "cloudtrail_trail_arn" {
  description = "ARN of the organization CloudTrail trail."
  value       = var.enable_cloudtrail ? module.cloudtrail[0].trail_arn : null
}

output "cloudtrail_bucket" {
  description = "S3 bucket receiving organization CloudTrail logs."
  value       = var.enable_cloudtrail ? module.cloudtrail[0].bucket_name : null
}

output "guardduty_detector_id" {
  description = "GuardDuty detector ID in the home region."
  value       = var.enable_detection ? module.detection[0].guardduty_detector_id : null
}

output "config_rule_names" {
  description = "AWS Config managed rules enabled by this stack."
  value       = var.enable_config ? module.config[0].rule_names : []
}
