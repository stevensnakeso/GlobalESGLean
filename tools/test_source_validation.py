#!/usr/bin/env python3
"""Negative fixtures: path mismatch, ambiguous digest prefix, and empty downloaded path fail."""
import csv, hashlib, importlib.util, subprocess, sys, tempfile
from pathlib import Path
ROOT=Path(__file__).resolve().parent.parent
spec=importlib.util.spec_from_file_location('verify_hash_prefixes',ROOT/'tools/verify_hash_prefixes.py')
verify=importlib.util.module_from_spec(spec); spec.loader.exec_module(verify)

def put_csv(path, fields, rows):
    with path.open('w',encoding='utf-8',newline='') as f:
        w=csv.DictWriter(f,fieldnames=fields); w.writeheader(); w.writerows(rows)

def main():
    with tempfile.TemporaryDirectory() as d:
        root=Path(d); (root/'official_sources').mkdir(); (root/'GlobalESGLean').mkdir()
        content=b'actual source bytes'; (root/'official_sources/a.bin').write_bytes(content)
        real=hashlib.sha256(content).hexdigest()
        fields=['document_id','sha256_full','local_file','notes_sha_reference']
        # Distinct full digests share eight chars, making the sample Lean prefix ambiguous.
        rows=[{'document_id':'x','sha256_full':real,'local_file':'official_sources/a.bin','notes_sha_reference':''},
              {'document_id':'y','sha256_full':real[:8]+'f'*56,'local_file':'official_sources/a.bin','notes_sha_reference':''}]
        put_csv(root/'official_sources/hashes.csv',fields,rows)
        (root/'GlobalESGLean/sample.lean').write_text(f'-- sha256={real[:8]}\n',encoding='utf-8')
        problems,_=verify.verify(root)
        assert any('full SHA-256 mismatch' in x for x in problems), problems
        assert any('resolves to 2 full digests' in x for x in problems), problems
        # Empty hash-sidecar path is also rejected.
        rows[1]['local_file']=''; put_csv(root/'official_sources/hashes.csv',fields,rows)
        problems,_=verify.verify(root)
        assert any('empty local_file' in x for x in problems), problems
        # Ledger fixture: both a missing/mismatched path and an empty path must fail.
        with tempfile.TemporaryDirectory() as d:
            root=Path(d); (root/'official_sources').mkdir()
            vers={'document_id':'x','version_or_period':'v1','valid_or_effective_from':'2024','valid_or_effective_to':'','issuer':'I','official_source_url':'https://example.invalid','local_file':'official_sources/not-the-source.pdf','status':'downloaded','notes':''}
            put_csv(root/'official_sources/versions.csv', ['document_id','version_or_period','valid_or_effective_from','valid_or_effective_to','issuer','official_source_url','local_file','status','notes'],[vers])
            put_csv(root/'official_sources/registry.csv',['id','jurisdiction','region','issuer','title','document_type','status_or_scope','language','official_url','local_file','notes'],[])
            put_csv(root/'official_sources/effective-dates.csv',['document_id','publishedDate','effectiveDate'],[
                {'document_id':'EU-ESRS-2023','publishedDate':'2023','effectiveDate':''},{'document_id':'EU-SFDR-2019','publishedDate':'2019','effectiveDate':''}])
            (root/'official_sources/SHA256SUMS.txt').write_text('',encoding='utf-8')
            def run(): return subprocess.run([sys.executable,str(ROOT/'tools/check_ledger.py'),'--root',str(root)],capture_output=True,text=True)
            cp=run()
            assert cp.returncode!=0 and 'not a valid file path' in cp.stdout, cp.stdout+cp.stderr
            vers['local_file']=''; put_csv(root/'official_sources/versions.csv', ['document_id','version_or_period','valid_or_effective_from','valid_or_effective_to','issuer','official_source_url','local_file','status','notes'],[vers])
            cp=run()
            assert cp.returncode!=0 and 'downloaded row has empty local_file' in cp.stdout, cp.stdout+cp.stderr
        # Real companion dates are authoritative by document id, not hard-coded.
        with tempfile.TemporaryDirectory() as d:
            root=Path(d); (root/'official_sources').mkdir()
            vfields=['document_id','version_or_period','valid_or_effective_from','valid_or_effective_to','issuer','official_source_url','local_file','status','notes']
            rows=[]
            for doc, pub in [('EU-ESRS-2023','2023-12-22'),('EU-SFDR-2019','2019-12-09')]:
                rows.append(dict(document_id=doc,version_or_period='enacted OJ text',valid_or_effective_from=pub,valid_or_effective_to='',issuer='EU',official_source_url='https://example.invalid',local_file='',status='official-live-link-only',notes=''))
            put_csv(root/'official_sources/versions.csv',vfields,rows)
            put_csv(root/'official_sources/registry.csv',['id','jurisdiction','region','issuer','title','document_type','status_or_scope','language','official_url','local_file','notes'],[])
            ed=[{'document_id':'EU-ESRS-2023','publishedDate':'2023-12-22','effectiveDate':''},{'document_id':'EU-SFDR-2019','publishedDate':'2019-12-09','effectiveDate':''}]
            put_csv(root/'official_sources/effective-dates.csv',['document_id','publishedDate','effectiveDate'],ed)
            (root/'official_sources/SHA256SUMS.txt').write_text('',encoding='utf-8')
            def ledger(): return subprocess.run([sys.executable,str(ROOT/'tools/check_ledger.py'),'--root',str(root)],capture_output=True,text=True)
            cp=ledger(); assert cp.returncode==0, cp.stdout+cp.stderr
            ed[0]['publishedDate']='2023-12-21'; put_csv(root/'official_sources/effective-dates.csv',['document_id','publishedDate','effectiveDate'],ed)
            cp=ledger(); assert 'publishedDate' in cp.stdout and 'EU-ESRS-2023' in cp.stdout and '2023-12-21' in cp.stdout, cp.stdout+cp.stderr
            ed[0]['publishedDate']='2023-12-22'; put_csv(root/'official_sources/effective-dates.csv',['document_id','publishedDate','effectiveDate'],ed)
            rows[0]['version_or_period']='wrong version'; put_csv(root/'official_sources/versions.csv',vfields,rows)
            cp=ledger(); assert 'missing required document/version' in cp.stdout, cp.stdout+cp.stderr
            # Duplicate normalized paths are errors even when the checksums are equal.
            digest='0'*64; (root/'official_sources/a').write_text('x')
            (root/'official_sources/SHA256SUMS.txt').write_text(f'{digest} official_sources/a\n{digest} official_sources/./a\n',encoding='utf-8')
            cp=ledger(); assert 'duplicate normalized path' in cp.stdout, cp.stdout+cp.stderr
    # Reference binding fixtures: digest must match the referenced local source path.
    with tempfile.TemporaryDirectory() as d:
        root=Path(d); (root/'official_sources').mkdir(); (root/'GlobalESGLean').mkdir()
        a=b'building module source'; b=b'PCAF source'
        (root/'official_sources/building.html').write_bytes(a)
        (root/'official_sources/pcaf.html').write_bytes(b)
        da=hashlib.sha256(a).hexdigest(); db=hashlib.sha256(b).hexdigest()
        fields=['document_id','sha256_full','local_file','notes_sha_reference']
        rows=[{'document_id':'building','sha256_full':da,'local_file':'official_sources/building.html','notes_sha_reference':''},
              {'document_id':'pcaf','sha256_full':db,'local_file':'official_sources/pcaf.html','notes_sha_reference':''}]
        put_csv(root/'official_sources/hashes.csv',fields,rows)
        source='official_sources/building.html'
        def ref(text): (root/'GlobalESGLean/sample.lean').write_text(text,encoding='utf-8'); return verify.verify(root)[0]
        # Regression reproduction: HK's path bound to PCAF digest must fail, whether
        # digest is on the same line or the immediately adjacent comment line.
        hkpath='official_sources/asia-pacific/HK/HK_GHG_Buildings_Accounting_Guidelines_2026.pdf'
        for hktext in (f'Source: `{hkpath}`, SHA-256 (first 12): `{db[:12]}`',
                       f'Source: `{hkpath}`\nSHA-256 (first 12): `{db[:12]}`'):
            problems=ref(hktext)
            assert problems, f'HK/PCAF cross-binding unexpectedly accepted: {hktext}'
        # 1. Correct-reference control.
        assert not ref(f'Provenance: `{source}`, SHA256: `{da[:12]}`'), 'correct reference rejected'
        # Same-comment binding; adjacent independent -- comments cannot borrow a path.
        problems=ref(f'-- Source: `{source}`\n-- SHA-256: `{da[:12]}`')
        assert any('missing source path' in p or 'unbound' in p for p in problems), problems

        problems=ref(f'-- SHA-256 abc')
        _, stats=verify.verify(root)
        assert any('malformed SHA-256' in p for p in problems), problems
        assert stats['declarations']==1 and stats['valid_digests']==0 and stats['bound_paths']==0, stats
        # Empty digest must be enumerated, not silently dropped.
        problems=ref('SHA256:')
        _, stats=verify.verify(root)
        assert stats['declarations']==1 and stats['valid_digests']==0 and stats['missing']==1, stats
        assert any('missing digest' in p and 'sample.lean:1' in p for p in problems), problems
        # Correct cross-line binding and explicit missing B digest.
        assert not ref(f'/-! Source: {source}\nOfficial publication details\nSHA256: {da[:12]} -/'), 'correct cross-line reference rejected'
        problems=ref(f'Source: {source} SHA256: {da[:12]} and official_sources/pcaf.html')
        _, stats=verify.verify(root)
        assert stats['declarations']==2 and stats['missing']==1 and stats['bound_paths']==1, (problems,stats)
        assert any('missing digest' in p and 'official_sources/pcaf.html' in p for p in problems), problems
        # Explicit empty B declaration is also a failure, not a 1/1 pass.
        problems=ref(f'Source: {source} SHA256: {da[:12]} and official_sources/pcaf.html SHA256:')
        _, stats=verify.verify(root)
        assert stats['declarations']==2 and stats['missing']==1 and stats['bound_paths']==1, (problems,stats)
        assert any('sample.lean:1' in p and 'official_sources/pcaf.html' in p and 'missing digest' in p for p in problems), problems
        # Translation mirrors and informational links are explicitly exempt.
        problems=ref(f'Translation mirror: official_sources/pcaf.html SHA256: {db[:12]}')
        _, stats=verify.verify(root)
        assert not problems and stats['exempted']==1, (problems,stats)
        problems=ref(f'See also official_sources/pcaf.html SHA256: {db[:12]}')
        _, stats=verify.verify(root)
        assert not problems and stats['exempted']==1, (problems,stats)
        # Multiple sources on one line and leading text on later lines exercise offsets.
        assert not ref(f'cite {source} {da[:12]} and official_sources/pcaf.html {db[:12]}'), 'same-line multiple sources rejected'
        assert not ref(f'/-! leading words then {source}\nmore leading text SHA256 {da[:12]} -/'), 'second-line leading-text reference rejected'
        # 2. Swap two valid, globally unique digests: must reject path mismatch.
        problems=ref(f'Provenance: `{source}`, SHA256: `{db[:12]}`')
        assert any('source path' in p.lower() or 'unbound' in p.lower() for p in problems), problems
        # 3. Same text with multiple ledger versions must remain resolvable by exact path.
        rows.append({'document_id':'building-v2','sha256_full':da,'local_file':'official_sources/building.html','notes_sha_reference':''})
        put_csv(root/'official_sources/hashes.csv',fields,rows)
        assert not ref(f'Provenance: `{source}`, SHA256: `{da[:12]}`'), 'same-text versions rejected'
        # 4. Unrecognizable source-path format must be rejected rather than globally accepted.
        problems=ref(f'Provenance: source unknown, SHA256: `{da[:12]}`')
        assert any('source path' in p.lower() or 'unbound' in p.lower() for p in problems), problems
    # Real module reproduction: preserve the actual HK path and replace its digest
    # with the digest belonging to the PCAF source. Run same-line and adjacent-line forms.
    hk=ROOT/'GlobalESGLean/Sources/HK/BuildingGHG2026.lean'
    original=hk.read_text(encoding='utf-8')
    old='36888642f6f0'; pcaf='ca60a5d6b417'
    assert old in original, 'baseline HK digest missing'
    with tempfile.TemporaryDirectory() as d:
        root=Path(d); (root/'official_sources/asia-pacific/HK').mkdir(parents=True); (root/'GlobalESGLean/Sources/HK').mkdir(parents=True)
        # Both local payloads are represented by their authoritative full digests.
        hkfile=root/'official_sources/asia-pacific/HK/HK_GHG_Buildings_Accounting_Guidelines_2026.pdf'; hkfile.write_bytes(b'hk')
        pcafile=root/'official_sources/pcaf.pdf'; pcafile.write_bytes(b'pcaf')
        dh=hashlib.sha256(b'hk').hexdigest(); dp=hashlib.sha256(b'pcaf').hexdigest()
        put_csv(root/'official_sources/hashes.csv',fields,[
            {'document_id':'hk','sha256_full':dh,'local_file':'official_sources/asia-pacific/HK/HK_GHG_Buildings_Accounting_Guidelines_2026.pdf','notes_sha_reference':''},
            {'document_id':'pcaf','sha256_full':dp,'local_file':'official_sources/pcaf.pdf','notes_sha_reference':''}])
        source_line='Source: `official_sources/asia-pacific/HK/HK_GHG_Buildings_Accounting_Guidelines_2026.pdf`.'
        hash_line='SHA-256 `36888642f6f0`; Environment and Ecology Bureau / Electrical and Mechanical Services Department, 2026 edition.'
        for header in (f'{source_line}, SHA-256 (first 12): `{dp[:12]}`',
                       f'{source_line}\nSHA-256 (first 12): `{dp[:12]}`'):
            body=original.replace(source_line+'\n'+hash_line,header)
            target=root/'GlobalESGLean/Sources/HK/BuildingGHG2026.lean'; target.write_text(body,encoding='utf-8')
            problems,_=verify.verify(root)
            assert any('does not match source path' in x for x in problems), problems
    print('PASS: reference-binding control, swapped digests, multiple versions, and unrecognizable format')
    print('PASS: failure fixtures rejected path/digest mismatch, ambiguous digest prefix, and empty paths')
if __name__=='__main__': main()
