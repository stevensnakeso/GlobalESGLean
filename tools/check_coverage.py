#!/usr/bin/env python3
import csv,hashlib,re,sys,subprocess
from pathlib import Path
R=Path(__file__).resolve().parents[1]; B=R/'docs/coverage'; ERR=[]
def e(p,n,s): ERR.append(f'{p}:{n}: {s}')
def rows(p):
 try:
  with p.open(encoding='utf-8-sig',newline='') as f: d=csv.DictReader(f); return d.fieldnames or [],list(d)
 except Exception as x:e(p,1,f'CSV读取失败 {x}');return [],[]
def main():
 result={}
 for p in sorted((B/'sources').glob('A*.csv')):
  h,rs=rows(p)
  for n,r in enumerate(rs,2):
   k=(r.get('document_id','').strip(),r.get('version_or_period','').strip())
   if not all(k):e(p,n,'版本键缺失')
   result[k]=r
 dispatch={}
 for p in sorted((B/'dispatch').glob('*.csv')):
  _,dr=rows(p)
  for r in dr: dispatch[(r.get('document_id','').strip(),r.get('version_or_period','').strip())]=True
 for k in sorted(set(dispatch)-set(result)): e(B/'sources',1,f'缺失来源版本键 {k[0]}/{k[1]}')
 # The source ledger is authoritative for provisions; the broader inventory includes screening placeholders.
 # Provisions may reference ANY ledger version, not only the 44 dispatch keys.
 keys=set(result)
 ledger=R/'official_sources/versions.csv'
 if ledger.is_file():
  _,vers=rows(ledger)
  for item in vers:
   ik=(item.get('document_id','').strip(),item.get('version_or_period','').strip())
   if all(ik): keys.add(ik)
 modsfile=B/'inventory/modules.csv'; mh,mrs=rows(modsfile); module_set={r.get('module_path','').strip() for r in mrs}
 tracked=subprocess.run(['git','ls-files','GlobalESGLean'],cwd=R,capture_output=True,text=True)
 if tracked.returncode==0:
  expected={x.strip() for x in tracked.stdout.splitlines() if x.strip().endswith('.lean')}
  missing_modules=expected-module_set
  for m in sorted(missing_modules):e(modsfile,1,f'缺失模块 {m}（未列入 modules.csv；权威清单为 git ls-files）')
 for p in sorted((B/'inventory').glob('*.csv')):
  h,rs=rows(p)
  if 'module_path' in h:
   for n,r in enumerate(rs,2):
    vals={v.strip() for v in re.split(r'[;|]',r.get('module_path','')) if v.strip()}
    if vals and not vals & module_set:e(p,n,f'缺失模块 {r.get("module_path","")}')
 provision={}; provision_keys={}
 for p in sorted((B/'provisions').glob('*.csv')):
  h,rs=rows(p)
  for n,r in enumerate(rs,2):
   rid=r.get('requirement_id','').strip(); provision[rid]=r
   k=(r.get('document_id','').strip(),r.get('version_or_period','').strip()); provision_keys[rid]=k
   if k not in keys:e(p,n,f'无匹配的来源版本 {k[0]}/{k[1]}')
 for p in sorted((B/'bindings').glob('*.csv')):
  h,rs=rows(p)
  if 'requirement_id' not in h:continue
  for n,r in enumerate(rs,2):
   if r.get('implementation','').strip().lower()=='implemented':
    for x in ('lean_declaration','positive_test','negative_test','module_path'):
     if not r.get(x,'').strip() or r.get(x,'').strip().lower() in ('none','not applicable'):e(p,n,f'implemented 证据不足：{x}')
    refs={x.strip() for x in re.split(r'[;|]',r.get('module_path','')) if x.strip()}
    if refs and not refs & module_set:e(p,n,f'implemented 模块未登记 {r.get("module_path","")}')
    for m in refs:
     if not (R/m).is_file():e(p,n,f'implemented 模块不存在 {m}')
 # two independent review files keyed by unique requirement ID
 for name in ('text','code'):
  p=B/'reviews'/f'{name}.csv'; h,rs=rows(p)
  if not rs:e(p,2,'复核表为空，不能声称双审通过')
  for n,r in enumerate(rs,2):
   rid=r.get('requirement_id','').strip()
   if rid not in provision:e(p,n,f'复核 requirement_id 无效 {rid}')
   if r.get('result','').strip().lower() in ('pass','passed','approved'):
    commit=r.get('result_commit','').strip()
    if not re.fullmatch(r'[0-9a-fA-F]{7,40}',commit):e(p,n,f'无效 result_commit {commit}')
    else:
     q=subprocess.run(['git','cat-file','-e',commit+'^{commit}'],cwd=R,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
     if q.returncode:e(p,n,f'不存在的提交 result_commit {commit}')
 # report-linked downgrade: each binding declared implemented must map back to requirement state if present.
 for p in sorted((B/'bindings').glob('*.csv')):
  _,rs=rows(p)
  for n,r in enumerate(rs,2):
   rid=r.get('requirement_id','').strip(); status=r.get('implementation','').strip().lower()
   if status=='none' and provision.get(rid,{}).get('automation','').strip().lower()=='executable':e(p,n,f'实现复核失效：可执行要求 {rid} 当前无实现')
   if status=='implemented' and rid not in provision:e(p,n,f'实现复核无效：无条款 {rid}')
 if ERR:print('\n'.join(ERR));print(f'FAIL: {len(ERR)} error(s)');return 1
 print('PASS: coverage tables structurally consistent; source keys, modules, independent reviews and implementation evidence checked');return 0
if __name__=='__main__':sys.exit(main())
