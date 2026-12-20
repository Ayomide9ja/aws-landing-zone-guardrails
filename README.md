# aws-landing-zone-guardrails

Baseline guardrails for an AWS Organization, in Terraform: preventive
controls (Service Control Policies), one organization-wide audit trail
(CloudTrail), detective controls (GuardDuty + Security Hub), and continuous
configuration checks (AWS Config managed rules with an organization
aggregator).

I'm Ayomide Olaniran Timothy ([@Ayomide9ja](https://github.com/Ayomide9ja)),
an AWS Cloud / DevOps engineer. This is the guardrail layer I put under a
multi-account AWS estate before workloads land in it — the part that makes
"someone disabled the audit trail" or "a new account quietly opted out of
threat detection" structurally impossible rather than a matter of vigilance.
It pairs with my [terraform-aws-eks-platform](https://github.com/Ayomide9ja/terraform-aws-eks-platform)
project, which covers the workload side of the same estate.

## What it does

| Layer | Module | What you get |
|---|---|---|
| Prevent | `modules/scps` | Deny-only SCPs: no leaving the org, no disabling CloudTrail/GuardDuty/Config, no root-user usage in member accounts, IMDSv2 required at launch, no unencrypted S3 uploads, optional region restriction |
| Audit | `modules/cloudtrail` | Multi-region organization trail with log-file validation, KMS-encrypted versioned log bucket (org-scoped bucket policy, TLS-only, lifecycle to Glacier IR), plus a CloudWatch Logs copy for real-time alarms |
| Detect | `modules/detection` | GuardDuty (S3, EKS audit, malware protection data sources) and Security Hub with CIS + AWS Foundational Security Best Practices standards; organization auto-enable so new accounts are enrolled by default |
| Verify | `modules/config` | AWS Config recorder (all supported types incl. global), 16 baseline managed rules, organization aggregator for a single compliance view |

Prevention and detection are deliberately paired for the controls that
matter most: the SCP stops you disabling CloudTrail, and the Config rule
`cloudtrail-enabled` still fires if the SCP is ever detached. See
[docs/cis-mapping.md](docs/cis-mapping.md) for how this maps to the CIS AWS
Foundations Benchmark, and [docs/runbook.md](docs/runbook.md) for safe SCP
rollout and incident handling.

```mermaid
flowchart TB
    subgraph Org["AWS Organization"]
        Mgmt["Management account<br/>(runs this stack, no workloads)"]
        subgraph OUs["Member OUs"]
            A["Account A"]
            B["Account B"]
            C["New account<br/>auto-enrolled"]
        end
        SCP["SCPs attached to OUs<br/>deny-only guardrails"]
        Trail["Org CloudTrail trail<br/>multi-region, log validation"]
        Bucket["KMS-encrypted log bucket<br/>org-scoped policy"]
        GD["GuardDuty"]
        SH["Security Hub<br/>CIS + FSBP"]
        CFG["AWS Config rules<br/>+ org aggregator"]
    end
    Mgmt --> SCP
    SCP -.->|caps IAM in| A & B & C
    A & B & C -->|management events| Trail
    Trail --> Bucket
    A & B & C --> GD --> SH
    A & B & C --> CFG --> SH
```

## Design decisions

- **SCPs as plain JSON.** Policies live in `modules/scps/policies/` as JSON,
  not HCL, so they can be reviewed and diffed like any other policy
  document, and validated by `scripts/validate_policies.py` (deny-only,
  unique Sids, no unconditional deny-everything lockout, 5,120-char SCP
  limit) in CI before they can break an OU. The one generated policy is the
  region restriction, because the allowed-region list is an input — global
  services (IAM, Organizations, Route 53, CloudFront, STS…) are exempted so
  it doesn't break them.
- **Deny-only.** SCPs never grant permission; an `Allow` in an SCP is a
  misunderstanding. The validator rejects non-Deny statements so the model
  stays clean.
- **Logs members can't touch.** The trail bucket policy only accepts writes
  from CloudTrail for this organization (`aws:SourceOrg`), denies non-TLS
  access, and the KMS key policy only lets CloudTrail encrypt. Member
  accounts have no path to read, alter or delete their own audit logs.
- **Delegated admin supported, not required.** Pass
  `delegated_admin_account_id` to register a security-tooling account for
  GuardDuty/Security Hub; leave it empty to administer from the management
  account. SCPs always require the management account.
- **Everything toggleable.** Each layer has an `enable_*` flag, so you can
  adopt SCPs first and add detection later (or the reverse) without forking
  the module.
- **Honest scope.** GuardDuty/Security Hub/Config are regional; this stack
  enables them in the home region with organization auto-enable. Full
  multi-region coverage means repeating those resources per region or
  vending them via StackSets — the runbook calls this out rather than
  pretending one region is the whole estate.

## Usage

Run from the management account (SCPs require it), with state in a bucket
only that account can read.

```hcl
module "guardrails" {
  source = "github.com/Ayomide9ja/aws-landing-zone-guardrails"

  aws_region      = "eu-west-1"
  organization_id = "o-example12345"

  # Start with a sandbox OU, soak, then widen. See docs/runbook.md.
  target_ou_ids   = ["ou-example-sandbox"]
  allowed_regions = ["eu-west-1", "eu-central-1", "us-east-1"]

  security_hub_standards = ["cis", "fsbp"]
  log_retention_days     = 400
}
```

Or clone and use it as a root module with `terraform.tfvars` copied from
`terraform.tfvars.example`. A runnable wiring example is in
[examples/single-account](examples/single-account).

### Inputs (highlights)

| Name | Default | Notes |
|---|---|---|
| `organization_id` | — (required) | Scopes bucket policies to your org |
| `target_ou_ids` | `[]` | OUs the SCPs attach to; sandbox first |
| `allowed_regions` | `[]` | Empty disables the region-deny SCP |
| `delegated_admin_account_id` | `""` | Optional security-tooling account |
| `log_retention_days` | `400` | Minimum 90 enforced by validation |
| `security_hub_standards` | `["cis", "fsbp"]` | Any of `cis`, `fsbp`, `pci` |
| `enable_scps` / `enable_cloudtrail` / `enable_detection` / `enable_config` | `true` | Per-layer toggles |

Outputs: `scp_ids`, `cloudtrail_trail_arn`, `cloudtrail_bucket`,
`guardduty_detector_id`, `config_rule_names`.

## Local checks

```bash
make check   # terraform fmt, init+validate, policy validation, pytest
```

CI (`.github/workflows/terraform.yml`) runs `terraform fmt -check`,
`terraform validate` for the root and the example, TFLint, the SCP policy
validator, and its pytest suite on every push and pull request. No AWS
credentials are needed for any of these checks, and nothing in this repo
contains real account IDs, credentials or company data — placeholders only.

## Repository layout

```
.
├── main.tf / variables.tf / outputs.tf   # root wiring, per-layer toggles
├── modules/
│   ├── scps/          # SCP resources + policies/*.json
│   ├── cloudtrail/    # org trail, KMS key, log bucket, CloudWatch copy
│   ├── detection/     # GuardDuty + Security Hub (+ org auto-enable)
│   └── config/        # recorder, managed rules, org aggregator
├── scripts/validate_policies.py
├── tests/test_validate_policies.py
├── examples/single-account/
└── docs/              # CIS mapping, operations runbook
```

## License

MIT — see [LICENSE](LICENSE).
