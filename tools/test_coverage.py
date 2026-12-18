#!/usr/bin/env python3
"""Coverage regressions, including eight one-change mutations of real tables."""
import csv,shutil,subprocess,tempfile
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
 ('provision unmatched version','provisions/P01.csv',lambda r:r[0].update(version_or_period='missing'),'无匹配的来源版本'),
 ('downgrade implementation','bindings/P02.csv',lambda r:r[0].update(implementation='none'),'实现复核失效'),
]
 ok=True
 for name,path,change,needle in cases:ok &= run_case(name,(path,change),needle)
 ok &= stress_cases()
 check=subprocess.run(['python3',str(ROOT/'tools/check_coverage.py')],capture_output=True,text=True)
 findings=sum(1 for x in check.stdout.splitlines() if x.startswith("/"))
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
   ok=ok and gen.returncode==0 and (report_check(root/'docs/coverage/report.md') if report_check else True)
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
 ]
 ok=True
 for c in cases: ok &= run_stress_case(*c)
 ok &= run_stress_case('downgrade partial','bindings/P02.csv',lambda r:r[0].update(implementation='partial'),' ',False,lambda p:'7 部分' in p.read_text(encoding='utf-8'))
 ok &= run_stress_case('delete text review','reviews/text.csv',lambda r:r.pop(0),'',False,lambda p:'双审（全部要求及推导项）' in p.read_text(encoding='utf-8'))
 return ok


if __name__=='__main__': raise SystemExit(main())
