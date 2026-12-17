#!/usr/bin/env python3
"""Verify Lean SHA-256 references against ledger and source bytes.

Record-first design (Round-4 P1-02): explicit source markers in comments
(Source:, Companion translation:, See also, ...) enumerate BINDING RECORDS
first; digests are then paired to records by position. Exemptions
(translation-mirror / informational-link) apply per record, never to a whole
comment. SHA declarations without an explicit record marker are still
validated as standalone references (old behaviour) so the current snapshot
passes; their disposition is reported.
"""
import csv, hashlib, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

HASH_DECL = re.compile(
    r'(?i)sha-?256\b(?:\s*\(first\s+12(?:\s+digits)?\))?\s*(?:prefix\b\s*)?(?:[:`( =]+|\s)+([^\s`;,.)]*)')
HASH_VALID = re.compile(r'(?i)^[0-9a-f]{8,64}$')
SOURCE_PATH = re.compile(
    r'(?i)(?:official_sources/[^\s`;,]+|/[^\s`;,]*official_sources/[^\s`;,]+|[A-Za-z0-9_.-]+\.(?:pdf|html|htm|docx?))')
RECORD_MARKER = re.compile(
    r'(?i)\b(Source|Provenance|Companion translation|Translation mirror|Translated from)\s*:(?!=)\s*')
# Informational markers may be keyword-style without a colon.
RECORD_MARKER_KEYWORD = re.compile(
    r'(?i)\b(See also|Further reading|Informational link|Background link)\s*(?::(?!=)\s*|\s+)')

def find_records_markers(body):
    marks = list(RECORD_MARKER.finditer(body))
    kw = list(RECORD_MARKER_KEYWORD.finditer(body))
    for k in kw:
        if not any(abs(k.start() - m.start()) < 40 for m in marks):
            marks.append(k)
    marks.sort(key=lambda m: m.start())
    return marks

KIND_PRIMARY = 'provision-source'
KIND_MIRROR = 'translation-mirror'
KIND_INFO = 'informational-link'

def marker_kind(text):
    t = text.lower()
    if t.startswith('source') or t.startswith('provenance'):
        return KIND_PRIMARY
    if t.startswith('companion translation') or t.startswith('translation mirror') or t.startswith('translated from'):
        return KIND_MIRROR
    return KIND_INFO

def normalize_path(path, root):
    return path.removeprefix(str(root.resolve()).rstrip('/') + '/').lstrip('/')

def enumerate_comment_records(text, root):
    """Enumerate source records from comment blocks AND uncovered source lines.

    Segments are comment blocks (/-- ... -/ and -- line comments) plus any
    uncovered lines that contain a source marker or a SHA declaration, so
    raw-text fixtures and bare citations are enumerated like real ones.
    """
    records = []
    spans = [(m.start(), m.end()) for m in re.finditer(r'/-[\s\S]*?-/|--[^\n]*', text)]
    lines = text.splitlines(keepends=True)
    pos = 0
    line_spans = []
    for l in lines:
        line_spans.append((pos, pos + len(l)))
        pos += len(l)
    def is_covered(s, e):
        return any(cs <= s and e <= ce for cs, ce in spans)
    segments = list(spans)
    for ls, le in line_spans:
        if is_covered(ls, le):
            continue
        seg = text[ls:le]
        if find_records_markers(seg) or HASH_DECL.search(seg):
            segments.append((ls, le))
    for s, e in segments:
        body = text[s:e]
        base = s
        marks = find_records_markers(body)
        comment_records = []
        for i, m in enumerate(marks):
            end = marks[i + 1].start() if i + 1 < len(marks) else len(body)
            scope = body[m.end():end]
            paths = [x.group(0).rstrip('.') for x in SOURCE_PATH.finditer(scope)]
            pre = body[max(0, m.start() - 120):m.start()]
            pre_paths = [x.group(0).rstrip('.') for x in SOURCE_PATH.finditer(pre)]
            path = paths[0] if paths else (pre_paths[-1] if pre_paths else None)
            kind = marker_kind(m.group(1))
            pos2 = s + m.start()
            comment_records.append({'kind': kind, 'path': normalize_path(path, root) if path else None,
                                    'marker_pos': pos2, 'label': m.group(1)})
        digests = [{'token': d.group(1).strip(), 'pos': s + d.start()}
                   for d in HASH_DECL.finditer(body)]
        seen_tokens = set()
        unique_digests = []
        for d in digests:
            if d['token'] and d['token'].lower() in seen_tokens:
                continue
            seen_tokens.add((d['token'] or '').lower())
            unique_digests.append(d)
        digests = unique_digests
        comment_records = [
            r for r in comment_records
            if r['path'] or any(
                d['token'] and d['token'].lower() not in ('prefix', 'prefixes', 'first')
                for d in digests)
        ]
        seen_sources = set()
        merged = []
        for r in comment_records:
            key = (r['kind'], r['path'])
            if key in seen_sources:
                continue
            seen_sources.add(key)
            merged.append(r)
        comment_records = merged
        if comment_records or digests:
            records.append({'seg_start': s, 'seg_text': body,
                            'records': comment_records, 'digests': digests})
    return records

def load_ledger(root):
    problems = []
    rows = []
    ledger = root / 'official_sources/hashes.csv'
    try:
        with ledger.open(encoding='utf-8', newline='') as f:
            rows = list(csv.DictReader(f))
    except OSError as e:
        return [f'hashes.csv cannot read: {e}'], set(), {}, dict(
            declarations=0, valid_digests=0, bound_paths=0, missing=0,
            exempted=0, mirror_records=0, info_records=0, digests=0)
    digests = set()
    by_path = {}
    for n, r in enumerate(rows, 2):
        digest = r.get('sha256_full', '').strip().lower()
        local = r.get('local_file', '').strip()
        if not re.fullmatch(r'[0-9a-f]{64}', digest):
            problems.append(f'hashes.csv:{n}: invalid full SHA-256 digest {digest!r}')
            continue
        if not local:
            problems.append(f'hashes.csv:{n}: empty local_file')
            continue
        path = (root / local).resolve()
        try:
            path.relative_to(root.resolve())
        except ValueError:
            problems.append(f'hashes.csv:{n}: local_file escapes repository root: {local}')
            continue
        if not path.is_file():
            problems.append(f'hashes.csv:{n}: local file missing: {local}')
            continue
        actual = hashlib.sha256(path.read_bytes()).hexdigest()
        if actual != digest:
            problems.append(
                f'hashes.csv:{n}: full SHA-256 mismatch for {local}: ledger={digest}, actual={actual}')
        digests.add(digest)
        by_path.setdefault(Path(local).as_posix(), set()).add(digest)
    return problems, digests, by_path

def permitted_for(by_path, path):
    permitted = by_path.get(path, set())
    if not permitted:
        permitted = set().union(*(v for k, v in by_path.items()
                                  if k.endswith('/' + path) or k == path)) if by_path else set()
    return permitted or set()

def _verify_full(root: Path):
    lean = root / 'GlobalESGLean'
    ledger_problems, digests, by_path = load_ledger(root)
    problems = list(ledger_problems)
    stats = dict(declarations=0, valid_digests=0, bound_paths=0, missing=0,
                 exempted=0, mirror_records=0, info_records=0)
    disposition = []
    for p in sorted(lean.rglob('*.lean')) if lean.exists() else []:
        text = p.read_text(encoding='utf-8')
        rel = p.relative_to(root).as_posix()
        for block in enumerate_comment_records(text, root):
            c = block['seg_text']
            base_line = text.count('\n', 0, block['seg_start']) + 1
            comment_recs = block['records']
            comment_digests = block['digests']
            # Assign digests to records by position: the last record whose
            # marker precedes the digest; digests before all markers go to
            # the first record. Digests in comments without records are
            # standalone references.
            assigned = {i: [] for i in range(len(comment_recs))}
            standalone = []
            for d in comment_digests:
                if not d['token']:
                    # An empty declaration is its own missing record; keep its
                    # position for path context.
                    standalone.append(d)
                    continue
                target = None
                for i, r in enumerate(comment_recs):
                    if r['marker_pos'] <= d['pos']:
                        target = i
                if target is None and comment_recs:
                    target = 0
                if target is None:
                    standalone.append(d)
                else:
                    assigned[target].append(d['token'])
            # A record with extra digest tokens keeps the first; the rest
            # become standalone references (validated, mirror-exemptible).
            for i, r in enumerate(comment_recs):
                toks = assigned[i]
                if len(toks) > 1:
                    standalone.extend({'token': t, 'pos': -1} for t in toks[1:])
                    assigned[i] = toks[:1]
            # Implicit pairing: leftover unique paths in this comment pair
            # positionally with leftover digests (multi-source comments such
            # as ESRS.lean / ClimateFAQ2026.lean), matching the historical
            # count-equality behaviour.
            taken_paths = {r['path'] for r in comment_recs if r['path']}
            all_paths = list(dict.fromkeys(
                x.group(0).rstrip('.') for x in SOURCE_PATH.finditer(block['seg_text'])))
            leftover_paths = [pp for pp in all_paths if pp not in taken_paths]
            leftover_tokens = [d['token'] for d in standalone if d['token']]
            if leftover_paths and len(leftover_paths) == len(leftover_tokens):
                for pp, tok in zip(leftover_paths, leftover_tokens):
                    comment_recs.append({'kind': KIND_PRIMARY, 'path': normalize_path(pp, root),
                                         'marker_pos': -1, 'label': '(implicit)'})
                    assigned[len(comment_recs) - 1] = [tok]
                standalone = [d for d in standalone if not d['token'] or
                              d['token'] not in leftover_tokens]
                leftover_paths = []
            # Leftover primary paths with no digest at all in the comment:
            # report as missing-digest records (plan experiment 2), but only
            # when the comment actually cites at least one digest (prose-only
            # mentions are not flagged).
            elif leftover_paths and any(
                    d['token'] and d['token'].lower() not in ('prefix', 'prefixes', 'first')
                    for d in comment_digests):
                for pp in leftover_paths:
                    comment_recs.append({'kind': KIND_PRIMARY, 'path': normalize_path(pp, root),
                                         'marker_pos': -1, 'label': '(path-only)'})
                    assigned[len(comment_recs) - 1] = []
                leftover_paths = []
            # (Standalone digests are processed by the dedicated loop below;
            # do not also convert them into records, or they count twice.)
            def check_token(token, rec_path, kind, loc, extra=''):
                if token and token.lower() in ('prefix', 'prefixes', 'first'):
                    return
                stats['declarations'] += 1
                if not token:
                    if kind == KIND_PRIMARY:
                        stats['missing'] += 1
                        problems.append(f'{loc}: missing digest for {rec_path or "(no source path)"} [{kind}]{extra}')
                        disposition.append(f'{loc}: {kind.upper()} missing-digest ({rec_path or "no path"}){extra}')
                    else:
                        stats['exempted'] += 1
                        disposition.append(f'{loc}: {kind.upper()} exempt (empty){extra}')
                    return
                if not HASH_VALID.fullmatch(token):
                    if kind == KIND_PRIMARY:
                        stats['missing'] += 1
                        problems.append(f'{loc}: malformed SHA-256 declaration {token!r} for {rec_path or "(no source path)"} [{kind}]{extra}')
                        disposition.append(f'{loc}: {kind.upper()} malformed ({token!r}){extra}')
                    else:
                        stats['exempted'] += 1
                        disposition.append(f'{loc}: {kind.upper()} exempt (malformed {token!r}){extra}')
                    return
                hits = {x for x in digests if x.startswith(token.lower())}
                if len(hits) != 1:
                    if kind == KIND_PRIMARY:
                        problems.append(f'{loc}: {token} resolves to {len(hits)} full digests for {rec_path or "(no source path)"}{extra}')
                        disposition.append(f'{loc}: {kind.upper()} unresolvable ({token} -> {len(hits)}){extra}')
                    else:
                        stats['exempted'] += 1
                        disposition.append(f'{loc}: {kind.upper()} exempt (unresolvable {token}){extra}')
                    return
                stats['valid_digests'] += 1
                if kind != KIND_PRIMARY:
                    stats['exempted'] += 1
                    if rec_path:
                        perm = permitted_for(by_path, rec_path)
                        if hits & perm:
                            stats['bound_paths'] += 1
                            disposition.append(f'{loc}: {kind.upper()} digest verified vs {rec_path}{extra}')
                        else:
                            problems.append(f'{loc}: {kind} digest {token} does not match its path {rec_path}{extra}')
                            disposition.append(f'{loc}: {kind.upper()} path-mismatch ({token} vs {rec_path}){extra}')
                    else:
                        disposition.append(f'{loc}: {kind.upper()} exempt (no path){extra}')
                    return
                # primary record
                if not rec_path:
                    stats['missing'] += 1
                    problems.append(f'{loc}: missing source path for digest {token}{extra}')
                    disposition.append(f'{loc}: PRIMARY missing-path (digest {token}){extra}')
                    return
                perm = permitted_for(by_path, rec_path)
                if hits & perm:
                    stats['bound_paths'] += 1
                    disposition.append(f'{loc}: PRIMARY bound ({token} -> {rec_path}){extra}')
                else:
                    problems.append(f'{loc}: digest {token} does not match source path {rec_path} (hits={len(hits)}){extra}')
                    disposition.append(f'{loc}: PRIMARY path-mismatch ({token} vs {rec_path}){extra}')
            for i, r in enumerate(comment_recs):
                loc = f'{rel}:{text.count(chr(10), 0, r["marker_pos"]) + 1}'
                kind = r['kind']
                if kind == KIND_MIRROR:
                    stats['mirror_records'] += 1
                if kind == KIND_INFO:
                    stats['info_records'] += 1
                toks = assigned[i]
                check_token(toks[0] if toks else '', r['path'], kind, loc)
                if not toks and kind != KIND_PRIMARY:
                    pass
            for d in standalone:
                loc = f'{rel}:{text.count(chr(10), 0, d["pos"]) + 1}' if d['pos'] >= 0 else f'{rel}:?'
                # Path context: the last source path preceding the digest in
                # the same segment; fall back to a unique path, else none.
                seg_paths = [(x.start(), x.group(0).rstrip('.'))
                             for x in SOURCE_PATH.finditer(block['seg_text'])]
                before = [pp for ps, pp in seg_paths if ps < d['pos']]
                if before:
                    path = before[-1]
                else:
                    uniq = list(dict.fromkeys(pp for _, pp in seg_paths))
                    path = uniq[0] if len(uniq) == 1 else None
                norm = normalize_path(path, root) if path else None
                # An empty declaration already reported through a path-only
                # leftover record is not counted twice.
                if not d['token'] and any(
                        r['path'] == norm and r['label'] == '(path-only)'
                        for r in comment_recs):
                    continue
                check_token(d['token'], norm, KIND_PRIMARY, loc,
                             extra=' [standalone reference]')
    stats['digests'] = len(digests)
    return problems, stats, disposition

def verify(root: Path):
    """Backwards-compatible two-value interface (problems, stats)."""
    problems, stats, _ = _verify_full(root)
    return problems, stats

def main():
    problems, stats, disposition = _verify_full(ROOT)
    report = ('declarations={declarations} valid-digests={valid_digests} '
              'bound-paths={bound_paths} missing={missing} exempted={exempted} '
              '(mirrors={mirror_records}, info={info_records})').format(**stats)
    if problems:
        print(f'FAIL: {len(problems)} problem(s); {report}; {stats["digests"]} full digests verified')
        print('\n'.join(problems))
        return 1
    if not stats['declarations']:
        print(f'FAIL: no SHA-256 declarations found; {report}')
        return 1
    print(f'PASS: {report}; {stats["digests"]} full digests verified against local files')
    if '--dispositions' in sys.argv:
        print('\n'.join(disposition))
    return 0

if __name__ == '__main__':
    raise SystemExit(main())