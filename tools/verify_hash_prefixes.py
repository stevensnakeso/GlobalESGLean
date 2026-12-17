#!/usr/bin/env python3
"""Verify Lean SHA-256 prefixes against the digest and path ledger and file bytes."""
import csv, hashlib, re, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parent.parent
HASH=re.compile(r'(?i)sha-?256(?:\s*\(first\s+12\))?\s*(?:prefix)?\s*[:`( =]+([0-9a-f]{8,64})')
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
        text=p.read_text(encoding='utf-8'); lines=text.splitlines()
        for m in HASH.finditer(text):
            total+=1; prefix=m.group(1).lower(); hits={d for d in digests if d.startswith(prefix)}
            line_no=text.count('\n',0,m.start())+1; row=lines[line_no-1]
            # Pair only within one comment-doc block and the hash line or its immediate
            # neighbor. A second hash/source marker is a hard entry boundary.
            anchor_line=text.count('\n',0,m.start(1))+1
            lo=max(0,anchor_line-2); hi=min(len(lines),anchor_line+1); nearby=lines[lo:hi]
            comment=lambda x: x.lstrip().startswith(('/-', '--', '*')) or x.strip().endswith('-/')
            block=nearby
            # A neighboring hash starts a distinct entry; never associate across it.
            if any(HASH.search(x) for x in block if x != row): block=[row]
            records='\n'.join(block)
            # On citation strings with multiple sources, bind each digest to the
            # nearest preceding path on that same line (rather than mixing entries).
            same_line_paths=list(SOURCE_PATH.finditer(row))
            same_line_hashes=list(HASH.finditer(row))
            if len(same_line_hashes)==len(same_line_paths) and any(x.start()==m.start() for x in same_line_hashes):
                idx=next(i for i,x in enumerate(same_line_hashes) if x.start()==m.start())
                path=same_line_paths[idx].group(0)
            else:
                preceding=[x.group(0) for x in same_line_paths if x.start()<m.start()]
                if preceding: path=preceding[-1]
                else:
                    paths=[x.group(0) for x in SOURCE_PATH.finditer(records)]
                    unique=list(dict.fromkeys(paths)); path=unique[0] if len(unique)==1 else None
            if len(hits)!=1:
                problems.append(f'{p.relative_to(root)}:{line_no}: unparseable: {prefix} resolves to {len(hits)} full digests'); continue
            if not hits:
                problems.append(f'{p.relative_to(root)}:{line_no}: unparseable: {prefix} resolves to 0 full digests'); continue
            parseable+=1
            if path:
                path=path.removeprefix(str(root.resolve()).rstrip('/')+'/').lstrip('/')
                permitted=by_path.get(path,set())
                if not permitted: permitted=set().union(*(ds for key,ds in by_path.items() if key.endswith('/'+path) or key==path))
                if len(hits)!=1 or not (hits & permitted):
                    problems.append(f'{p.relative_to(root)}:{line_no}: unparseable: {prefix} does not match source path {path} (hits={len(hits)})')
                else: bound+=1
            else:
                problems.append(f'{p.relative_to(root)}:{line_no}: digest-unique-but-unbound: {prefix}; no unique adjacent source path' + (' (multiple paths)' if len(unique)>1 else ''))
    return problems, {'total':total,'parseable':parseable,'bound':bound,'digests':len(digests)}

def main():
    problems,stats=verify(ROOT)
    if problems:
        print(f'FAIL: {len(problems)} problem(s); references total={stats['total']} parseable={stats['parseable']} bound={stats['bound']}; {stats.get('digests',0)} ledger digests')
        print('\n'.join(problems)); return 1
    print(f'PASS: references total={stats['total']} parseable={stats['parseable']} bound={stats['bound']}; {stats.get('digests',0)} full digests verified against local files')
    return 0
if __name__=='__main__': raise SystemExit(main())
