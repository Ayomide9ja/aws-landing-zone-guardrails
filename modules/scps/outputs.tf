# Author: Ayomide Olaniran Timothy (@Ayomide9ja)

output "policy_ids" {
  description = "Map of SCP name to policy ID."
  value       = { for name, p in aws_organizations_policy.this : name => p.id }
}
