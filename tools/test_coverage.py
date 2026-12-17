#!/usr/bin/env python3
"""Isolated synthetic regression tests; each case mutates one fixture condition."""
import csv,shutil,subprocess,tempfile
from pathlib import Path
SRC=Path(__file__).resolve().parent/'check_coverage.py'
def put(p,header,records):
 p.parent.mkdir(parents=True,exist_ok=True)
 with p.open('w',encoding='utf-8',newline='') as f:
  w=csv.DictWriter(f,fieldnames=header);w.writeheader();w.writerows(records)
def run(mut=None):
 with tempfile.TemporaryDirectory() as td:
  root=Path(td); (root/'tools').mkdir(); shutil.copy(SRC,root/'tools/check_coverage.py')
  d=root/'docs/coverage'; src=d/'sources/A.csv'; prov=d/'provisions/P.csv'; inv=d/'inventory/I.csv'
  sh=['document_id','version_or_period','valid_or_effective_from','valid_or_effective_to','issuer','official_source_url','local_file','status','notes','content_verified','evidence_locator','sha256','finding']
  rows=[dict(document_id='D',version_or_period='V1',valid_or_effective_from='2020-01-01',valid_or_effective_to='',issuer='I',official_source_url='https://x',local_file='',status='ok',notes='',content_verified='no',evidence_locator='',sha256='',finding='')]
  ph=['requirement_id','pilot_id','document_id','version_or_period','locator','source_ref','kind','subject','period','condition','requirement','exceptions','unit','automation','blocker','status','lean_declaration','counterexample_test']
  prs=[dict(requirement_id='R1',pilot_id='P1',document_id='D',version_or_period='V1',locator='x',kind='clause',requirement='Do X',automation='executable',status='pending',lean_declaration='X.rule',counterexample_test='X.test')]
  put(src,sh,rows);put(prov,ph,prs);put(inv,['scope_id','complete'],[dict(scope_id='all',complete='yes')])
  if mut: mut(d,src,prov,rows,prs,sh,ph)
  return subprocess.run(['python3',str(root/'tools/check_coverage.py')],capture_output=True,text=True)
def cases():
 tests=[]
 def duplicate(d,s,p,rs,prs,sh,ph): put(s,sh,rs+[dict(rs[0])])
 tests.append(('missing-result-and-duplicate-key',duplicate,'重复键'))
 def evidence(d,s,p,rs,prs,sh,ph):rs[0].update(content_verified='yes',finding='maintenance page');put(s,sh,rs)
 tests.append(('maintenance-page-marked-verified',evidence,'资料证据冲突'))
 def digest(d,s,p,rs,prs,sh,ph):
  import hashlib
  f=d.parents[1]/'fake.pdf'; f.parent.mkdir(parents=True,exist_ok=True); f.write_bytes(b'content');rs[0].update(local_file=str(f.relative_to(d.parents[1])),sha256='0'*64);put(s,sh,rs)
 tests.append(('local-file-digest-mismatch',digest,'摘要错配'))
 def date(d,s,p,rs,prs,sh,ph):rs[0].update(valid_or_effective_to='2019-01-01');put(s,sh,rs)
 tests.append(('effective-end-before-start',date,'日期错误'))
 def ref(d,s,p,rs,prs,sh,ph):prs[0]['version_or_period']='missing';put(p,ph,prs)
 tests.append(('broken-source-version',ref,'断开的来源关联'))
 def collision(d,s,p,rs,prs,sh,ph):put(p,ph,prs+[dict(prs[0],requirement='Different obligation')])
 tests.append(('same-id-different-obligation',collision,'ID冲突'))
 def classification(d,s,p,rs,prs,sh,ph):prs[0]['automation']='metadata complete';put(p,ph,prs)
 tests.append(('metadata-counted-complete',classification,'分类和统计错误'))
 def missingtest(d,s,p,rs,prs,sh,ph):prs[0].update(status='implemented',counterexample_test='');put(p,ph,prs)
 tests.append(('implemented-without-negative-test-locator',missingtest,'缺失的声明或测试定位'))
 def missingdecl(d,s,p,rs,prs,sh,ph):prs[0].update(status='implemented',lean_declaration='');put(p,ph,prs)
 tests.append(('implemented-without-lean-declaration',missingdecl,'缺失的声明或测试定位'))
 def reviews(d,s,p,rs,prs,sh,ph):put(d/'reviews/R.csv',['requirement_id','source_review','code_review','result_commit'],[dict(requirement_id='R1',source_review='',code_review='pass',result_commit='')])
 tests.append(('missing-or-stale-review',reviews,'复核证据'))
 correct=run();print(f'correct-sample exit={correct.returncode}');passed=correct.returncode==0
 for name,mut,needle in tests:
  result=run(mut);hit=needle in result.stdout;print(f'{name} exit={result.returncode} diagnostic={hit}');passed &= result.returncode!=0 and hit
 return 0 if passed else 1
if __name__=='__main__':raise SystemExit(cases())
