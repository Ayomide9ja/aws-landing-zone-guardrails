# Author: Ayomide Olaniran Timothy (@Ayomide9ja)

# Preventive guardrails. Every policy here is a Deny: SCPs never grant
# permission, they only cap what IAM policies in member accounts can allow.
# The management account is not affected by SCPs, which is one more reason
# to run no workloads there.
#
# Policies live as plain JSON under policies/ so they can be reviewed,
# diffed and validated (scripts/validate_policies.py) without reading HCL.

locals {
  static_policies = {
    "deny-leave-organization" = {
      description = "Member accounts cannot leave the organization."
      file        = "${path.module}/policies/deny-leave-organization.json"
    }
    "deny-disable-audit" = {
      description = "Member accounts cannot stop CloudTrail, delete trails, or tamper with GuardDuty/Config."
      file        = "${path.module}/policies/deny-disable-audit.json"
    }
    "deny-root-usage" = {
      description = "Deny all actions by the member-account root user."
      file        = "${path.module}/policies/deny-root-usage.json"
    }
    "require-imdsv2" = {
      description = "EC2 instances must require IMDSv2 (session tokens) at launch."
      file        = "${path.module}/policies/require-imdsv2.json"
    }
    "deny-unencrypted-s3-uploads" = {
      description = "S3 uploads must request server-side encryption."
      file        = "${path.module}/policies/deny-unencrypted-s3-uploads.json"
    }
  }

  # Region restriction is generated because the allowed list is an input.
  # Global services have no meaningful region and must stay exempt, or you
  # break IAM, Organizations, Route 53 and CloudFront for every account.
  region_policy = length(var.allowed_regions) == 0 ? {} : {
    "deny-outside-allowed-regions" = jsonencode({
      Version = "2012-10-17"
      Statement = [{
        Sid       = "DenyOutsideAllowedRegions"
        Effect    = "Deny"
        NotAction = [
          "iam:*", "organizations:*", "route53:*", "cloudfront:*",
          "sts:*", "support:*", "account:*", "billing:*", "ce:*",
          "cur:*", "health:*", "globalaccelerator:*", "waf:*",
          "shield:*", "s3:GetBucketLocation", "s3:ListAllMyBuckets",
        ]
        Resource = "*"
        Condition = {
          StringNotEquals = {
            "aws:RequestedRegion" = var.allowed_regions
          }
        }
      }]
    })
  }

  all_policies = merge(
    { for name, p in local.static_policies : name => file(p.file) },
    local.region_policy,
  )
}

resource "aws_organizations_policy" "this" {
  for_each = local.all_policies

  name        = each.key
  description = try(local.static_policies[each.key].description, "Deny actions outside the allowed regions.")
  type        = "SERVICE_CONTROL_POLICY"
  content     = each.value

  tags = var.tags
}

resource "aws_organizations_policy_attachment" "this" {
  for_each = {
    for pair in setproduct(keys(local.all_policies), var.target_ou_ids) :
    "${pair[0]}:${pair[1]}" => { policy = pair[0], target = pair[1] }
  }

  policy_id = aws_organizations_policy.this[each.value.policy].id
  target_id = each.value.target
}
