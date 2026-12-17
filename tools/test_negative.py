#!/usr/bin/env python3
"""Assert that the deliberately false Lean test fails to elaborate."""
import pathlib, subprocess, sys
root=pathlib.Path(__file__).resolve().parent.parent
cmd=['lake','env','lean','tools/negative/Negative.lean']
run=subprocess.run(cmd,cwd=root,text=True,capture_output=True)
print(f"negative-test command exit={run.returncode}")
if run.stdout: print(run.stdout,end='')
if run.stderr: print(run.stderr,end='',file=sys.stderr)
if run.returncode == 0:
    print('ERROR: intentionally false theorem unexpectedly compiled',file=sys.stderr); raise SystemExit(1)
diagnostic=run.stdout+run.stderr
if 'tools/negative/Negative.lean:' not in diagnostic or 'error:' not in diagnostic.lower():
    print('ERROR: Lean failed for an unexpected reason; expected Negative.lean assertion diagnostic',file=sys.stderr); raise SystemExit(1)
print('PASS: wrong result is a nonzero failure from the intended negative module')
