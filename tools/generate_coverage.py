#!/usr/bin/env python3
"""Generate deterministic, evidence-backed coverage statistics."""
import csv, glob, collections
from pathlib import Path
R=Path(__file__).resolve().parents[1]; C=R/'docs/coverage'
def read(paths):
 out=[]
 for f in paths:
  with open(f,encoding='utf-8-sig',newline='') as x: out.extend(csv.DictReader(x))
 return out
def val(r,k): return (r.get(k,'') or '').strip()
def main():
 sources=read(sorted(glob.glob(str(C/'sources/*.csv')))); ledger=read(sorted(glob.glob(str(C/'inventory/inventory.csv')))); provisions=read(sorted(glob.glob(str(C/'provisions/*.csv')))); mods=read(sorted(glob.glob(str(C/'inventory/modules.csv'))))
 keys={(val(r,'document_id'),val(r,'version_or_period')) for r in ledger if val(r,'document_id') and val(r,'version_or_period')}
 # Main ledger keys are the inventory census; source result rows are independent evidence.
 source_by_key={}
 for r in sources:
  k=(val(r,'document_id'),val(r,'version_or_period'))
  if all(k): source_by_key.setdefault(k,[]).append(r)
 checked=sum(bool(val(r,'checked_on')) for r in sources)
 verified={k for k,rs in source_by_key.items() if any(val(x,'content_verified').lower() in ('yes','true','verified') for x in rs)}
 readable={k for k,rs in source_by_key.items() if any(val(x,'content_verified').lower() in ('yes','true','verified') and val(x,'local_file') and (R/val(x,'local_file')).is_file() for x in rs)}
 known=len(keys); body=len(readable & keys); unverified=len(keys-verified); unreadable=len((verified & keys)-readable)
 req={val(r,'requirement_id'):r for r in provisions if val(r,'requirement_id')}
 executable={i for i,r in req.items() if val(r,'kind').lower()=='source' and val(r,'automation').lower()=='executable'}
 human={i for i,r in req.items() if val(r,'kind').lower()=='source' and val(r,'automation').lower()=='human'}
 undecided={i for i,r in req.items() if val(r,'kind').lower()=='source' and val(r,'automation').lower() not in ('executable','human')}
 partial={i for i,r in req.items() if val(r,'status').lower() in ('partial','partially implemented')}
 def pct(n,d): return f'{100*n/d:.1f}%' if d else '不适用'
 reviews={}
 for category in ('text','code'):
  reviews[category]={val(r,'requirement_id') for r in read([C/f'reviews/{category}.csv']) if val(r,'requirement_id') and val(r,'result').lower() in ('pass','passed','approved')}
 double=reviews['text'] & reviews['code'] & set(req)
 downloaded=sum(val(r,'availability').lower()=='available' or val(r,'ledger_status').lower()=='downloaded' for r in ledger)
 lines=['# 覆盖率与自动验收报告','','> 由 `python3 tools/generate_coverage.py` 生成。所有数量按不同键或唯一 requirement_id 计。','', '## 手册第 6 节：核心统计','','| 指标 | 当前值 | 口径 |','|---|---:|---|',f'| 已核查结果数 | {checked} 条 | sources/*.csv 中具有 checked_on 的结果记录数（非分单数）。 |',f'| 正文可读版本 | {body}/{known} = {pct(body,known)} | 已核实且有本地正文文件的不同版本键 / inventory 主台账版本键。 |',f'| 未核版本 | {unverified} | 未有 content_verified 正向确认；不表示已确认缺失。 |',f'| 已核实但正文不可读 | {unreadable} | 主台账键中已核实但没有本地正文路径。 |',f'| 待识别来源键 | {len(keys-set(source_by_key))} | 主台账版本键在 sources 结果表中无匹配。 |',f'| 下载记录 | {downloaded} | availability=available 或 ledger_status=downloaded 的主台账行数，独立列示。 |',f'| 原文要求 | {len({i for i,r in req.items() if val(r,"kind").lower()=="source"})} | provisions 中 kind=source 的唯一 ID。 |',f'| 可执行 | {len(executable)}/{len({i for i,r in req.items() if val(r,"kind").lower()=="source"})} = {pct(len(executable),len({i for i,r in req.items() if val(r,"kind").lower()=="source"}))} | 仅 kind=source 且 automation=executable；排除 derived/metadata。 |',f'| 人工判断 / 未定 / 部分实现 | {len(human)} / {len(undecided)} / {len(partial)} | 唯一 ID；部分实现由状态字段识别。 |',f'| 完整双审 | {len(double)}/{len(req)} = {pct(len(double),len(req))} | text.csv 与 code.csv 均 result=pass 的 requirement_id 交集。 |','',f'- 实现模块记录：{len({val(x,"module_path") for x in mods if val(x,"module_path")})} 个不同路径。','', '## 版本结果','','| 文档 ID | 版本/期间 | 已核查 | 正文可读 |','|---|---|---:|---:|']
 for did,v in sorted(keys):
  rs=source_by_key.get((did,v),[]); lines.append(f"| {did} | {v} | {'是' if any(val(x,'checked_on') for x in rs) else '否'} | {'是' if (did,v) in readable else '否'} |")
 (C/'report.md').write_text('\n'.join(lines)+'\n',encoding='utf-8'); print(f'Wrote {C}/report.md')
if __name__=='__main__': main()
