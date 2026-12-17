#!/usr/bin/env python3
"""Verify every SHA-256 prefix cited in Lean files resolves uniquely in hashes.csv."""
import csv, re, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parent.parent
HASH=re.compile(r'(?i)sha-?256\s*[`( ]+([0-9a-f]{8,64})')
def main():
    ledger=ROOT/'official_sources/hashes.csv'
    rows=list(csv.DictReader(ledger.open(encoding='utf-8',newline='')))
    digests={r['sha256_full'].lower() for r in rows}
    problems=[]; checked=0
    for p in sorted((ROOT/'GlobalESGLean').rglob('*.lean')):
        text=p.read_text(encoding='utf-8')
        for m in HASH.finditer(text):
            prefix=m.group(1).lower(); hits={d for d in digests if d.startswith(prefix)}; checked+=1
            if len(hits)!=1:
                problems.append(f'{p.relative_to(ROOT)}:{text.count(chr(10),0,m.start())+1}: {prefix} resolves to {len(hits)} full digests')
    if problems:
        print(f'FAIL: {len(problems)} of {checked} SHA-256 references failed')
        print('\n'.join(problems)); return 1
    print(f'PASS: {checked} Lean SHA-256 prefixes each resolve to exactly one of {len(digests)} ledger digests ({len(rows)} source rows)')
    return 0
if __name__=='__main__': raise SystemExit(main())
