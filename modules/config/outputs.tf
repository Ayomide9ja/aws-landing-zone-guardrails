# Author: Ayomide Olaniran Timothy (@Ayomide9ja)

output "rule_names" {
  description = "Names of the managed Config rules enabled."
  value       = sort(keys(aws_config_config_rule.managed))
}

output "recorder_name" {
  description = "Configuration recorder name."
  value       = aws_config_configuration_recorder.this.name
}
