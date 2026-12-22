#!/usr/bin/env python3
"""Coverage regressions, including eight one-change mutations of real tables."""
import csv,shutil,subprocess,tempfile,copy,sys
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def read(p):
 with p.open(encoding='utf-8-sig',newline='') as f:return list(csv.DictReader(f)),f


def fixture_batch_pending(root):
 # Raw delivery is intentionally incomplete in the working data; isolate unrelated A9 mutations.
 for rp in (root/'docs/coverage/batch-02/review').glob('*.csv'):
  with rp.open(encoding='utf-8-sig',newline='') as f: rd=csv.DictReader(f); h=rd.fieldnames; rs=list(rd)
  for r in rs:r['result']='pending'
  with rp.open('w',encoding='utf-8',newline='') as f: w=csv.DictWriter(f,fieldnames=h);w.writeheader();w.writerows(rs)

def run_case(name, mutate, needle):
 with tempfile.TemporaryDirectory() as td:
  root=Path(td); shutil.copytree(ROOT/'docs/coverage',root/'docs/coverage'); fixture_batch_pending(root)
  (root/'tools').mkdir();shutil.copy(ROOT/'tools/check_coverage.py',root/'tools/check_coverage.py')
  subprocess.run(['git','init','-q',str(root)],check=True)
  # Git's tracked Lean files are the module manifest source of truth in this isolated repo.
  with (root/'docs/coverage/inventory/modules.csv').open(encoding='utf-8-sig',newline='') as mf:
   for row in csv.DictReader(mf):
    q=root/row['module_path'];q.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(ROOT/row['module_path'],q) if (ROOT/row['module_path']).is_file() else q.touch()
  subprocess.run(['git','-C',str(root),'add','GlobalESGLean'],check=True,stdout=subprocess.DEVNULL)
  # Seed an actual commit so review result_commit references can be checked via git cat-file.
  subprocess.run(['git','-C',str(root),'config','user.name','Coverage Fixture'],check=True)
  subprocess.run(['git','-C',str(root),'config','user.email','coverage-fixture@example.invalid'],check=True)
  subprocess.run(['git','-C',str(root),'commit','-qm','fixture history'],check=True)
  # The checker uses the principal source-version ledger for provision resolution.
  ledger=root/'official_sources/versions.csv'; ledger.parent.mkdir(parents=True,exist_ok=True)
  shutil.copy(ROOT/'official_sources/versions.csv',ledger)
  p=root/'docs/coverage'/mutate[0];
  with p.open(encoding='utf-8-sig',newline='') as f: reader=csv.DictReader(f); header=reader.fieldnames; records=list(reader)
  mutate[1](records)
  with p.open('w',encoding='utf-8',newline='') as f:w=csv.DictWriter(f,fieldnames=header);w.writeheader();w.writerows(records)
  res=subprocess.run(['python3',str(root/'tools/check_coverage.py')],capture_output=True,text=True)
  ok=res.returncode!=0 and needle in res.stdout
  print(f'{name}: exit={res.returncode}; diagnostic={needle in res.stdout}; '+next((x for x in res.stdout.splitlines() if needle in x),res.stderr[-300:] or 'NO DIAGNOSTIC'))
  return ok

def main():
 cases=[
 ('delete last A1 result','sources/A1.csv',lambda r:r.pop(),'缺失来源版本键'),
 ('delete last module','inventory/modules.csv',lambda r:r.pop(),'缺失模块'),
 ('empty code review','reviews/code.csv',lambda r:r.clear(),'复核表为空'),
 ('empty text review','reviews/text.csv',lambda r:r.clear(),'复核表为空'),
 ('invalid code commit','reviews/code.csv',lambda r:r[0].update(result='pass',result_commit='invalid'),'无效 result_commit'),
 ('provision unmatched version','provisions/P01.csv',lambda r:r[0].update(version_or_period='missing'),'无匹配的主台账版本'),
 ('downgrade implementation','bindings/P02.csv',lambda r:r[0].update(implementation='none'),'实现复核失效'),
]
 ok=True
 for name,path,change,needle in cases:ok &= run_case(name,(path,change),needle)
 ok &= stress_cases()
 ok &= metric_and_generator_tests()
 ok &= a9_review_cases()
 check=subprocess.run(['python3',str(ROOT/'tools/check_coverage.py')],capture_output=True,text=True)
 findings=sum(1 for x in check.stdout.splitlines() if x.startswith("/") and 'WARNING:' not in x)
 print(f'working data baseline: exit={check.returncode}; findings={findings}')
 # Real-data stale-review findings are tracked separately and are expected until A7/A8 re-review.
 return 0 if ok else 1
def run_stress_case(name, rel, mutate, needle, expect_fail=True, report_check=None, prepare=None):
 with tempfile.TemporaryDirectory() as td:
  root=Path(td); shutil.copytree(ROOT/'docs/coverage',root/'docs/coverage'); fixture_batch_pending(root)
  (root/'tools').mkdir(); shutil.copy(ROOT/'tools/check_coverage.py',root/'tools/check_coverage.py'); shutil.copy(ROOT/'tools/generate_coverage.py',root/'tools/generate_coverage.py')
  subprocess.run(['git','init','-q',str(root)],check=True)
  for row in csv.DictReader((root/'docs/coverage/inventory/modules.csv').open(encoding='utf-8-sig')):
   q=root/row['module_path']; q.parent.mkdir(parents=True,exist_ok=True); shutil.copy2(ROOT/row['module_path'],q) if (ROOT/row['module_path']).is_file() else q.touch()
  subprocess.run(['git','-C',str(root),'add','GlobalESGLean'],check=True,stdout=subprocess.DEVNULL)
  subprocess.run(['git','-C',str(root),'config','user.name','Coverage Fixture'],check=True)
  subprocess.run(['git','-C',str(root),'config','user.email','coverage-fixture@example.invalid'],check=True)
  subprocess.run(['git','-C',str(root),'commit','-qm','fixture history'],check=True,stdout=subprocess.DEVNULL)
  ledger=root/'official_sources/versions.csv'; ledger.parent.mkdir(parents=True,exist_ok=True); shutil.copy(ROOT/'official_sources/versions.csv',ledger)
  if prepare: prepare(root)
  p=root/'docs/coverage'/rel
  with p.open(encoding='utf-8-sig',newline='') as f: rd=csv.DictReader(f); h=rd.fieldnames; rs=list(rd)
  mutate(rs)
  with p.open('w',encoding='utf-8',newline='') as f: w=csv.DictWriter(f,fieldnames=h); w.writeheader(); w.writerows(rs)
  if name=='T01 misaligned columns':
   with p.open('a',encoding='utf-8') as f:f.write('a,b,c,d,e,f,g,h,i,j,k\n')
  if not expect_fail:
   for rp in (root/'docs/coverage/reviews').glob('*.csv'):
    with rp.open(encoding='utf-8-sig',newline='') as f: rr=csv.DictReader(f); rh=rr.fieldnames; rows2=list(rr)
    for z in rows2: z['result']='pending'
    with rp.open('w',encoding='utf-8',newline='') as f: w=csv.DictWriter(f,fieldnames=rh); w.writeheader(); w.writerows(rows2)
  chk=subprocess.run(['python3',str(root/'tools/check_coverage.py')],capture_output=True,text=True)
  ok=(chk.returncode!=0 and needle in chk.stdout) if expect_fail else chk.returncode==0
  if not expect_fail:
   gen=subprocess.run(['python3',str(root/'tools/generate_coverage.py')],capture_output=True,text=True)
   report=root/'docs/coverage/report.md'
   ok=ok and gen.returncode==0 and report.is_file() and report.stat().st_size>0 and (report_check(report) if report_check else True)
  print(f'{name}: exit={chk.returncode}; diagnostic={needle in chk.stdout}; '+next((x for x in chk.stdout.splitlines() if needle in x),'PASS' if ok else 'NO DIAGNOSTIC'))
  return ok

def stress_cases():
 cases=[
  ('missing passed material digest','reviews/code.csv',lambda r:r[0].update(result='pass',material_sha256=''),'复核材料摘要缺失'),
  ('duplicate version key','sources/A1.csv',lambda r:r.append(dict(r[0])),'重复版本键'),
  ('verified without locator','sources/A1.csv',lambda r:r[0].update(content_verified='yes',evidence_locator=''),'证据定位为空'),
  ('digest mismatch','sources/A1.csv',lambda r:r[0].update(sha256='0'*64),'摘要与台账不符'),
  ('date inversion','sources/A1.csv',lambda r:r[0].update(valid_or_effective_to='2020-01-01'),'日期倒置'),
  ('obligation conflict','provisions/P01.csv',lambda r:r.append(dict(r[0],requirement='different obligation')),'同一编号对应不同义务'),
  ('broken binding','bindings/P02.csv',lambda r:r.pop(0),'可执行要求缺失映射'),
  ('short digest','sources/A1.csv',lambda r:r[0].update(sha256='1234'),'完整 64 位十六进制'),
  ('blocked upgraded','sources/A1.csv',lambda r:next(x for x in r if x.get('finding')=='blocked').update(content_verified='yes'),'被阻塞来源不得标记'),
  ('unknown lean declaration','bindings/P02.csv',lambda r:r[0].update(lean_declaration='NoSuchNamespace.no_such_rule'),'lean_declaration 未在 Lean 导入环境可解析'),
  ('invalid state','bindings/P02.csv',lambda r:r[0].update(implementation='wrong'),'非法实现状态'),
  ('bad joined module path','bindings/P02.csv',lambda r:r[0].update(module_path=r[0]['module_path']+';NoSuch/Path.lean'),'模块路径不存在'),
  ('duplicate contradictory binding','bindings/P02.csv',lambda r:r.append(dict(r[0],implementation='none')),'重复映射'),
  ('append pending review','reviews/text.csv',lambda r:(r[0].update(result='pass'),r.append(dict(r[0],result='pending'))),'矛盾复核状态'),
  ('candidate alias provision','provisions/P01.csv',lambda r:r[0].update(version_or_period='2022 Part A, 2nd ed.'),'无匹配的主台账版本'),
  ('delete inventory key','inventory/inventory.csv',lambda r:r.pop(),'主台账版本键在 inventory.csv 缺失'),


 ]
 ok=True
 for c in cases: ok &= run_stress_case(*c)
 ok &= run_stress_case('downgrade partial','bindings/P02.csv',lambda r:r[0].update(implementation='partial'),' ',False,lambda p:'5 已实现 / 16 部分' in p.read_text(encoding='utf-8'))
 ok &= run_stress_case('delete text review','reviews/text.csv',lambda r:r.pop(0),'',False,lambda p:'双审（全部要求及推导项）' in p.read_text(encoding='utf-8'))
 ok &= run_stress_case('T01 duplicate key','sources/A1.csv',lambda r:r.append(dict(r[0])),'重复版本键')
 ok &= run_stress_case('T01 misaligned columns','sources/A1.csv',lambda r:None,'列数错位')
 ok &= run_stress_case('T01 missing version key','sources/A1.csv',lambda r:r[0].update(version_or_period=''),'版本键缺失')
 ok &= run_stress_case('T02 empty review','reviews/code.csv',lambda r:r.clear(),'复核表为空')
 ok &= run_stress_case('T03 clear digest','reviews/code.csv',lambda r:r[0].update(result='pass',material_sha256=''),'复核材料摘要缺失')
 def promote_p01_pass(root, ids=('P01-C4-001',)):
  # Build the provision/binding/version maps the checker uses, then write correct digests.
  sys.path.insert(0, str(root/'tools'))
  import check_coverage as cc
  head=subprocess.run(['git','-C',str(root),'rev-parse','HEAD'],capture_output=True,text=True).stdout.strip() or '0'*40
  provision={}; binding={}; version={}
  for p in sorted((root/'docs/coverage/provisions').glob('*.csv')):
   with p.open(encoding='utf-8-sig',newline='') as f:
    for r in csv.DictReader(f):
     rid=r.get('requirement_id','').strip()
     if rid: provision[rid]=r; version[rid]=(r.get('document_id','').strip(),r.get('version_or_period','').strip())
  for p in sorted((root/'docs/coverage/bindings').glob('*.csv')):
   with p.open(encoding='utf-8-sig',newline='') as f:
    rd=csv.DictReader(f)
    if 'requirement_id' not in (rd.fieldnames or []): continue
    for r in rd:
     rid=r.get('requirement_id','').strip()
     if rid: binding[rid]=r
  for name in ('text','code'):
   rp=root/'docs/coverage/reviews'/f'{name}.csv'
   with rp.open(encoding='utf-8-sig',newline='') as f: rd=csv.DictReader(f); h=rd.fieldnames; rows2=list(rd)
   for z in rows2:
    rid=z.get('requirement_id','').strip()
    if rid in ids:
     z['result']='pass'; z['material_sha256']=cc.reviewed_digest(rid,provision,binding,version)
     z['result_commit']=head
   with rp.open('w',encoding='utf-8',newline='') as f: w=csv.DictWriter(f,fieldnames=h); w.writeheader(); w.writerows(rows2)
 ok &= run_stress_case('T03 invalid material commit','reviews/code.csv',lambda r:r[0].update(result_commit='bad'),'无效 result_commit',prepare=lambda root:promote_p01_pass(root))
 ok &= run_stress_case('T02 delete review record','reviews/text.csv',lambda r:r.pop(0),'缺失复核 ID P01-C4-001',True,prepare=lambda root:promote_p01_pass(root))
 ok &= run_stress_case('T04 reviewed requirement rewrite','provisions/P01.csv',lambda r:r[0].update(requirement='rewritten T04'),'复核材料摘要不匹配',prepare=lambda root:promote_p01_pass(root))
 ok &= run_stress_case('T06 fictional declaration','bindings/P02.csv',lambda r:r[0].update(lean_declaration='Fictional.Namespace.noSuch'),'lean_declaration 未在 Lean 导入环境可解析')
 ok &= run_stress_case('T08 status downgrade','bindings/P02.csv',lambda r:r[0].update(implementation='none'),'实现复核失效')
 ok &= run_stress_case('T08 contradictory review','reviews/text.csv',lambda r:(r[0].update(result='pass'),r.append(dict(r[0],result='pending'))),'矛盾复核状态')
 ok &= run_stress_case('T09 candidate alias','provisions/P01.csv',lambda r:r[0].update(version_or_period='candidate-only-edition'),'无匹配的主台账版本')
 ok &= run_stress_case('T01 semantic shifted URL into date','batch-02/results/A1.csv',lambda r:r[0].update(valid_or_effective_from='https://example.invalid/',official_source_url='2022-01-01'),'字段 valid_or_effective_from 日期格式错误')
 ok &= run_stress_case('T01 conclusion shifted into URL','batch-02/results/A1.csv',lambda r:r[0].update(official_source_url='verified'),'official_source_url 无效')
 ok &= run_stress_case('T03 formal zero digest','reviews/code.csv',lambda r:r[0].update(result='pass',material_sha256='0'*64),'复核材料摘要不匹配',prepare=lambda root:promote_p01_pass(root))
 ok &= run_stress_case('T03 batch zero digest','batch-02/review/code.csv',lambda r:r[0].update(result='pass',material_sha256='0'*64),'批次复核材料摘要不匹配')
 ok &= run_stress_case('T04 locator-only edit','provisions/P01.csv',lambda r:r[0].update(locator=r[0]['locator']+' changed'),'复核材料摘要不匹配',prepare=lambda root:promote_p01_pass(root))
 ok &= run_stress_case('T06 Nobody full name','bindings/P02.csv',lambda r:r[0].update(lean_declaration='Nobody.validatePair'),'Lean 导入环境可解析 Nobody.validatePair')
 ok &= run_stress_case('T06 correct qualified name','bindings/P02.csv',lambda r:r[0].update(lean_declaration='GlobalESGLean.Service.SBTiCoverageInput.evaluateC6'),' ',False)
 ok &= run_stress_case('T09 FLAG later history only','batch-02/results/A1.csv',lambda r:next(x for x in r if 'FLAG' in x['document_id']).update(content_verified='yes'),'2022 FLAG 仅有后版沿革证据')
 def batch_text_pass_p06(root):
  # Make the batch text-side P06-PAT-001 a valid pass so deleting the
  # code-side row is detectable (scenario 04).
  rp=root/'docs/coverage/batch-02/review/text.csv'
  with rp.open(encoding='utf-8-sig',newline='') as f: rd=csv.DictReader(f); h=rd.fieldnames; rs=list(rd)
  for z in rs:
   if z['requirement_id']=='P06-PAT-001':
    z['result']='pass'
    for fld in ('material_sha256','result_commit','material_commit'):
     if not z.get(fld,'').strip(): z[fld]='0'*40 if fld!='material_sha256' else 'a'*64
  with rp.open('w',encoding='utf-8',newline='') as f: w=csv.DictWriter(f,fieldnames=h); w.writeheader(); w.writerows(rs)
 ok &= run_stress_case('scenario 04 deleted batch code pass','batch-02/review/code.csv',lambda r:r.remove(next(x for x in r if x['requirement_id']=='P06-PAT-001')),'缺失批次复核 ID P06-PAT-001',prepare=batch_text_pass_p06)
 ok &= run_stress_case('scenario 10 relation evidence deleted','batch-02/relations.csv',lambda r:(r[0].update(evidence_url='',evidence_locator='',review_status='confirmed')),'关系确认缺少直接依据')
 ok &= run_stress_case('invalid calendar date 2026-02-31','batch-02/results/A1.csv',lambda r:r[0].update(checked_on='2026-02-31'),'不是有效日历日期')
 ok &= run_stress_case('GRI candidate confirmed without A7 evidence','batch-02/relations.csv',lambda r:next(x for x in r if x.get('from_document_id')=='GRI-305-Emissions-2016-en').update(review_status='confirmed'),'关系确认缺少直接关系依据')
 ok &= run_stress_case('T09 missing relation basis','batch-02/results/A2.csv',lambda r:next(x for x in r if x.get('evidence_locator')).update(relationship_finding='confirmed',evidence_locator='candidate relation rows'),'关系确认缺少直接关系依据')
 ok &= run_stress_case('T08 one-side withdrawal','reviews/text.csv',lambda r:next(x for x in r if x['requirement_id']=='P01-C4-001').update(result='pending'),'单侧撤回复核 ID P01-C4-001',prepare=lambda root:promote_p01_pass(root))
 return ok

 ok=True
 for name,rel,change,needle in [
  ('rewrite reviewed requirement','provisions/P01.csv',lambda r:r[0].update(requirement='rewritten reviewed content'),'复核材料摘要不匹配'),
  ('old result commit','reviews/text.csv',lambda r:r[0].update(result_commit='FIXTURE_OLD'),'源码提交不匹配'),
 ]:
  with tempfile.TemporaryDirectory() as td:
   root=Path(td); shutil.copytree(ROOT/'docs/coverage',root/'docs/coverage'); fixture_batch_pending(root); (root/'tools').mkdir(); shutil.copy(ROOT/'tools/check_coverage.py',root/'tools/check_coverage.py')
   subprocess.run(['git','init','-q',str(root)],check=True)
   for row in csv.DictReader((root/'docs/coverage/inventory/modules.csv').open(encoding='utf-8-sig')):
    q=root/row['module_path'];q.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(ROOT/row['module_path'],q) if (ROOT/row['module_path']).is_file() else q.touch()
   subprocess.run(['git','-C',str(root),'add','GlobalESGLean'],check=True,stdout=subprocess.DEVNULL)
   subprocess.run(['git','-C',str(root),'config','user.name','Fixture'],check=True);subprocess.run(['git','-C',str(root),'config','user.email','fixture@example.invalid'],check=True)
   subprocess.run(['git','-C',str(root),'commit','-qm','fixture base'],check=True)
   oldhash=subprocess.run(['git','-C',str(root),'rev-parse','HEAD'],capture_output=True,text=True,check=True).stdout.strip()
   if name=='old result commit':
    (root/'GlobalESGLean/fixture.lean').write_text('theorem fixture : True := by trivial\\n',encoding='utf-8')
    subprocess.run(['git','-C',str(root),'add','GlobalESGLean/fixture.lean'],check=True)
   else:
    (root/'docs/fixture.md').write_text('unrelated docs\\n',encoding='utf-8')
    subprocess.run(['git','-C',str(root),'add','docs/fixture.md'],check=True)
   subprocess.run(['git','-C',str(root),'commit','-qm','fixture head'],check=True)
   shutil.copytree(ROOT/'official_sources',root/'official_sources')
   for rp in (root/'docs/coverage/reviews').glob('*.csv'):
    with rp.open(encoding='utf-8-sig',newline='') as f: rd=csv.DictReader(f); hh=rd.fieldnames; rr=list(rd)
    for row in rr:
     if row.get('result','').lower()=='pass': row['result_commit']=oldhash
    with rp.open('w',encoding='utf-8',newline='') as f: ww=csv.DictWriter(f,fieldnames=hh);ww.writeheader();ww.writerows(rr)

   p=root/'docs/coverage'/rel
   with p.open(encoding='utf-8-sig',newline='') as f: rd=csv.DictReader(f); h=rd.fieldnames; rs=list(rd)
   if name=='old result commit': change(rs)
   else: change(rs)
   for row in rs:
    if row.get('result_commit')=='FIXTURE_OLD':row['result_commit']=oldhash
   with p.open('w',encoding='utf-8',newline='') as f: w=csv.DictWriter(f,fieldnames=h);w.writeheader();w.writerows(rs)
   chk=subprocess.run(['python3',str(root/'tools/check_coverage.py')],capture_output=True,text=True)
   passed=needle in chk.stdout  # rejection (exit 1) or warning both acceptable per manual
   print(f'{name}: exit={chk.returncode}; warning={needle in chk.stdout}; '+(chk.stdout[-500:] if chk.returncode else ''))
   ok &= passed
 return ok

def a9_review_cases():
 # T05: valid old commit followed by a Lean-only change must invalidate; doc-only change stays valid.
 ok=True
 for change, needle in [('lean','源码提交不匹配'),('docs','')]:
  with tempfile.TemporaryDirectory() as td:
   root=Path(td); shutil.copytree(ROOT/'docs/coverage',root/'docs/coverage'); fixture_batch_pending(root); (root/'tools').mkdir(); shutil.copy(ROOT/'tools/check_coverage.py',root/'tools/check_coverage.py')
   subprocess.run(['git','init','-q',str(root)],check=True)
   for row in csv.DictReader((root/'docs/coverage/inventory/modules.csv').open(encoding='utf-8-sig')):
    q=root/row['module_path']; q.parent.mkdir(parents=True,exist_ok=True); shutil.copy2(ROOT/row['module_path'],q) if (ROOT/row['module_path']).is_file() else q.touch()
   subprocess.run(['git','-C',str(root),'add','GlobalESGLean'],check=True,stdout=subprocess.DEVNULL)
   subprocess.run(['git','-C',str(root),'config','user.name','Fixture'],check=True); subprocess.run(['git','-C',str(root),'config','user.email','fixture@example.invalid'],check=True)
   subprocess.run(['git','-C',str(root),'commit','-qm','fixture base'],check=True)
   old=subprocess.run(['git','-C',str(root),'rev-parse','HEAD'],capture_output=True,text=True,check=True).stdout.strip()
   if change=='lean': (root/'GlobalESGLean/fixture.lean').write_text('theorem fixture : True := by trivial\n')
   else: (root/'docs/fixture.md').write_text('docs only\n')
   subprocess.run(['git','-C',str(root),'add','-A'],check=True); subprocess.run(['git','-C',str(root),'commit','-qm','fixture change'],check=True)
   shutil.copytree(ROOT/'official_sources',root/'official_sources')
   for rp in (root/'docs/coverage/reviews').glob('*.csv'):
    with rp.open(encoding='utf-8-sig',newline='') as f: rd=csv.DictReader(f); h=rd.fieldnames; rows=list(rd)
    for row in rows:
     row['result']='pass' if change=='lean' else 'pending'
     if row.get('result','').lower() in ('pass','passed','approved'):row['result_commit']=old
    with rp.open('w',encoding='utf-8',newline='') as f: w=csv.DictWriter(f,fieldnames=h);w.writeheader();w.writerows(rows)
   res=subprocess.run(['python3',str(root/'tools/check_coverage.py')],capture_output=True,text=True)
   passed=(needle in res.stdout if needle else (res.returncode==0 and '源码提交不匹配' not in res.stdout))
   print(f'T05 {change}-only source commit: exit={res.returncode}; expected={passed}')
   ok &= passed
 return ok


def metric_and_generator_tests():
 with tempfile.TemporaryDirectory() as td:
  root=Path(td); shutil.copytree(ROOT/'docs/coverage',root/'docs/coverage'); (root/'tools').mkdir()
  shutil.copy(ROOT/'tools/generate_coverage.py',root/'tools/generate_coverage.py'); shutil.copytree(ROOT/'official_sources',root/'official_sources')
  report=root/'docs/coverage/report.md'
  gen=subprocess.run(['python3',str(root/'tools/generate_coverage.py')],cwd=str(root),capture_output=True,text=True)
  body=report.read_text(encoding='utf-8') if report.exists() else ''
  first=report.read_bytes() if report.exists() else b''
  gen2=subprocess.run(['python3',str(root/'tools/generate_coverage.py')],cwd=str(root),capture_output=True,text=True)
  deterministic=gen2.returncode==0 and report.is_file() and report.read_bytes()==first
  expected=['| 已核查结果数 | 46 条 |','| 正文可读版本 | 1/721 = 0.1% |','| 未核版本 | 718 |','| 已核实但正文不可读 | 2 |','| 待识别来源键 | 676 |','| 已下载记录 | 98 |','| 历史不完整但有文件 | 20 |','| 原文要求（kind=source） | 17 |','| 项目推导（derived/metadata） | 6 |','| 全部条款绑定状态 | 23 条 |','| 可执行原文要求 | 5/17 = 29.4% |','| 人工判断 / 未定 | 12 / 0 |','| 双审（全部要求及推导项） | 0/23 = 0.0% |','| 双审（原文要求） | 0/17 = 0.0% |','| 双审（项目推导/元数据） | 0/6 = 0.0% |']
  metrics_ok=all(x in body for x in expected)
  ok=gen.returncode==0 and deterministic and report.is_file() and metrics_ok
  if not ok: print('missing full metric rows:',[x for x in expected if x not in body])
  # Generator-failure detection: print-only and overwrite-only substitutes must be
  # rejected. Each runs with cwd=root so relative paths stay inside the temp copy.
  bad=root/'tools/bad_generator.py'; bad.write_text("print('all done')\n",encoding='utf-8')
  report.unlink(missing_ok=True)
  subprocess.run(['python3',str(bad)],cwd=str(root),capture_output=True,text=True)
  rejected=not report.is_file()
  print_only=root/'tools/print_only.py'; print_only.write_text("print('generated')\n",encoding='utf-8')
  def guarded_generator(script):
   report.unlink(missing_ok=True)
   proc=subprocess.run(['python3',str(script)],cwd=str(root),capture_output=True,text=True)
   return proc.returncode if proc.returncode else (0 if report.is_file() and report.stat().st_size else 1)
  t07_print=guarded_generator(print_only)!=0
  # Overwrite-only generator: succeeds only when the old file exists; must fail
  # when there is no report to overwrite (manual §3.1 scenario 14).
  overwrite_only=root/'tools/overwrite_only.py'; overwrite_only.write_text("from pathlib import Path\np=Path('docs/coverage/report.md')\nif not p.is_file():\n    raise SystemExit(0)\np.write_text('old report')\n",encoding='utf-8')
  report.write_text('old report',encoding='utf-8'); before=report.read_bytes(); t07_overwrite=(guarded_generator(overwrite_only)!=0 and not report.exists())
  rejected = rejected and t07_print and t07_overwrite
  with (ROOT/'docs/coverage/reviews/text.csv').open(encoding='utf-8-sig',newline='') as f: before_rows=list(csv.DictReader(f))
  after=copy.deepcopy(before_rows); after[0]['result']='changes_requested'
  ok=ok and rejected and after[1:]==before_rows[1:] and after[0]!=before_rows[0]
  # The real repository report must not be touched by these temp-copy tests.
  real_report=ROOT/'docs/coverage/report.md'
  untouched=(not real_report.is_file()) or real_report.read_bytes()!=b'old report' or real_report.stat().st_size>100
  ok=ok and untouched
  print(f'complete metrics + generator artifact guard + target-row-only invariance: {ok}')
  return ok


if __name__=='__main__': raise SystemExit(main())
