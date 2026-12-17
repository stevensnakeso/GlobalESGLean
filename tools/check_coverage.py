#!/usr/bin/env python3
import csv,hashlib,re,sys
from pathlib import Path
R=Path(__file__).resolve().parents[1]; B=R/'docs/coverage'; ERR=[]
def e(p,n,s): ERR.append(f'{p}:{n}: {s}')
def rows(p):
 try:
  with p.open(encoding='utf-8-sig',newline='') as f:
   d=csv.DictReader(f); return d.fieldnames or [],list(d)
 except Exception as x: e(p,1,f'CSV读取失败 {x}'); return [],[]
def main():
 sources={}; provision_ids={}; complete_scope=False
 paths=sorted(B.rglob('*.csv'), key=lambda q: ({'sources':0,'dispatch':1,'provisions':2,'reviews':3,'inventory':4}.get(q.relative_to(B).parts[0],9),str(q)))
 for ip in (B/'inventory').glob('*.csv'):
  ih,ir=rows(ip)
  if 'complete' in ih and any(x.get('complete','').strip().lower() in ('yes','true','complete') for x in ir): complete_scope=True
 for p in paths:
  rel=p.relative_to(B); cat=rel.parts[0]; name=p.name
  fields,rs=rows(p)
  if cat in ('dispatch','sources') and name!='relations.csv':
   need={'document_id','version_or_period','valid_or_effective_from','valid_or_effective_to','issuer','official_source_url','local_file','status','notes'}
   if cat=='sources' and name.startswith('A2'): need|={'checked_on','finding','evidence_locator','content_verified','sha256'}
   if need-set(fields): e(p,1,'缺字段 '+','.join(sorted(need-set(fields))))
   seen={}
   for n,r in enumerate(rs,2):
    did=r.get('document_id','').strip(); v=r.get('version_or_period','').strip(); k=(did,v)
    if not did or not v: e(p,n,'版本键缺失')
    if k in seen: e(p,n,f'重复键 {did}/{v}')
    seen[k]=n; sources[k]=True
    a=r.get('valid_or_effective_from','').strip(); b=r.get('valid_or_effective_to','').strip()
    for d in (a,b):
     if d and not re.fullmatch(r'\d{4}(-\d{2}(-\d{2})?)?',d): e(p,n,'日期格式错误')
    if a and b and b<a: e(p,n,f'版本键 {did}/{v} 日期错误：结束日早于起始日')
    lf=r.get('local_file','').strip()
    if lf:
     q=(R/lf).resolve()
     if not q.is_relative_to(R.resolve()): e(p,n,'证据路径越界')
     elif not q.is_file(): e(p,n,f'证据路径不存在 {lf}')
     elif r.get('sha256','').strip() and hashlib.sha256(q.read_bytes()).hexdigest()!=r['sha256'].strip(): e(p,n,f'摘要错配 {lf}')
    verified=r.get('content_verified','').strip().lower() in ('yes','true','verified')
    if verified and (not r.get('evidence_locator','').strip() or 'maintenance' in (r.get('finding','')+' '+r.get('status','')).lower()): e(p,n,'资料证据冲突：已核实但无正文定位或为维护页')
  elif cat=='sources' and name=='relations.csv':
   req={'from_document_id','from_version','to_document_id','to_version','relationship_type'}
   if req-set(fields): e(p,1,'关联表缺字段 '+','.join(sorted(req-set(fields))))
   for n,r in enumerate(rs,2):
    for side in ('from','to'):
     k=(r.get(side+'_document_id','').strip(),r.get(side+'_version','').strip())
     if complete_scope and k not in sources: e(p,n,f'断开的来源关联 {k[0]}/{k[1]}')
    a=r.get('effective_from','').strip(); b=r.get('effective_to','').strip()
    if a and b and b<a:e(p,n,'版本键关系日期错误：结束日早于起始日')
  elif cat=='provisions':
   req={'requirement_id','pilot_id','document_id','version_or_period','automation','blocker'}
   if req-set(fields):e(p,1,'条款表缺字段 '+','.join(sorted(req-set(fields))))
   for n,r in enumerate(rs,2):
    k=(r.get('document_id','').strip(),r.get('version_or_period','').strip())
    if complete_scope and k not in sources:e(p,n,f'断开的来源关联 {k[0]}/{k[1]}')
    rid=r.get('requirement_id','').strip(); obligation=r.get('requirement','').strip()
    if rid in provision_ids and provision_ids[rid]!=obligation:e(p,n,f'ID冲突 {rid}')
    provision_ids[rid]=obligation
    cl=(r.get('kind','')+' '+r.get('automation','')).lower()
    if ('metadata' in cl or 'internal' in cl or 'partial' in cl or 'bounded' in cl) and 'complete' in cl:e(p,n,'分类和统计错误：非完整实现混入完整执行')
    status=r.get('status','').lower()
    if status in ('implemented','已实现'):
     for x in ('lean_declaration','counterexample_test'):
      if x in fields and not r.get(x,'').strip():e(p,n,'缺失的声明或测试定位 '+x)
  elif cat=='reviews':
   req={'source_review','code_review','result_commit'}
   keyed_by_requirement = 'requirement_id' in fields
   if not keyed_by_requirement and not ({'document_id','version_or_period'} <= set(fields)):
    e(p,1,'复核表缺键（requirement_id 或 document_id+version_or_period）')
   if req-set(fields):e(p,1,'复核表缺字段 '+','.join(sorted(req-set(fields))))
   for n,r in enumerate(rs,2):
    if r.get('source_review','').strip().lower() not in ('pass','passed','approved'):
     e(p,n,'缺失或过期的复核证据：source_review')
    result_val=r.get('result','').strip().lower()
    if result_val in ('pass','passed'):
     if r.get('code_review','').strip().lower() not in ('pass','passed','approved'):
      e(p,n,'缺失或过期的复核证据：code_review')
    if not r.get('result_commit','').strip():e(p,n,'缺失或过期的复核证据：结果定位')
 ledger=R/'official_sources/versions.csv'
 if ledger.is_file():
  _,vers=rows(ledger)
  for item in vers: sources[(item.get('document_id','').strip(),item.get('version_or_period','').strip())]=True
 if ERR: print('\n'.join(ERR)); print(f'FAIL: {len(ERR)} error(s)'); return 1
 print('PASS: available coverage tables structurally consistent (not a legal-text interpretation check)'); return 0
if __name__=='__main__':sys.exit(main())
