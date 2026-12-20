# Operations runbook

Author: Ayomide Olaniran Timothy (@Ayomide9ja)

## Rolling out SCPs safely

1. Attach to a sandbox OU first (`target_ou_ids = ["ou-...-sandbox"]`).
2. Run representative workloads there for a few days. Watch CloudTrail for
   `AccessDenied` events with `errorMessage` mentioning an SCP, and check
   IAM Access Analyzer policy checks before widening.
3. Widen one OU at a time. The region-deny SCP is the one most likely to
   break things (global services are exempted, but some regional services
   call home regions you may not expect) — enable it last, on its own.

## When an SCP blocks legitimate work

- Identify the policy: CloudTrail `errorMessage` names the SCP ARN.
- Fix forward: narrow the SCP or add a condition (e.g. an exemption tag or
  role ARN). Do not detach the policy from the OU as a first resort; that
  removes the guardrail for every account under it.
- Emergency path: detach from the single affected account, fix, re-attach,
  and record the incident. The management account is never SCP-restricted,
  which is why break-glass access lives there and nowhere else.

## New member account checklist

- GuardDuty/Security Hub auto-enable covers detection; confirm the account
  appears in the Security Hub administrator view.
- Config: deploy the recorder per account/region (StackSet or your account
  vending pipeline) — the aggregator in this repo only *reads* member data.
- Confirm the org trail shows the new account in the log bucket under
  `AWSLogs/<org-id>/<account-id>/` within a few hours.

## Log bucket

- Lifecycle: Glacier Instant Retrieval at 90 days, expiry at
  `log_retention_days` (default 400). Extend before shortening; auditors
  notice gaps.
- Nobody gets standing read access. Grant time-boxed, logged access for
  investigations through IAM Identity Center permission sets.

## Cost notes

GuardDuty, Security Hub, Config rules and CloudTrail data events are the
line items to watch. This stack records management events only; turning on
S3/Lambda data-event selectors org-wide is a deliberate, budgeted decision.
