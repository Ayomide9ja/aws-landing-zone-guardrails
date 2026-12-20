# Author: Ayomide Olaniran Timothy (@Ayomide9ja)

locals {
  name = "landing-zone-guardrails"

  common_tags = merge(
    {
      Project   = local.name
      ManagedBy = "terraform"
      Owner     = "Ayomide Olaniran Timothy"
    },
    var.tags,
  )
}
