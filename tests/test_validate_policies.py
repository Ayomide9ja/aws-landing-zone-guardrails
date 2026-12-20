"""Tests for scripts/validate_policies.py.

Author: Ayomide Olaniran Timothy (@Ayomide9ja)
"""

import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))

from validate_policies import validate_directory, validate_policy  # noqa: E402

REPO_ROOT = Path(__file__).resolve().parents[1]


def doc(statements, version="2012-10-17"):
    return json.dumps({"Version": version, "Statement": statements})


def test_shipped_policies_are_valid():
    assert validate_directory(REPO_ROOT / "modules" / "scps" / "policies") == []


def test_minimal_deny_passes():
    text = doc([{"Sid": "DenyLeave", "Effect": "Deny",
                 "Action": "organizations:LeaveOrganization", "Resource": "*"}])
    assert validate_policy("p.json", text) == []


def test_allow_effect_is_rejected():
    text = doc([{"Sid": "Oops", "Effect": "Allow", "Action": "*", "Resource": "*"}])
    problems = validate_policy("p.json", text)
    assert any("Effect must be Deny" in p for p in problems)


def test_unconditional_deny_everything_is_rejected():
    text = doc([{"Sid": "Lockout", "Effect": "Deny", "Action": "*", "Resource": "*"}])
    problems = validate_policy("p.json", text)
    assert any("lock the account" in p for p in problems)


def test_conditioned_deny_everything_is_allowed():
    # The root-usage guardrail: Deny * on *, but only for the root principal.
    text = doc([{
        "Sid": "DenyRoot", "Effect": "Deny", "Action": "*", "Resource": "*",
        "Condition": {"StringLike": {"aws:PrincipalArn": ["arn:aws:iam::*:root"]}},
    }])
    assert validate_policy("p.json", text) == []


def test_duplicate_sid_is_rejected():
    stmt = {"Sid": "Same", "Effect": "Deny", "Action": "s3:*", "Resource": "*"}
    problems = validate_policy("p.json", doc([stmt, dict(stmt)]))
    assert any("duplicate Sid" in p for p in problems)


def test_missing_sid_and_resource_are_rejected():
    text = doc([{"Effect": "Deny", "Action": "s3:*"}])
    problems = validate_policy("p.json", text)
    assert any("missing Sid" in p for p in problems)
    assert any("missing Resource" in p for p in problems)


def test_invalid_json_and_wrong_version():
    assert any("invalid JSON" in p for p in validate_policy("p.json", "{not json"))
    text = doc([{"Sid": "A", "Effect": "Deny", "Action": "s3:*", "Resource": "*"}],
               version="2008-10-17")
    assert any("Version must be" in p for p in validate_policy("p.json", text))


def test_oversized_policy_is_rejected():
    big = doc([{"Sid": "A", "Effect": "Deny",
                "Action": [f"service{i}:Action" for i in range(400)],
                "Resource": "*"}])
    problems = validate_policy("p.json", big)
    assert any("exceeds" in p for p in problems)


def test_action_and_notaction_together_is_rejected():
    text = doc([{"Sid": "A", "Effect": "Deny", "Action": "s3:*",
                 "NotAction": "iam:*", "Resource": "*"}])
    problems = validate_policy("p.json", text)
    assert any("not both" in p for p in problems)
