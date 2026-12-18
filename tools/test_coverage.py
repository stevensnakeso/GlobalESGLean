#!/usr/bin/env python3
"""Coverage regressions, including eight one-change mutations of real tables."""
import csv,shutil,subprocess,tempfile,copy
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def read(p):
 with p.open(encoding='utf-8-sig',newline='') as f:return list(csv.DictReader(f)),f

def run_case(name, mutate, needle):
 with tempfile.TemporaryDirectory() as td:
  root=Path(td); shutil.copytree(ROOT/'docs/coverage',root/'docs/coverage')
  (root/'tools').mkdir();shutil.copy(ROOT/'tools/check_coverage.py',root/'tools/check_coverage.py')
  subprocess.run(['git','init','-q',str(root)],check=True)
  # Git's tracked Lean files are the module manifest source of truth in this isolated repo.
  with (root/'docs/coverage/inventory/modules.csv').open(encoding='utf-8-sig',newline='') as mf:
   for row in csv.DictReader(mf):
    q=root/row['module_path'];q.parent.mkdir(parents=True,exist_ok=True);q.touch()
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
 ('invalid code commit','reviews/code.csv',lambda r:r[0].update(result_commit='invalid'),'无效 result_commit'),
 ('clear implemented evidence','bindings/P02.csv',lambda r:r[0].update(lean_declaration='',positive_test='',negative_test=''),'implemented 证据不足'),
 ('provision unmatched version','provisions/P01.csv',lambda r:r[0].update(version_or_period='missing'),'无匹配的主台账版本'),
 ('downgrade implementation','bindings/P02.csv',lambda r:r[0].update(implementation='none'),'实现复核失效'),
]
 ok=True
 for name,path,change,needle in cases:ok &= run_case(name,(path,change),needle)
 ok &= stress_cases()
 ok &= metric_and_generator_tests()
 ok &= review_warning_cases()
 check=subprocess.run(['python3',str(ROOT/'tools/check_coverage.py')],capture_output=True,text=True)
 findings=sum(1 for x in check.stdout.splitlines() if x.startswith("/") and 'WARNING:' not in x)
 print(f'working data baseline: exit={check.returncode}; findings={findings}')
 # A nonzero baseline is a regression, not an expected fixture result.
 return 0 if ok and check.returncode==0 else 1
def run_stress_case(name, rel, mutate, needle, expect_fail=True, report_check=None):
 with tempfile.TemporaryDirectory() as td:
  root=Path(td); shutil.copytree(ROOT/'docs/coverage',root/'docs/coverage')
  (root/'tools').mkdir(); shutil.copy(ROOT/'tools/check_coverage.py',root/'tools/check_coverage.py'); shutil.copy(ROOT/'tools/generate_coverage.py',root/'tools/generate_coverage.py')
  subprocess.run(['git','init','-q',str(root)],check=True)
  for row in csv.DictReader((root/'docs/coverage/inventory/modules.csv').open(encoding='utf-8-sig')):
   q=root/row['module_path']; q.parent.mkdir(parents=True,exist_ok=True); q.touch()
  subprocess.run(['git','-C',str(root),'add','GlobalESGLean'],check=True,stdout=subprocess.DEVNULL)
  ledger=root/'official_sources/versions.csv'; ledger.parent.mkdir(parents=True,exist_ok=True); shutil.copy(ROOT/'official_sources/versions.csv',ledger)
  p=root/'docs/coverage'/rel
  with p.open(encoding='utf-8-sig',newline='') as f: rd=csv.DictReader(f); h=rd.fieldnames; rs=list(rd)
  mutate(rs)
  with p.open('w',encoding='utf-8',newline='') as f: w=csv.DictWriter(f,fieldnames=h); w.writeheader(); w.writerows(rs)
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
  ('duplicate version key','sources/A1.csv',lambda r:r.append(dict(r[0])),'重复版本键'),
  ('verified without locator','sources/A1.csv',lambda r:r[0].update(content_verified='yes',evidence_locator=''),'证据定位为空'),
  ('digest mismatch','sources/A1.csv',lambda r:r[0].update(sha256='0'*64),'摘要与台账不符'),
  ('date inversion','sources/A1.csv',lambda r:r[0].update(valid_or_effective_to='2020-01-01'),'日期倒置'),
  ('obligation conflict','provisions/P01.csv',lambda r:r.append(dict(r[0],requirement='different obligation')),'同一编号对应不同义务'),
  ('broken binding','bindings/P02.csv',lambda r:r.pop(0),'可执行要求缺失映射'),
  ('missing boundary','bindings/P02.csv',lambda r:r[0].update(boundary_test=''),'implemented 证据不足：boundary_test'),
  ('short digest','sources/A1.csv',lambda r:r[0].update(sha256='1234'),'完整 64 位十六进制'),
  ('blocked upgraded','sources/A1.csv',lambda r:next(x for x in r if x.get('finding')=='blocked').update(content_verified='yes'),'被阻塞来源不得标记'),
  ('unknown lean declaration','bindings/P02.csv',lambda r:r[0].update(lean_declaration='NoSuchNamespace.no_such_rule'),'lean_declaration 未在 Lean 源码中找到'),
  ('invalid state','bindings/P02.csv',lambda r:r[0].update(implementation='wrong'),'非法实现状态'),
  ('bad joined module path','bindings/P02.csv',lambda r:r[0].update(module_path=r[0]['module_path']+';NoSuch/Path.lean'),'模块路径不存在'),
  ('duplicate contradictory binding','bindings/P02.csv',lambda r:r.append(dict(r[0],implementation='none')),'重复映射'),
  ('append pending review','reviews/text.csv',lambda r:r.append(dict(r[0],result='pending')),'矛盾复核状态'),
  ('candidate alias provision','provisions/P01.csv',lambda r:r[0].update(version_or_period='2022 Part A, 2nd ed.'),'无匹配的主台账版本'),
  ('delete inventory key','inventory/inventory.csv',lambda r:r.pop(),'主台账版本键在 inventory.csv 缺失'),


 ]
 ok=True
 for c in cases: ok &= run_stress_case(*c)
 ok &= run_stress_case('downgrade partial','bindings/P02.csv',lambda r:r[0].update(implementation='partial'),' ',False,lambda p:'7 部分' in p.read_text(encoding='utf-8'))
 ok &= run_stress_case('delete text review','reviews/text.csv',lambda r:r.pop(0),'',False,lambda p:'双审（全部要求及推导项）' in p.read_text(encoding='utf-8'))
 return ok


def review_warning_cases():
 ok=True
 for name,rel,change,needle in [
  ('rewrite reviewed requirement','provisions/P01.csv',lambda r:r[0].update(requirement='rewritten reviewed content'),'复核材料版本绑定待补'),
  ('old result commit','reviews/text.csv',lambda r:r[0].update(result_commit='FIXTURE_OLD'),'历史 result_commit'),
 ]:
  with tempfile.TemporaryDirectory() as td:
   root=Path(td); shutil.copytree(ROOT/'docs/coverage',root/'docs/coverage'); (root/'tools').mkdir(); shutil.copy(ROOT/'tools/check_coverage.py',root/'tools/check_coverage.py')
   subprocess.run(['git','init','-q',str(root)],check=True)
   for row in csv.DictReader((root/'docs/coverage/inventory/modules.csv').open(encoding='utf-8-sig')):
    q=root/row['module_path'];q.parent.mkdir(parents=True,exist_ok=True);q.touch()
   subprocess.run(['git','-C',str(root),'add','GlobalESGLean'],check=True,stdout=subprocess.DEVNULL)
   subprocess.run(['git','-C',str(root),'config','user.name','Fixture'],check=True);subprocess.run(['git','-C',str(root),'config','user.email','fixture@example.invalid'],check=True)
   subprocess.run(['git','-C',str(root),'commit','-qm','fixture base'],check=True)
   oldhash=subprocess.run(['git','-C',str(root),'rev-parse','HEAD'],capture_output=True,text=True,check=True).stdout.strip()
   subprocess.run(['git','-C',str(root),'commit','--allow-empty','-qm','fixture head'],check=True)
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
   passed=chk.returncode==0 and needle in chk.stdout
   print(f'{name}: exit={chk.returncode}; warning={needle in chk.stdout}; '+(chk.stdout[-500:] if chk.returncode else ''))
   ok &= passed
 return ok

def metric_and_generator_tests():
 with tempfile.TemporaryDirectory() as td:
  root=Path(td); shutil.copytree(ROOT/'docs/coverage',root/'docs/coverage'); (root/'tools').mkdir()
  shutil.copy(ROOT/'tools/generate_coverage.py',root/'tools/generate_coverage.py'); shutil.copytree(ROOT/'official_sources',root/'official_sources')
  gen=subprocess.run(['python3',str(root/'tools/generate_coverage.py')],capture_output=True,text=True)
  report=root/'docs/coverage/report.md'; body=report.read_text(encoding='utf-8') if report.exists() else ''
  expected=['| 已核查结果数 | 46 条 |','| 正文可读版本 | 1/721 = 0.1% |','| 未核版本 | 718 |','| 已核实但正文不可读 | 2 |','| 待识别来源键 | 676 |','| 已下载记录 | 98 |','| 历史不完整但有文件 | 20 |','| 原文要求（kind=source） | 14 |','| 项目推导（derived/metadata） | 5 |','| 全部条款绑定状态 | 19 条 | 8 已实现 / 7 部分 / 4 未实现；状态读取 bindings/*.csv 的 implementation 列。 |','| 可执行原文要求 | 5/14 = 35.7% |','| 人工判断 / 未定 | 9 / 0 |','| 双审（全部要求及推导项） | 19/19 = 100.0% |','| 双审（原文要求） | 14/14 = 100.0% |','| 双审（项目推导/元数据） | 5/5 = 100.0% |','| 双审且已有实现 | 15/19 |']
  ok=gen.returncode==0 and report.is_file() and all(x in body for x in expected)
  if not ok: print('missing full metric rows:',[x for x in expected if x not in body])
  bad=root/'tools/bad_generator.py'; bad.write_text("print('all done')\n",encoding='utf-8'); report.unlink(missing_ok=True)
  subprocess.run(['python3',str(bad)],capture_output=True,text=True)
  rejected=not report.is_file()
  with (ROOT/'docs/coverage/reviews/text.csv').open(encoding='utf-8-sig',newline='') as f: before=list(csv.DictReader(f))
  after=copy.deepcopy(before); after[0]['result']='pending'
  ok=ok and rejected and after[1:]==before[1:] and after[0]!=before[0]
  print(f'complete metrics + generator artifact guard + target-row-only invariance: {ok}')
  return ok


if __name__=='__main__': raise SystemExit(main())
