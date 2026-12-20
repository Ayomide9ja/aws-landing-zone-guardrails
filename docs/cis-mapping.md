# CIS AWS Foundations mapping

Author: Ayomide Olaniran Timothy (@Ayomide9ja)

How this stack maps to the CIS AWS Foundations Benchmark (v1.4/v3.0 control
families). This is a coverage map, not a compliance claim: several controls
also need account-level settings (password policy values, MFA enrollment,
access-key rotation) that no landing-zone module can do for you.

| CIS area | Control theme | Covered by |
|---|---|---|
| 1.x Identity & access | Root account not used for daily work | `deny-root-usage` SCP; Config `root-account-mfa-enabled` |
| 1.x | MFA for IAM users | Config `iam-user-mfa-enabled` (detection); enforce with IAM policy conditions |
| 1.x | Strong password policy | Config `iam-password-policy` (detection) |
| 2.x Storage | S3 buckets not public, TLS only | Config `s3-bucket-public-read/write-prohibited`, `s3-bucket-ssl-requests-only`; public-access blocks on log buckets |
| 2.x | Encryption at rest | Config `encrypted-volumes`, `rds-storage-encrypted`; `deny-unencrypted-s3-uploads` SCP; KMS-encrypted trail bucket |
| 3.x Logging | CloudTrail in all regions, log validation, encrypted, bucket not public | `modules/cloudtrail` (org trail, multi-region, validation, KMS, public-access block) |
| 3.x | Config enabled in all accounts | `modules/config` recorder + organization aggregator |
| 3.x | VPC flow logging | Config `vpc-flow-logs-enabled` (detection) |
| 4.x Monitoring | GuardDuty / Security Hub enabled | `modules/detection` (auto-enable for new member accounts) |
| 5.x Networking | No unrestricted SSH / common ports | Config `restricted-ssh`, `restricted-common-ports` (detection) |
| — | IMDSv2 required | `require-imdsv2` SCP (prevention) + Config `ec2-imdsv2-check` (detection) |
| — | Audit services cannot be disabled | `deny-disable-audit` SCP |
| — | Accounts cannot leave the org | `deny-leave-organization` SCP |
| — | Region restriction | Optional `deny-outside-allowed-regions` SCP |

Prevention (SCPs) and detection (Config/Security Hub) are deliberately
paired for the controls that matter most: if prevention is ever detached,
detection still fires.
