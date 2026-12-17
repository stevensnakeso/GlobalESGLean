#!/usr/bin/env python3
"""Confirm the negative fixture fails specifically on its intentional 1 = 2 assertion."""
import pathlib
import subprocess
import sys

root = pathlib.Path(__file__).resolve().parent.parent
fixture = root / "tools/negative/Negative.lean"
if not fixture.is_file():
    print(f"ERROR: negative-test fixture is missing: {fixture}", file=sys.stderr)
    raise SystemExit(1)

cmd = ["lake", "env", "lean", str(fixture.relative_to(root))]
run = subprocess.run(cmd, cwd=root, text=True, capture_output=True)
diagnostic = run.stdout + run.stderr
print(f"negative-test command exit={run.returncode}")
if run.stdout:
    print(run.stdout, end="")
if run.stderr:
    print(run.stderr, end="", file=sys.stderr)

if run.returncode == 0:
    print("ERROR: intentionally false theorem unexpectedly compiled", file=sys.stderr)
    raise SystemExit(1)

# Lean 4.19's decide diagnostic identifies the proposition itself. Requiring both
# the fixture location and that diagnostic prevents import/parse/missing-file
# failures from being mistaken for a passing negative test.
expected_markers = (
    f"{fixture.relative_to(root)}:",
    "error:",
    "tactic 'decide' proved that the proposition",
    "1 = 2",
    "is false",
)
missing = [marker for marker in expected_markers if marker not in diagnostic]
if missing:
    print(
        "ERROR: Lean failed, but not on the intended (1 = 2) decide assertion; "
        f"missing diagnostic marker(s): {missing}",
        file=sys.stderr,
    )
    raise SystemExit(1)
print("PASS: failure is specifically the intentional 1 = 2 assertion")
