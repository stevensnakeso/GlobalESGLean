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
        problems,_,_=verify.verify(root)
        assert any('full SHA-256 mismatch' in x for x in problems), problems
        assert any('resolves to 2 full digests' in x for x in problems), problems
        # Empty hash-sidecar path is also rejected.
        rows[1]['local_file']=''; put_csv(root/'official_sources/hashes.csv',fields,rows)
        problems,_,_=verify.verify(root)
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
    print('PASS: failure fixtures rejected path/digest mismatch, ambiguous digest prefix, and empty paths')
if __name__=='__main__': main()
