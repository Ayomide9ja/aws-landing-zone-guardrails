# Author: Ayomide Olaniran Timothy (@Ayomide9ja)

variable "organization_id" {
  description = "Organization ID, used for the aggregator authorization."
  type        = string
}

variable "delegated_admin_account_id" {
  description = "Optional delegated administrator account for AWS Config."
  type        = string
  default     = ""
}

variable "managed_rules" {
  description = "Managed Config rules to enable, keyed by rule name with the AWS source identifier as value."
  type        = map(string)
  default = {
    "encrypted-volumes"                     = "ENCRYPTED_VOLUMES"
    "rds-storage-encrypted"                 = "RDS_STORAGE_ENCRYPTED"
    "s3-bucket-public-read-prohibited"      = "S3_BUCKET_PUBLIC_READ_PROHIBITED"
    "s3-bucket-public-write-prohibited"     = "S3_BUCKET_PUBLIC_WRITE_PROHIBITED"
    "s3-bucket-ssl-requests-only"           = "S3_BUCKET_SSL_REQUESTS_ONLY"
    "root-account-mfa-enabled"              = "ROOT_ACCOUNT_MFA_ENABLED"
    "iam-user-mfa-enabled"                  = "IAM_USER_MFA_ENABLED"
    "iam-password-policy"                   = "IAM_PASSWORD_POLICY"
    "cloudtrail-enabled"                    = "CLOUD_TRAIL_ENABLED"
    "guardduty-enabled-centralized"         = "GUARDDUTY_ENABLED_CENTRALIZED"
    "vpc-flow-logs-enabled"                 = "VPC_FLOW_LOGS_ENABLED"
    "restricted-ssh"                        = "INCOMING_SSH_DISABLED"
    "restricted-common-ports"               = "RESTRICTED_INCOMING_TRAFFIC"
    "ec2-imdsv2-check"                      = "EC2_IMDSV2_CHECK"
    "rds-instance-public-access-check"      = "RDS_INSTANCE_PUBLIC_ACCESS_CHECK"
    "secretsmanager-rotation-enabled-check" = "SECRETSMANAGER_ROTATION_ENABLED_CHECK"
  }
}

variable "tags" {
  description = "Tags for Config resources."
  type        = map(string)
  default     = {}
}
