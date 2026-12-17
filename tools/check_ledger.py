#!/usr/bin/env python3
"""Offline structural/content checks for official-source ledgers. Version 1.0.0."""
from __future__ import annotations
import argparse, csv, hashlib, re, sys
from collections import defaultdict
from datetime import date
from pathlib import Path
VERSION="1.0.0"
VERSION_FIELDS=["document_id","version_or_period","valid_or_effective_from","valid_or_effective_to","issuer","official_source_url","local_file","status","notes"]
EFFECTIVE_DATE_FIELDS=["document_id","publishedDate","effectiveDate"]
REGISTRY_FIELDS=["id","jurisdiction","region","issuer","title","document_type","status_or_scope","language","official_url","local_file","notes"]
STATUSES={"downloaded","official-live-link-only","history-not-complete","not-found","download-failed"}
SHA_RE=re.compile(r"sha256=([0-9a-fA-F]{64})")
def check_file(root,name,expected,errors):
    path=root/"official_sources"/name
    try:
        with path.open(encoding="utf-8-sig",newline="") as f:
            reader=csv.DictReader(f)
            if reader.fieldnames!=expected: errors.append(f"{name}: unexpected columns {reader.fieldnames!r}")
            result=[]
            for line,row in enumerate(reader,2):
                if None in row or any(v is None for v in row.values()):
                    errors.append(f"{name}:{line}: wrong column count"); continue
                result.append((line,row))
            return result
    except (OSError,csv.Error) as e:
        errors.append(f"{name}: cannot read CSV: {e}"); return []
def date_bounds(s):
    """Parse YYYY, YYYY-MM or YYYY-MM-DD as inclusive date bounds."""
    if not s: return None
    try:
        if re.fullmatch(r"\d{4}",s): return date(int(s),1,1),date(int(s),12,31)
        if re.fullmatch(r"\d{4}-\d{2}",s):
            import calendar
            y,m=map(int,s.split("-")); return date(y,m,1),date(y,m,calendar.monthrange(y,m)[1])
        d=date.fromisoformat(s); return d,d
    except ValueError: return None
def main():
    ap=argparse.ArgumentParser(description=__doc__); ap.add_argument('--root',type=Path,default=Path(__file__).resolve().parent.parent)
    root=ap.parse_args().root.resolve(); errors=[]; warnings=[]
    print(f"ledger-check {VERSION}; Python {sys.version.split()[0]}; root={root}")
    versions=check_file(root,'versions.csv',VERSION_FIELDS,errors); registry=check_file(root,'registry.csv',REGISTRY_FIELDS,errors)
    effective_dates=check_file(root,'effective-dates.csv',EFFECTIVE_DATE_FIELDS,errors)
    effective_by_id={}
    for line,r in effective_dates:
        doc=r['document_id'].strip(); published=r['publishedDate'].strip(); effective=r['effectiveDate'].strip()
        if doc in effective_by_id: errors.append(f"effective-dates.csv:{line}: duplicate document_id {doc!r}")
        effective_by_id[doc]=(line, published, effective)
        if not published or not date_bounds(published): errors.append(f"effective-dates.csv:{line}: invalid publishedDate {published!r}")
        if effective and not date_bounds(effective): errors.append(f"effective-dates.csv:{line}: invalid effectiveDate {effective!r}")
    required_effective_ids={"EU-ESRS-2023","EU-SFDR-2019"}
    missing=required_effective_ids-set(effective_by_id)
    if missing: errors.append(f"effective-dates.csv: missing required document_id(s) {sorted(missing)!r}")
    required_enacted_versions={"EU-ESRS-2023":"enacted OJ text", "EU-SFDR-2019":"enacted OJ text"}
    seen_enacted=set()
    for line,r in versions:
        doc=r['document_id'].strip()
        if doc in required_enacted_versions and r['version_or_period'].strip()==required_enacted_versions[doc]:
            seen_enacted.add(doc)
            companion_line=effective_by_id.get(doc)
            if companion_line is not None:
                companion_line, published_date, effective_date = companion_line
                # publishedDate is the authoritative publication field; the version ledger
                # records the publication date in valid_or_effective_from for enacted OJ text.
                ledger_date = r['valid_or_effective_from'].strip()
                if ledger_date != published_date:
                    errors.append(f"versions.csv:{line}: valid_or_effective_from {ledger_date!r} conflicts with effective-dates.csv:{companion_line} publishedDate {published_date!r} for {doc}")
    missing_enacted=set(required_enacted_versions)-seen_enacted
    if missing_enacted: errors.append(f"versions.csv: missing required document/version record(s) {sorted(missing_enacted)!r}")
    keys=defaultdict(list)
    for line,r in versions:
        status=r['status'].strip()
        if status not in STATUSES: errors.append(f"versions.csv:{line}: unknown status {status!r}")
        start,end=r['valid_or_effective_from'].strip(),r['valid_or_effective_to'].strip()
        a=date_bounds(start) if start else None; b=date_bounds(end) if end else None
        if start and not a: errors.append(f"versions.csv:{line}: invalid effective-from date {start!r}")
        if end and not b: errors.append(f"versions.csv:{line}: invalid effective-to date {end!r}")
        if not start and end: errors.append(f"versions.csv:{line}: effective-to without effective-from")
        if a and b and a[0]>b[1]: errors.append(f"versions.csv:{line}: end date precedes start")
        # Do not collapse historical snapshots or language mirrors; duplicates must match every key field.
        key=(r['document_id'].strip(),r['version_or_period'].strip(),start,end,r['local_file'].strip())
        keys[key].append(line)
        local=r['local_file'].strip()
        if status=="downloaded" and not local:
            errors.append(f"versions.csv:{line}: downloaded row has empty local_file")
        if status=="downloaded" and local and not (root/local).is_file():
            errors.append(f"versions.csv:{line}: downloaded row local_file is not a valid file path: {local}")
        elif local and not (root/local).is_file():
            message=f"versions.csv:{line}: local file missing: {local}"
            (errors if status=="downloaded" else warnings).append(message)
        m=SHA_RE.search(r['notes'])
        if m and local and (root/local).is_file():
            got=hashlib.sha256((root/local).read_bytes()).hexdigest()
            if got.lower()!=m.group(1).lower(): errors.append(f"versions.csv:{line}: SHA-256 mismatch for {local}")
    sums=root/"official_sources"/"SHA256SUMS.txt"
    try:
        seen_sum_paths={}
        for line,text in enumerate(sums.read_text(encoding="utf-8").splitlines(),1):
            if not text.strip(): continue
            parts=text.split(None,1)
            if len(parts)!=2 or not re.fullmatch(r"[0-9a-fA-F]{64}",parts[0]):
                errors.append(f"SHA256SUMS.txt:{line}: malformed checksum entry"); continue
            path=parts[1].lstrip("* ")
            normalized=Path(path).as_posix()
            if normalized in seen_sum_paths:
                errors.append(f"SHA256SUMS.txt:{line}: duplicate normalized path {normalized!r} (first listed on line {seen_sum_paths[normalized]})")
            else: seen_sum_paths[normalized]=line
            target=root/path
            if not target.is_file(): errors.append(f"SHA256SUMS.txt:{line}: listed file missing: {path}"); continue
            actual=hashlib.sha256(target.read_bytes()).hexdigest()
            if actual.lower()!=parts[0].lower(): errors.append(f"SHA256SUMS.txt:{line}: SHA-256 mismatch for {path}")
    except OSError as e: errors.append(f"SHA256SUMS.txt: cannot read: {e}")
    for key,lines in keys.items():
        if len(lines)>1: errors.append(f"versions.csv: duplicate version key {key!r} on rows {lines}")
    for line,r in registry:
        local=r['local_file'].strip()
        if local and not (root/local).is_file(): warnings.append(f"registry.csv:{line}: local file missing: {local}")
    if errors:
        print(f"FAIL: {len(errors)} error(s), {len(warnings)} warning(s)")
        for x in errors: print('ERROR: '+x)
    else: print('PASS: columns, statuses, dates, keys and present-file hashes validated')
    for x in warnings: print('WARNING: '+x)
    return 1 if errors else 0
if __name__=='__main__': raise SystemExit(main())
