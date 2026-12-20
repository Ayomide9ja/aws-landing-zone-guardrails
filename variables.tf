# Author: Ayomide Olaniran Timothy (@Ayomide9ja)

variable "aws_region" {
  description = "Home region for the organization trail, Config aggregator and Security Hub. GuardDuty/Security Hub should also be enabled per-region in member accounts; see README."
  type        = string
  default     = "eu-west-1"
}

variable "organization_id" {
  description = "AWS Organizations organization ID (o-xxxxxxxxxx). Used to scope bucket policies to your org."
  type        = string

  validation {
    condition     = can(regex("^o-[a-z0-9]{10,32}$", var.organization_id))
    error_message = "organization_id must look like o-xxxxxxxxxx."
  }
}

variable "target_ou_ids" {
  description = "Organizational unit IDs the SCPs attach to. Attach to a sandbox OU first, then widen."
  type        = list(string)
  default     = []
}

variable "allowed_regions" {
  description = "Regions member accounts may use. An empty list disables the region-deny SCP. Global services (IAM, Organizations, Route 53, CloudFront, STS) are exempted in the policy."
  type        = list(string)
  default     = []
}

variable "enable_scps" {
  description = "Create and attach the baseline SCPs. Requires running from the management account."
  type        = bool
  default     = true
}

variable "enable_cloudtrail" {
  description = "Create the organization CloudTrail trail and its log bucket/KMS key."
  type        = bool
  default     = true
}

variable "enable_detection" {
  description = "Enable GuardDuty and Security Hub (organization admin + auto-enable where supported)."
  type        = bool
  default     = true
}

variable "enable_config" {
  description = "Enable AWS Config recorder, managed rules and (optionally) an organization aggregator."
  type        = bool
  default     = true
}

variable "delegated_admin_account_id" {
  description = "Account ID to register as delegated administrator for GuardDuty/Security Hub/Config. Leave empty to administer from the management account."
  type        = string
  default     = ""
}

variable "log_retention_days" {
  description = "Days to keep CloudTrail logs in S3 before expiry (after transitioning to Glacier Instant Retrieval)."
  type        = number
  default     = 400

  validation {
    condition     = var.log_retention_days >= 90
    error_message = "Keep at least 90 days of audit logs; CIS expects a year or more for production."
  }
}

variable "security_hub_standards" {
  description = "Security Hub standards to subscribe to, as short keys: cis, fsbp, pci."
  type        = list(string)
  default     = ["cis", "fsbp"]

  validation {
    condition     = alltrue([for s in var.security_hub_standards : contains(["cis", "fsbp", "pci"], s)])
    error_message = "security_hub_standards entries must be one of: cis, fsbp, pci."
  }
}

variable "tags" {
  description = "Extra tags merged into every resource."
  type        = map(string)
  default     = {}
}
