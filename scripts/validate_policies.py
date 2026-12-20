#!/usr/bin/env python3
"""Validate the SCP JSON policies in this repo before they reach AWS.

Author: Ayomide Olaniran Timothy (@Ayomide9ja)

Checks, per policy file:
  * valid JSON with Version 2012-10-17 and a non-empty Statement list
  * every statement has a unique Sid, Effect "Deny" (SCPs in this repo are
    deny-only guardrails; an Allow in an SCP grants nothing and usually
    means someone misunderstood the model), and Action or NotAction
  * no statement denies "*" actions on "*" resources unconditionally
    (that locks the account completely -- the root-usage policy is fine
    because it is conditioned on the root principal)
  * serialized size within the 5,120-character SCP limit

Usage: python3 scripts/validate_policies.py [dir ...]   (default: modules/scps/policies)
Exit code 0 when every policy passes, 1 otherwise. No AWS calls are made.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

SCP_SIZE_LIMIT = 5120


def _as_list(value):
    return value if isinstance(value, list) else [value]


def validate_policy(name: str, text: str) -> list[str]:
    """Return a list of problems with one policy document (empty = valid)."""
    problems: list[str] = []

    if len(text) > SCP_SIZE_LIMIT:
        problems.append(f"{name}: {len(text)} chars exceeds the {SCP_SIZE_LIMIT}-char SCP limit")

    try:
        doc = json.loads(text)
    except json.JSONDecodeError as exc:
        return problems + [f"{name}: invalid JSON ({exc})"]

    if doc.get("Version") != "2012-10-17":
        problems.append(f"{name}: Version must be 2012-10-17")

    statements = doc.get("Statement")
    if not isinstance(statements, list) or not statements:
        return problems + [f"{name}: Statement must be a non-empty list"]

    seen_sids: set[str] = set()
    for i, stmt in enumerate(statements):
        where = f"{name} statement {i}"
        if not isinstance(stmt, dict):
            problems.append(f"{where}: not an object")
            continue

        sid = stmt.get("Sid")
        if not sid:
            problems.append(f"{where}: missing Sid")
        elif sid in seen_sids:
            problems.append(f"{where}: duplicate Sid {sid!r}")
        else:
            seen_sids.add(sid)
            where = f"{name} [{sid}]"

        if stmt.get("Effect") != "Deny":
            problems.append(
                f"{where}: Effect must be Deny (guardrail SCPs here are deny-only)"
            )

        actions = stmt.get("Action")
        not_actions = stmt.get("NotAction")
        if actions is None and not_actions is None:
            problems.append(f"{where}: needs Action or NotAction")
        if actions is not None and not_actions is not None:
            problems.append(f"{where}: use Action or NotAction, not both")

        resources = _as_list(stmt.get("Resource", []))
        if not resources:
            problems.append(f"{where}: missing Resource")

        # The footgun: unconditional deny-everything.
        if (
            actions is not None
            and "*" in _as_list(actions)
            and "*" in resources
            and "Condition" not in stmt
        ):
            problems.append(
                f"{where}: unconditional Deny * on * would lock the account; "
                "add a Condition or narrow the actions"
            )

    return problems


def validate_directory(directory: Path) -> list[str]:
    problems: list[str] = []
    policy_files = sorted(directory.glob("*.json"))
    if not policy_files:
        return [f"{directory}: no .json policy files found"]
    for path in policy_files:
        problems.extend(validate_policy(path.name, path.read_text(encoding="utf-8")))
    return problems


def main(argv: list[str]) -> int:
    directories = [Path(a) for a in argv] or [Path("modules/scps/policies")]
    all_problems: list[str] = []
    for directory in directories:
        if not directory.is_dir():
            all_problems.append(f"{directory}: not a directory")
            continue
        all_problems.extend(validate_directory(directory))

    if all_problems:
        print("Policy validation FAILED:")
        for problem in all_problems:
            print(f"  - {problem}")
        return 1

    count = sum(len(list(d.glob('*.json'))) for d in directories if d.is_dir())
    print(f"Policy validation passed ({count} policies).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
