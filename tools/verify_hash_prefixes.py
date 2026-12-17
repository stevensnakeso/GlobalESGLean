#!/usr/bin/env python3
"""Verify Lean SHA-256 prefixes against the digest and path ledger and file bytes."""
import csv, hashlib, re, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parent.parent
HASH_DECL=re.compile(r'(?i)sha-?256\b(?:\s*\(first\s+12(?:\s+digits)?\))?\s*(?:prefix\b\s*)?[:`( =]+([^\s`;,.)]+)')
HASH_VALID=re.compile(r'(?i)^[0-9a-f]{8,64}$')
SOURCE_PATH=re.compile(r'(?i)(?:official_sources/[^\s`;,]+|/[^\s`;,]*official_sources/[^\s`;,]+|[A-Za-z0-9_.-]+\.(?:pdf|html|htm|docx?))')

def verify(root: Path):
    ledger=root/'official_sources/hashes.csv'
    problems=[]; rows=[]
    try:
        with ledger.open(encoding='utf-8',newline='') as f: rows=list(csv.DictReader(f))
    except OSError as exc: return [f'hashes.csv cannot read: {exc}'], {'total':0,'parseable':0,'bound':0}
    digests=set(); by_path={}
    for n,r in enumerate(rows,2):
        digest=r.get('sha256_full','').strip().lower(); local=r.get('local_file','').strip()
        if not re.fullmatch(r'[0-9a-f]{64}',digest): problems.append(f'hashes.csv:{n}: invalid full SHA-256 digest {digest!r}'); continue
        if not local: problems.append(f'hashes.csv:{n}: empty local_file'); continue
        path=(root/local).resolve()
        try: path.relative_to(root.resolve())
        except ValueError: problems.append(f'hashes.csv:{n}: local_file escapes repository root: {local}'); continue
        if not path.is_file(): problems.append(f'hashes.csv:{n}: local file missing: {local}'); continue
        actual=hashlib.sha256(path.read_bytes()).hexdigest()
        if actual!=digest: problems.append(f'hashes.csv:{n}: full SHA-256 mismatch for {local}: ledger={digest}, actual={actual}')
        digests.add(digest); by_path.setdefault(Path(local).as_posix(),set()).add(digest)
    total=parseable=bound=0
    lean=root/'GlobalESGLean'
    for p in sorted(lean.rglob('*.lean')) if lean.exists() else []:
        text=p.read_text(encoding='utf-8')
        comments=list(re.finditer(r'/-[\s\S]*?-/|--[^\n]*',text))
        for declaration in HASH_DECL.finditer(text):
            token=declaration.group(1)
            if token.lower() in {'prefix','prefixes','first'}: continue
            total+=1; prefix=token.lower()
            line_no=text.count('\n',0,declaration.start())+1
            if not HASH_VALID.fullmatch(token):
                problems.append(f'{p.relative_to(root)}:{line_no}: malformed SHA-256 digest declaration {token!r}'); continue
            hits={d for d in digests if d.startswith(prefix)}
            if len(hits)!=1:
                problems.append(f'{p.relative_to(root)}:{line_no}: unparseable: {prefix} resolves to {len(hits)} full digests'); continue
            parseable+=1
            record=next((c for c in comments if c.start()<=declaration.start()<c.end()),None)
            rec=record.group(0) if record else text.splitlines()[line_no-1]
            paths=list(SOURCE_PATH.finditer(rec))
            unique_paths=list(dict.fromkeys(x.group(0) for x in paths))
            decls=list(HASH_DECL.finditer(rec))
            rel=declaration.start()-record.start() if record else declaration.start()-text.rfind('\n',0,declaration.start())-1
            local_decl=next((x for x in decls if x.start()<=rel<=x.end()),None)
            if len(decls)==len(paths) and local_decl is not None:
                path=paths[decls.index(local_decl)].group(0)
            else:
                prior=[x.group(0) for x in paths if x.start()<rel]
                path=prior[-1] if prior else (unique_paths[0] if len(unique_paths)==1 else None)
            if path:
                path=path.removeprefix(str(root.resolve()).rstrip('/')+'/').lstrip('/')
                permitted=by_path.get(path,set())
                if not permitted: permitted=set().union(*(ds for key,ds in by_path.items() if key.endswith('/'+path) or key==path))
                if not (hits & permitted): problems.append(f'{p.relative_to(root)}:{line_no}: unparseable: {prefix} does not match source path {path} (hits={len(hits)})')
                else: bound+=1
            else: problems.append(f'{p.relative_to(root)}:{line_no}: digest-unique-but-unbound: {prefix}; no unique same-comment source path')
    return problems, {'total':total,'parseable':parseable,'bound':bound,'digests':len(digests)}

def main():
    problems,stats=verify(ROOT)
    if problems:
        print(f'FAIL: {len(problems)} problem(s); references total={stats['total']} parseable={stats['parseable']} bound={stats['bound']}; {stats.get('digests',0)} ledger digests')
        print('\n'.join(problems)); return 1
    print(f'PASS: references total={stats['total']} parseable={stats['parseable']} bound={stats['bound']}; {stats.get('digests',0)} full digests verified against local files')
    return 0
if __name__=='__main__': raise SystemExit(main())
