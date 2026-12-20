# Author: Ayomide Olaniran Timothy (@Ayomide9ja)

variable "organization_id" {
  description = "Organization ID used to scope the log bucket policy."
  type        = string
}

variable "log_retention_days" {
  description = "Days before CloudTrail logs expire from S3."
  type        = number
  default     = 400
}

variable "tags" {
  description = "Tags for trail resources."
  type        = map(string)
  default     = {}
}
