# Author: Ayomide Olaniran Timothy (@Ayomide9ja)

variable "aws_region" {
  description = "Home region; standards ARNs are built for this region."
  type        = string
}

variable "delegated_admin_account_id" {
  description = "Optional delegated administrator account for GuardDuty/Security Hub."
  type        = string
  default     = ""
}

variable "security_hub_standards" {
  description = "Standards to enable: any of cis, fsbp, pci."
  type        = list(string)
  default     = ["cis", "fsbp"]
}

variable "tags" {
  description = "Tags for detection resources."
  type        = map(string)
  default     = {}
}
