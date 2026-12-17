#!/usr/bin/env python3
"""Check transitive theorem axioms against an explicit allowlist."""
import pathlib,re,subprocess,sys
root=pathlib.Path(__file__).resolve().parent.parent
run=subprocess.run(['lake','env','lean','GlobalESGLean/Validation/AxiomAudit.lean'],cwd=root,text=True,capture_output=True)
print(f"axiom audit command exit={run.returncode}"); print(run.stdout,end=''); print(run.stderr,end='',file=sys.stderr)
if run.returncode: raise SystemExit(run.returncode)
lines=run.stdout.splitlines(); observed=[]
for line in lines:
    if 'does not depend on any axioms' in line: continue
    m=re.search(r'depends on axioms: \[([^]]*)\]',line)
    if m: observed.extend(a.strip() for a in m.group(1).split(',') if a.strip())
if not any('does not depend on any axioms' in x or 'depends on axioms:' in x for x in lines):
    print('ERROR: unrecognized Lean #print axioms output',file=sys.stderr); raise SystemExit(2)
allowed={s.strip() for s in (root/'tools/axiom_allowlist.txt').read_text().splitlines() if s.strip() and not s.lstrip().startswith('#')}
extra=set(observed)-allowed
print('transitive axioms observed:',sorted(set(observed)))
if extra: print('ERROR: unallowlisted axioms:',sorted(extra),file=sys.stderr); raise SystemExit(1)
print('PASS: all theorem axioms are allowlisted')
