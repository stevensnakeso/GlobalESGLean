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
 check=subprocess.run(['python3',str(ROOT/'tools/check_coverage.py')],capture_output=True,text=True)
 print(f'working data baseline: exit={check.returncode}; findings={sum(1 for x in check.stdout.splitlines() if x.startswith("/"))}')
 # Known real table issues are reported by check_coverage and assigned to data owners; they do not mask fixture assertions.
 return 0 if ok else 1
if __name__=='__main__':raise SystemExit(main())
