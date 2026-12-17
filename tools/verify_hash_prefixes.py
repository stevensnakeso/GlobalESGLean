#!/usr/bin/env python3
"""Verify Lean SHA-256 references against ledger and source bytes."""
import csv, hashlib, re, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parent.parent
# Optional capture is intentional: SHA256: remains an enumerated declaration.
HASH_DECL=re.compile(r'(?i)sha-?256\b(?:\s*\(first\s+12(?:\s+digits)?\))?\s*(?:prefix\b\s*)?[:`( =]+([^\s`;,.)]*)')
HASH_VALID=re.compile(r'(?i)^[0-9a-f]{8,64}$')
SOURCE_PATH=re.compile(r'(?i)(?:official_sources/[^\s`;,]+|/[^\s`;,]*official_sources/[^\s`;,]+|[A-Za-z0-9_.-]+\.(?:pdf|html|htm|docx?))')
def classify(record):
    t=record.lower()
    if any(x in t for x in ('translation mirror','translated mirror','translation:','translated from')): return 'translation-mirror'
    if any(x in t for x in ('see also','further reading','informational link','background link')): return 'informational-link'
    return 'provision-source'
def verify(root: Path):
    problems=[]; rows=[]; ledger=root/'official_sources/hashes.csv'
    try:
        with ledger.open(encoding='utf-8',newline='') as f: rows=list(csv.DictReader(f))
    except OSError as e: return [f'hashes.csv cannot read: {e}'], dict(declarations=0,valid_digests=0,bound_paths=0,missing=0,exempted=0,digests=0)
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
    refs=[]; lean=root/'GlobalESGLean'
    for p in sorted(lean.rglob('*.lean')) if lean.exists() else []:
        text=p.read_text(encoding='utf-8'); comments=list(re.finditer(r'/-[\s\S]*?-/|--[^\n]*',text))
        for d in HASH_DECL.finditer(text):
            token=d.group(1).strip()
            if token.lower() in {'prefix','prefixes','first'}: continue
            line=text.count('\n',0,d.start())+1
            c=next((x for x in comments if x.start()<=d.start()<x.end()),None)
            rec=c.group(0) if c else text.splitlines()[line-1]
            ds=list(HASH_DECL.finditer(rec)); ps=list(SOURCE_PATH.finditer(rec)); rel=d.start()-c.start() if c else d.start()-text.rfind('\n',0,d.start())-1
            own=next((x for x in ds if x.start()<=rel<=x.end()),None)
            if len(ds)==len(ps) and own is not None: source=ps[ds.index(own)].group(0)
            else:
                before=[x.group(0) for x in ps if x.start()<rel]; uniq=list(dict.fromkeys(x.group(0) for x in ps)); source=before[-1] if before else (uniq[0] if len(uniq)==1 else None)
            if source: source=source.removeprefix(str(root.resolve()).rstrip('/')+'/').lstrip('/')
            refs.append((p.relative_to(root).as_posix(),line,token,source,classify(rec)))
            # Unpaired source paths in a multi-source comment are missing digest records.
            unique_paths=list(dict.fromkeys(x.group(0) for x in ps))
            if len(unique_paths)>len(ds):
                for extra_path in unique_paths[len(ds):]:
                    extra_path=extra_path.removeprefix(str(root.resolve()).rstrip('/')+'/').lstrip('/')
                    refs.append((p.relative_to(root).as_posix(),line,'',extra_path,classify(rec)))
    valid=bound=missing=exempt=0
    for file,line,token,source,kind in refs:
        loc=f'{file}:{line}'
        if kind!='provision-source': exempt+=1
        if not token:
            if kind=='provision-source':
                missing+=1; problems.append(f'{loc}: missing digest for {source or "(no source path)"} [{kind}]')
            continue
        if not HASH_VALID.fullmatch(token): problems.append(f'{loc}: malformed SHA-256 digest declaration {token!r} for {source or "(no source path)"} [{kind}]'); continue
        hits={x for x in digests if x.startswith(token.lower())}
        if len(hits)!=1: problems.append(f'{loc}: {token} resolves to {len(hits)} full digests for {source or "(no source path)"} [{kind}]'); continue
        valid+=1
        if kind!='provision-source': continue
        if not source:
            missing+=1; problems.append(f'{loc}: missing source path for digest {token}'); continue
        permitted=by_path.get(source,set())
        if not permitted: permitted=set().union(*(v for k,v in by_path.items() if k.endswith('/'+source) or k==source))
        if hits & permitted: bound+=1
        else: problems.append(f'{loc}: digest {token} does not match source path {source} (hits={len(hits)})')
    return problems,dict(declarations=len(refs),valid_digests=valid,bound_paths=bound,missing=missing,exempted=exempt,digests=len(digests))
def main():
    problems,s=verify(ROOT); report='declarations={declarations} valid-digests={valid_digests} bound-paths={bound_paths} missing={missing} exempted={exempted}'.format(**s)
    if problems: print(f"FAIL: {len(problems)} problem(s); {report}; {s['digests']} full digests verified"); print('\n'.join(problems)); return 1
    if not s['declarations']: print(f'FAIL: no SHA-256 declarations found; {report}'); return 1
    print(f"PASS: {report}; {s['digests']} full digests verified against local files"); return 0
if __name__=='__main__': raise SystemExit(main())
