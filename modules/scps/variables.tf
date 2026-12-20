# Author: Ayomide Olaniran Timothy (@Ayomide9ja)

variable "target_ou_ids" {
  description = "OU IDs to attach every SCP to."
  type        = list(string)
  default     = []
}

variable "allowed_regions" {
  description = "If non-empty, add an SCP denying regional actions outside these regions."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags for the SCP resources."
  type        = map(string)
  default     = {}
}
