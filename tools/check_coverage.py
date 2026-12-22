#!/usr/bin/env python3
import csv,hashlib,re,sys,subprocess,datetime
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
           pr.get('unit',''), pr.get('automation',''), pr.get('locator',''),
           binding.get(rid, {}).get('module_path',''), binding.get(rid, {}).get('lean_declaration',''),
           binding.get(rid, {}).get('positive_test',''), binding.get(rid, {}).get('negative_test',''),
           binding.get(rid, {}).get('boundary_test','')]
 return hashlib.sha256('\x1f'.join(str(x) for x in fields).encode()).hexdigest()
def lean_declaration_exists(full_name):
 parts=full_name.split('.')
 if len(parts)<2:return False
 short=parts[-1]
 # Constructor references like `...IndiaBRSRFlow.Issue.renewableExceedsTotal`
 # name an inductive type in the middle; try the full prefix as namespace first,
 # then the parent namespace (the type segment is not part of it).
 namespaces=['.'.join(parts[:-1])]
 if len(parts)>=3: namespaces.append('.'.join(parts[:-2]))
 for f in (R/'GlobalESGLean').rglob('*.lean'):
  text=f.read_text(encoding='utf-8',errors='ignore')
  for namespace in namespaces:
   stack=[]; inductive=None
   for line in text.splitlines():
    m=re.match(r'^\s*namespace\s+([A-Za-z0-9_.]+)\s*$',line)
    if m: stack.extend(m.group(1).split('.')); continue
    m=re.match(r'^\s*end(?:\s+([A-Za-z0-9_.]+))?\s*$',line)
    if m:
     if m.group(1):
      target=m.group(1).split('.')
      if stack[-len(target):]==target: del stack[-len(target):]
     elif stack: stack.pop()
     inductive=None
     continue
    m=re.match(r'^\s*(?:theorem|def|abbrev|structure|inductive|class|instance)\s+([A-Za-z_][A-Za-z0-9_\']*)',line)
    if m:
     if m.group(1)==short and '.'.join(stack)==namespace:return True
     inductive=m.group(1) if line.strip().startswith(('inductive','structure')) else None
     continue
    if inductive and '.'.join(stack)==namespace:
     # constructor lines: | A | B | C  (possibly with : Type / = ... payloads)
     if re.match(r'^\s*\|',line) or re.match(r'^\s*[A-Za-z_][A-Za-z0-9_\']*\s*(?::|=|$)',line):
      for tok in re.findall(r"[A-Za-z_][A-Za-z0-9_']*",line):
       if tok==short and tok not in ('inductive','structure'):
        # token appears as a constructor candidate in this inductive block
        if re.search(r'\|\s*'+re.escape(short)+r'\b|\b'+re.escape(short)+r'\s*(?::|=)',line):
         return True
 return False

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
 # Batch raw results are independently checked and never merged into formal review counts.
 for rel in ('results/A1.csv','results/A2.csv','results/A3.csv','results/A4.csv'):
  q=batch/rel
  if not q.is_file(): continue
  h,rs=rows(q)
  required={'document_id','version_or_period','valid_or_effective_from','valid_or_effective_to','official_source_url','finding','evidence_locator','content_verified','sha256'}
  for col in sorted(required-set(h)):e(q,1,f'缺失字段 {col}')
  keys_seen={}
  for n,r in enumerate(rs,2):
   k=(r.get('document_id','').strip(),r.get('version_or_period','').strip())
   if not all(k):e(q,n,'批次版本键缺失')
   elif k in keys_seen:e(q,n,f'批次重复版本键 {k[0]}/{k[1]}（首见第 {keys_seen[k]} 行）')
   else:keys_seen[k]=n
   cv=r.get('content_verified','').strip().lower()
   if cv in ('yes','true','是','verified') and not r.get('evidence_locator','').strip():e(q,n,'批次 content_verified 已核实但证据定位为空')
   if 'FLAG' in r.get('document_id','') and '2022' in r.get('version_or_period','') and cv in ('yes','true','是','verified') and re.search(r'history|later|current|沿革|后版',r.get('evidence_locator','')+' '+r.get('notes',''),re.I):e(q,n,'2022 FLAG 仅有后版沿革证据，不能标记已核实')
   sha=r.get('sha256','').strip().lower()
   if sha and not re.fullmatch(r'[0-9a-f]{64}',sha):e(q,n,'批次 sha256 必须为完整 64 位十六进制摘要')
   if sha and re.fullmatch(r'0{64}',sha):e(q,n,'批次摘要与台账不符（全零摘要）')
   vf=r.get('valid_or_effective_from','').strip();vt=r.get('valid_or_effective_to','').strip()
   for label,d in (('valid_or_effective_from',vf),('valid_or_effective_to',vt),('checked_on',r.get('checked_on','').strip())):
    if d and not re.fullmatch(r'\d{4}(?:-\d{2}){0,2}',d):e(q,n,f'字段 {label} 日期格式错误 {d!r}')
   # Calendar validity: a well-formed but impossible date (e.g. 2026-02-31)
   # must be reported, not silently accepted.
   for label,d in (('valid_or_effective_from',vf),('valid_or_effective_to',vt),('checked_on',r.get('checked_on','').strip())):
    if d and re.fullmatch(r'\d{4}-\d{2}-\d{2}',d):
     try: datetime.date.fromisoformat(d)
     except ValueError: e(q,n,f'字段 {label} 不是有效日历日期 {d!r}')
   if vf and vt and vf>vt:e(q,n,f'批次日期倒置：{vf}>{vt}')
   for label,url in (('official_source_url',r.get('official_source_url','').strip()),('final_url',r.get('final_url','').strip())):
    if url and not re.match(r'^https?://[^\s]+$',url):e(q,n,f'批次网址字段 {label} 无效 {url!r}')
   if rel.endswith(('A2.csv','A4.csv')) and r.get('relationship_finding','').strip().lower() in ('confirmed','verified','yes') and not r.get('evidence_locator','').strip():e(q,n,'关系确认缺少证据定位')
   if rel.endswith(('A2.csv','A4.csv')) and r.get('relationship_finding','').strip().lower() in ('confirmed','verified','yes') and re.search(r'candidate relation rows|候选关系|summary|摘要',r.get('evidence_locator',''),re.I):e(q,n,'关系确认缺少直接关系依据；摘要/候选别名不能确认')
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
 relation_file=batch/'relations.csv'
 if relation_file.is_file():
  _,relation_rows=rows(relation_file)
  for n,relrow in enumerate(relation_rows,2):
   if relrow.get('review_status','').strip().lower() in ('confirmed','verified','yes'):
    for idcol,vercol in (('from_document_id','from_version'),('to_document_id','to_version')):
     endpoint=(relrow.get(idcol,'').strip(),relrow.get(vercol,'').strip())
     if not all(endpoint) or endpoint not in ledger_keys:e(relation_file,n,f'关系端点键未在主台账登记 {endpoint[0]}/{endpoint[1]}')
    if not relrow.get('evidence_url','').strip() or not relrow.get('evidence_locator','').strip():e(relation_file,n,'关系确认缺少直接依据（evidence_url/evidence_locator）；需核对 A7 结论')
    elif re.search(r'candidate relation rows|候选关系|summary|摘要|仅为台账|仅为库存|versions\.csv|inventory\.csv',relrow.get('evidence_locator',''),re.I):e(relation_file,n,'关系确认缺少直接关系依据；台账/候选/摘要不能替代 A7 确认')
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
   if 'FLAG' in r.get('document_id','') and '2022' in r.get('version_or_period','') and cv in ('yes','true','是','verified') and re.search(r'history|later|current|沿革|后版',r.get('evidence_locator','')+' '+r.get('notes',''),re.I):e(p,n,'2022 FLAG 仅有后版沿革证据，不能标记已核实')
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
   # Pilot bindings carry Lean declaration references; prose descriptions are not declarations.
   if p.name in ('P02.csv','P04.csv','P06.csv') and decl and decl.lower() not in ('none','not applicable'):
    for name in (x.strip() for x in re.split(r'[;|]',decl) if x.strip()):
     if ' ' in name:
      continue  # prose description, not a fully-qualified declaration
     if not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_']*(?:\.[A-Za-z_][A-Za-z0-9_']*)+",name):
      e(p,n,f'lean_declaration 格式无效 {name}')
     elif not lean_declaration_exists(name):e(p,n,f'lean_declaration 未在 Lean 导入环境可解析 {name}')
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
     if expected and expected!=digest:e(p,n,f'复核材料摘要不匹配（ID {rid}，表 {p.name}）；材料已变更，需重审')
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
      material=r.get('material_commit','').strip()
      if not re.fullmatch(r'[0-9a-fA-F]{7,40}',material):
       e(p,n,f'材料版本错误：无效 material_commit {material!r}（ID {rid}）')
      else:
       mq=subprocess.run(['git','cat-file','-e',material+'^{commit}'],cwd=R,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
       if mq.returncode:e(p,n,f'材料版本错误：不存在 material_commit {material}（ID {rid}）')
       else:
        changed=subprocess.run(['git','diff','--quiet',material+'^{commit}',head.stdout.strip() if head.returncode==0 else 'HEAD','--','GlobalESGLean'],cwd=R)
        if changed.returncode==1:w(p,n,f'材料源码版本与当前不同：material_commit {material}（ID {rid}）；需确认材料基线')
        elif changed.returncode>1:e(p,n,f'无法比较 material_commit {material}（ID {rid}）')
  for rid,states in statuses.items():
   if states & {'pass','passed','approved'} and states & {'pending','changes_requested'}:e(p,1,f'矛盾复核状态 {rid}：同一复核表同时存在相反结论')
 

 # A pass in either formal table requires a matching row in the other review table.
 formal_reviews={}
 for cat in ('text','code'):
  _, rr=rows(B/'reviews'/f'{cat}.csv')
  formal_reviews[cat]={r.get('requirement_id','').strip() for r in rr if r.get('result','').strip().lower() in ('pass','passed','approved')}
 for cat,other in (('text','code'),('code','text')):
  _, rr=rows(B/'reviews'/f'{cat}.csv'); states={r.get('requirement_id','').strip():r.get('result','').strip().lower() for r in rr}
  for rid in sorted(formal_reviews[other]):
   if rid not in states:e(B/'reviews'/f'{cat}.csv',1,f'缺失复核 ID {rid}（对照另一正式复核表的通过记录）')
   elif states[rid] not in ('pass','passed','approved'):e(B/'reviews'/f'{cat}.csv',1,f'单侧撤回复核 ID {rid}：另一正式复核表仍为通过')
 # Validate raw batch reviews with the same review rules, but keep their counts separate.
 batch_states={}
 for name in ('text','code'):
  p=batch/'review'/f'{name}.csv'; h,rs=rows(p); seen={}
  required={'requirement_id','reviewer','reviewed_on','revision','result','evidence'}
  for col in sorted(required-set(h)):e(p,1,f'缺失字段 {col}')
  for n,r in enumerate(rs,2):
   rid=r.get('requirement_id','').strip(); state=r.get('result','').strip().lower()
   if not rid:e(p,n,'缺失 requirement_id')
   elif rid in seen:e(p,n,f'批次重复行 ID {rid}（首见第 {seen[rid]} 行）')
   else:seen[rid]=n
   batch_states.setdefault(rid,{})[name]=state
   if state not in ('pass','passed','approved','pending','changes_requested','rejected'):e(p,n,f'非法复核状态 {state!r}（ID {rid}）')
   if state in ('pass','passed','approved'):
    for field in ('reviewer','reviewed_on','evidence','material_sha256','result_commit','material_commit'):
     if not r.get(field,'').strip():e(p,n,f'批次通过记录缺少 {field}（ID {rid}）')
    if rid in provision:
     dg=r.get('material_sha256','').strip().lower(); actual=reviewed_digest(rid,provision,binding_rows,provision_keys)
     if dg and dg!=actual:e(p,n,f'批次复核材料摘要不匹配（ID {rid}，表 {p.name}）')
    dg=r.get('material_sha256','').strip().lower()
    if re.fullmatch(r'0{64}',dg):e(p,n,f'批次复核材料摘要不匹配（全零；ID {rid}，表 {p.name}）')
    for field in ('result_commit','material_commit'):
     ref=r.get(field,'').strip()
     if ref and re.fullmatch(r'[0-9a-fA-F]{7,40}',ref):
      q=subprocess.run(['git','cat-file','-e',ref+'^{commit}'],cwd=R,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
      if q.returncode:e(p,n,f'批次材料版本错误：不存在 {field} {ref}（ID {rid}）')
     elif ref:e(p,n,f'批次无效 {field} {ref}（ID {rid}）')
 # Scenario 04: a batch text-side pass whose code-side row was deleted entirely
 # must be listed (pending on the code side is allowed; a missing row is not).
 for rid,states in sorted(batch_states.items()):
  if states.get('text') in ('pass','passed','approved') and 'code' not in states:
   e(batch/'review'/'code.csv',1,f'缺失批次复核 ID {rid}（批次原文侧为通过，代码侧行被删除）')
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
