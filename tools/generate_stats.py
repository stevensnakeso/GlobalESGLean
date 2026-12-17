#!/usr/bin/env python3
"""Generate reproducible source-ledger statistics; Python 3 standard library only."""
import csv, datetime, pathlib, platform, shutil, subprocess
ROOT=pathlib.Path(__file__).resolve().parent.parent
src=ROOT/'official_sources'; reports=src/'_reports'
def word_count(path):
    try: text=path.read_text(encoding='utf-8',errors='replace')
    except OSError: return 0
    return len(text.split())
def main():
    py=platform.python_version(); pdftotext=shutil.which('pdftotext')
    try: pdfver=subprocess.run([pdftotext,'-v'],capture_output=True,text=True,timeout=10).stderr.splitlines()[0] if pdftotext else 'not installed'
    except Exception as e: pdfver=f'unavailable ({type(e).__name__})'
    records=list(csv.DictReader((src/'versions.csv').open(encoding='utf-8-sig',newline='')))
    local=[r['local_file'] for r in records if r.get('local_file') and (ROOT/r['local_file']).is_file()]
    files=list(src.rglob('*')); pdfs=[p for p in files if p.is_file() and p.suffix.lower()=='.pdf']
    texts=[p for p in files if p.is_file() and p.suffix.lower() in {'.txt','.md','.html','.htm'} and '_reports' not in p.parts]
    body=f'''# Official-source extraction and statistics\n\nGenerated deterministically by `python3 tools/generate_stats.py`.\n\n- Generator: tools/generate_stats.py (1.0.0)\n- Python: {py}\n- pdftotext: {pdfver}\n- As-of date: {datetime.date.today().isoformat()}\n- Version ledger records: {len(records)}\n- Version rows with existing local files: {len(local)}\n- PDF files: {len(pdfs)}\n- Text/HTML/Markdown source files: {len(texts)}\n- Whitespace-delimited words in text/HTML/Markdown source files: {sum(word_count(p) for p in texts)}\n- Lean source modules: {len(list((ROOT/'GlobalESGLean').rglob('*.lean')))}\n\nCounts include source corpus files only; PDF OCR is not performed by this script.\n'''
    reports.mkdir(parents=True,exist_ok=True); (reports/'source-stats.md').write_text(body,encoding='utf-8')
    print(body,end='')
if __name__=='__main__': main()
