#!/usr/bin/env python3
"""Verify Lean SHA-256 prefixes against the digest and path ledger and file bytes."""
import csv, hashlib, re, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parent.parent
HASH=re.compile(r'(?i)sha-?256\s*[:`( =]+([0-9a-f]{8,64})')
SOURCE_PATH=re.compile(r'(?i)(?:official_sources/[^\s`;,]+|/[^\s`;,]*official_sources/[^\s`;,]+|[A-Za-z0-9_.-]+\.(?:pdf|html|htm|docx?))')

def verify(root: Path):
    ledger=root/'official_sources/hashes.csv'
    problems=[]; checked=0; rows=[]
    try:
        with ledger.open(encoding='utf-8',newline='') as f: rows=list(csv.DictReader(f))
    except OSError as exc:
        return [f'hashes.csv cannot read: {exc}'], 0, 0
    digests=set(); by_path={}
    for n,r in enumerate(rows,2):
        digest=r.get('sha256_full','').strip().lower(); local=r.get('local_file','').strip()
        if not re.fullmatch(r'[0-9a-f]{64}',digest):
            problems.append(f'hashes.csv:{n}: invalid full SHA-256 digest {digest!r}'); continue
        if not local:
            problems.append(f'hashes.csv:{n}: empty local_file'); continue
        path=(root/local).resolve()
        try: path.relative_to(root.resolve())
        except ValueError:
            problems.append(f'hashes.csv:{n}: local_file escapes repository root: {local}'); continue
        if not path.is_file():
            problems.append(f'hashes.csv:{n}: local file missing: {local}'); continue
        actual=hashlib.sha256(path.read_bytes()).hexdigest()
        if actual!=digest: problems.append(f'hashes.csv:{n}: full SHA-256 mismatch for {local}: ledger={digest}, actual={actual}')
        digests.add(digest); by_path.setdefault(Path(local).as_posix(),set()).add(digest)
    lean=root/'GlobalESGLean'
    for p in sorted(lean.rglob('*.lean')) if lean.exists() else []:
        text=p.read_text(encoding='utf-8')
        for m in HASH.finditer(text):
            prefix=m.group(1).lower(); hits={d for d in digests if d.startswith(prefix)}; checked+=1
            # Bind a digest to its explicit source path where the module records one.
            before=text[:m.start()]
            line_start=before.rfind('\n')+1
            line_before=before[line_start:]
            matches=list(SOURCE_PATH.finditer(line_before))
            path=matches[-1].group(0) if matches else None
            if path:
                root_prefix=str(root.resolve()).rstrip('/')+'/'
                path=path.removeprefix(root_prefix).lstrip('/')
                permitted=by_path.get(path,set())
                if not permitted:
                    permitted=set().union(*(ds for key,ds in by_path.items() if key.endswith('/'+path) or key==path))
                if len(hits)!=1 or not (hits & permitted):
                    problems.append(f'{p.relative_to(root)}:{text.count(chr(10),0,m.start())+1}: {prefix} does not match referenced source path {path}')
            elif re.search(r'(?i)(?:Provenance|Source)\s*:',line_before):
                problems.append(f'{p.relative_to(root)}:{text.count(chr(10),0,m.start())+1}: {prefix} has an unrecognizable referenced source path')
            elif len(hits)!=1:
                problems.append(f'{p.relative_to(root)}:{text.count(chr(10),0,m.start())+1}: {prefix} resolves to {len(hits)} full digests')
    return problems, checked, len(digests)

def main():
    problems,checked,digest_count=verify(ROOT)
    if problems:
        print(f'FAIL: {len(problems)} problem(s); checked {checked} Lean references, {digest_count} ledger digests')
        print('\n'.join(problems)); return 1
    print(f'PASS: {checked} Lean SHA-256 prefixes uniquely resolve; {digest_count} full digests verified against local files')
    return 0
if __name__=='__main__': raise SystemExit(main())
