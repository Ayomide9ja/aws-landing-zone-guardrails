# Author: Ayomide Olaniran Timothy (@Ayomide9ja)

output "guardduty_detector_id" {
  description = "GuardDuty detector ID in the home region."
  value       = aws_guardduty_detector.this.id
}
