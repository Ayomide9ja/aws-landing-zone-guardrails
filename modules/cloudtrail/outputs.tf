# Author: Ayomide Olaniran Timothy (@Ayomide9ja)

output "trail_arn" {
  description = "ARN of the organization trail."
  value       = aws_cloudtrail.organization.arn
}

output "bucket_name" {
  description = "Bucket receiving the organization trail logs."
  value       = aws_s3_bucket.logs.id
}

output "kms_key_arn" {
  description = "KMS key encrypting the trail logs."
  value       = aws_kms_key.cloudtrail.arn
}
