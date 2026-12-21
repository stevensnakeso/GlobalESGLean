#!/usr/bin/env python3
import csv,hashlib,re,sys,subprocess
from pathlib import Path
R=Path(__file__).resolve().parents[1]; B=R/'docs/coverage'; ERR=[]; WARN=[]
def e(p,n,s): ERR.append(f'{p}:{n}: {s}')
def w(p,n,s): WARN.append(f'{p}:{n}: WARNING: {s}')
def rows(p):
 try:
  with p.open(encoding='utf-8-sig',newline='') as f:
   d=csv.DictReader(f); records=list(d); header=d.fieldnames or []
   for line,row in enumerate(records,2):
    if None in row:e(p,line,'列数错位：多余字段')
    if any(v is None for k,v in row.items() if k is not None):e(p,line,'列数错位：缺少字段')
   # Normalize None (short rows) to '' so downstream .strip() calls stay safe.
   for row in records:
    for k in list(row):
     if row[k] is None: row[k]=''
    if row.get(None) is not None: row.pop(None,None)
   return header,records
 except Exception as x:e(p,1,f'CSV读取失败 {x}');return [],[]
def reviewed_digest(rid, provision, binding, version):
 # Review conclusion is deliberately excluded: digest binds the material's fixed fields.
 pr = provision.get(rid, {})
 fields = [version.get(rid, ()), pr.get('requirement',''), pr.get('subject',''),
           pr.get('period',''), pr.get('condition',''), pr.get('exceptions',''),
           pr.get('unit',''), pr.get('automation',''),
           binding.get(rid, {}).get('module_path',''), binding.get(rid, {}).get('lean_declaration',''),
           binding.get(rid, {}).get('positive_test',''), binding.get(rid, {}).get('negative_test',''),
           binding.get(rid, {}).get('boundary_test','')]
 return hashlib.sha256('\x1f'.join(str(x) for x in fields).encode()).hexdigest()
def main():
 result={}
 # Batch-02 raw deliveries remain independently authoritative inputs: never infer their presence from merged formal tables.
 batch=B/'batch-02'
 for rel in ('results/A1.csv','results/A2.csv','results/A3.csv','results/A4.csv','review/sources.csv','review/text.csv','review/code.csv'):
  q=batch/rel
  if not q.is_file(): e(q,1,'本批原始交付缺失')
  else:
   hh,rr=rows(q)
   if not rr:e(q,2,'本批原始交付为空')
 seen_keys={}
 ledger_digests={}
 ledger=R/'official_sources/versions.csv'
 ledger_keys=set()
 if ledger.is_file():
  _,vers=rows(ledger)
  for item in vers:
   ik=(item.get('document_id','').strip(),item.get('version_or_period','').strip())
   if all(ik): ledger_keys.add(ik)
   m=re.search(r'sha256=([0-9a-f]{64})',item.get('notes','') or '')
   if m and all(ik): ledger_digests[ik]=m.group(1)
 for p in sorted((B/'sources').glob('A*.csv')):
  h,rs=rows(p)
  for n,r in enumerate(rs,2):
   k=(r.get('document_id','').strip(),r.get('version_or_period','').strip())
   if not all(k):e(p,n,'版本键缺失')
   if k in seen_keys:e(p,n,f'重复版本键 {k[0]}/{k[1]}（首见于 {seen_keys[k]}）')
   else: seen_keys[k]=p.name
   cv=r.get('content_verified','').strip().lower()
   if cv in ('yes','true','是') and not r.get('evidence_locator','').strip():
    e(p,n,'content_verified 为已核实但证据定位为空')
   if r.get('finding','').strip().lower()=='blocked' and cv in ('yes','true','是'):
    e(p,n,'被阻塞来源不得标记 content_verified=yes')
   sha=r.get('sha256','').strip().lower()
   if sha and not re.fullmatch(r'[0-9a-f]{64}',sha):e(p,n,'sha256 必须为完整 64 位十六进制摘要')
   k2=(r.get('document_id','').strip(), r.get('version_or_period','').strip())
   if sha and re.fullmatch(r'0{64}',sha): e(p,n,'摘要与台账不符（全零摘要）')
   if sha and k2 in ledger_digests and re.fullmatch(r'[0-9a-f]{64}',sha) and sha!=ledger_digests[k2]:
    e(p,n,f'摘要与台账不符 {sha[:12]}… vs {ledger_digests[k2][:12]}…')
   vf=r.get('valid_or_effective_from','').strip(); vt=r.get('valid_or_effective_to','').strip()
   if vf and vt and vf>vt:e(p,n,f'日期倒置：生效结束 {vt} 早于起始 {vf}')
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
 # The 721-row inventory is expected to enumerate every master-ledger version key.
 inv=B/'inventory/inventory.csv'; _,invrows=rows(inv)
 invkeys={(r.get('document_id','').strip(),r.get('version_or_period','').strip()) for r in invrows if r.get('document_id','').strip() and r.get('version_or_period','').strip()}
 for k in sorted(ledger_keys-invkeys):e(inv,1,f'主台账版本键在 inventory.csv 缺失 {k[0]}/{k[1]}')
 for k in sorted(invkeys-ledger_keys):e(inv,1,f'inventory.csv 存在未登记主台账键 {k[0]}/{k[1]}')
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
    for module in vals:
     if module not in module_set:e(p,n,f'缺失模块 {module}')
     if not (R/module).is_file():e(p,n,f'模块路径不存在 {module}')
 provision={}; provision_keys={}; obligation={}
 for p in sorted((B/'provisions').glob('*.csv')):
  h,rs=rows(p)
  for n,r in enumerate(rs,2):
   rid=r.get('requirement_id','').strip(); provision[rid]=r
   text=r.get('requirement','').strip()
   if rid in obligation and obligation[rid]!=text:e(p,n,f'ID 冲突 {rid}：同一编号对应不同义务')
   obligation[rid]=text
   k=(r.get('document_id','').strip(),r.get('version_or_period','').strip()); provision_keys[rid]=k
   if k not in ledger_keys:e(p,n,f'无匹配的主台账版本 {k[0]}/{k[1]}')
 binding_ids=set(); binding_status={}; binding_rows={}
 for p in sorted((B/'bindings').glob('*.csv')):
  h,rs=rows(p)
  if 'requirement_id' not in h:continue
  for n,r in enumerate(rs,2):
   rid=r.get('requirement_id','').strip()
   if rid: binding_ids.add(rid)
   if rid and rid not in provision:e(p,n,f'实现映射断链：条款 {rid} 不存在')
   status=r.get('implementation','').strip().lower()
   if status not in ('implemented','partial','none'):e(p,n,f'非法实现状态 {status!r}；仅允许 implemented/partial/none')
   if rid in binding_status: e(p,n,f'重复映射 {rid}；要求每个条款恰有一条状态记录')
   binding_status[rid]=status; binding_rows[rid]=r
   if rid:
    for module in (x.strip() for x in re.split(r'[;|]',r.get('module_path','')) if x.strip()):
     if not (R/module).is_file():e(p,n,f'模块路径不存在 {module}')
   decl=r.get('lean_declaration','').strip()
   # P02 carries Lean declaration references; prose descriptions elsewhere are not declarations.
   if p.name=='P02.csv' and decl and decl.lower() not in ('none','not applicable'):
    for name in (x.strip() for x in re.split(r'[;|]',decl) if x.strip()):
     if '.' in name:
      short=name.rsplit('.',1)[-1]
      if not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_']*",short):e(p,n,f'lean_declaration 格式无效 {name}')
      elif not any(re.search(r'(?m)^\s*(?:theorem|def|abbrev|structure|inductive|class|instance)\s+'+re.escape(short)+r'\b',f.read_text(encoding='utf-8',errors='ignore')) for f in (R/'GlobalESGLean').rglob('*.lean')):
       e(p,n,f'lean_declaration 未在 Lean 源码中找到 {name}')
 for p in sorted((B/'bindings').glob('*.csv')):
  h,rs=rows(p)
  if 'requirement_id' not in h:continue
  for n,r in enumerate(rs,2):
   if r.get('implementation','').strip().lower()=='implemented':
    for x in ('lean_declaration','positive_test','negative_test','boundary_test','module_path'):
     if not r.get(x,'').strip() or r.get(x,'').strip().lower() in ('none','not applicable'):e(p,n,f'implemented 证据不足：{x}')
    refs={x.strip() for x in re.split(r'[;|]',r.get('module_path','')) if x.strip()}
    for module in refs:
     if module not in module_set:e(p,n,f'implemented 模块未登记 {module}')
    for m in refs:
     if not (R/m).is_file():e(p,n,f'implemented 模块不存在 {m}')
 for rid,pr in provision.items():
  if pr.get('automation','').strip().lower()=='executable' and rid not in binding_ids:e(B/'bindings',1,f'可执行要求缺失映射 {rid}')
 # Every provision has exactly one authoritative implementation status; this makes the three-way total auditable.
 for rid in sorted(set(provision)-set(binding_status)):e(B/'bindings',1,f'缺失实现映射 {rid}')
 for rid in sorted(set(binding_status)-set(provision)):e(B/'bindings',1,f'实现映射无条款 {rid}')
 # two independent review files keyed by unique requirement ID
 for name in ('text','code'):
  p=B/'reviews'/f'{name}.csv'; h,rs=rows(p)
  if not rs:e(p,2,'复核表为空，不能声称双审通过')
  statuses={}
  for n,r in enumerate(rs,2):
   rid=r.get('requirement_id','').strip()
   if rid not in provision:e(p,n,f'复核 requirement_id 无效 {rid}')
   result_state=r.get('result','').strip().lower()
   statuses.setdefault(rid,set()).add(result_state)
   if result_state in ('pass','passed','approved'):
    for field in ('reviewer','reviewed_on','evidence'):
     if not r.get(field,'').strip():e(p,n,f'通过复核缺少 {field}（ID {rid}）')
    if rid in provision:
     digest=reviewed_digest(rid,provision,binding_rows,provision_keys)
     expected=r.get('material_sha256','').strip().lower()
     if expected and expected!=digest:e(p,n,f'复核材料摘要不匹配（ID {rid}）；材料已变更，需重审')
     elif not expected:e(p,n,f'复核材料摘要缺失（ID {rid}）；通过项不能计入有效通过数')
   if result_state in ('pass','passed','approved'):
    if r.get('revision','').strip()!=rid:w(p,n,f'复核 revision 未绑定 requirement_id {rid}；原通过记录待确认')
    commit=r.get('result_commit','').strip()
    if not re.fullmatch(r'[0-9a-fA-F]{7,40}',commit):e(p,n,f'无效 result_commit {commit}')
    else:
      head=subprocess.run(['git','rev-parse','HEAD'],cwd=R,capture_output=True,text=True)
      if head.returncode==0 and commit.lower()!=head.stdout.strip().lower():
       changed=subprocess.run(['git','diff','--quiet',commit+'^{commit}',head.stdout.strip(),'--','GlobalESGLean'],cwd=R)
       if changed.returncode==1:e(p,n,f'源码提交不匹配 result_commit {commit}；源码已变更，复核失效，需重审')
       elif changed.returncode>1:e(p,n,f'无法比较 result_commit {commit} 与当前源码')
       else:w(p,n,f'历史 result_commit {commit}：仅非 Lean 文件变更，复核继续有效')
      q=subprocess.run(['git','cat-file','-e',commit+'^{commit}'],cwd=R,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
      if q.returncode:e(p,n,f'不存在的提交 result_commit {commit}')
  for rid,states in statuses.items():
   if states & {'pass','passed','approved'} and states & {'pending','changes_requested'}:e(p,1,f'矛盾复核状态 {rid}：同一复核表同时存在相反结论')
 

 # report-linked downgrade: each binding declared implemented must map back to requirement state if present.
 for p in sorted((B/'bindings').glob('*.csv')):
  _,rs=rows(p)
  for n,r in enumerate(rs,2):
   rid=r.get('requirement_id','').strip(); status=r.get('implementation','').strip().lower()
   if status=='none' and provision.get(rid,{}).get('automation','').strip().lower()=='executable':e(p,n,f'实现复核失效：可执行要求 {rid} 当前无实现')
   if status=='implemented' and rid not in provision:e(p,n,f'实现复核无效：无条款 {rid}')
 if WARN:print('\n'.join(WARN))
 if ERR:print('\n'.join(ERR));print(f'FAIL: {len(ERR)} error(s)');return 1
 print('PASS: coverage tables structurally consistent; source keys, modules, independent reviews and implementation evidence checked');return 0
if __name__=='__main__':sys.exit(main())
