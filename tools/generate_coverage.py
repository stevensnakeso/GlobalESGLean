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
 source_by_key={}
 for r in sources:
  k=(val(r,'document_id'),val(r,'version_or_period'))
  if all(k): source_by_key.setdefault(k,[]).append(r)
 checked=sum(bool(val(r,'checked_on')) for r in sources)
 verified={k for k,rs in source_by_key.items() if any(val(x,'content_verified').lower() in ('yes','true','verified') for x in rs)}
 readable={k for k,rs in source_by_key.items() if any(val(x,'content_verified').lower() in ('yes','true','verified') and val(x,'local_file') and (R/val(x,'local_file')).is_file() for x in rs)}
 known=len(keys); body=len(readable & keys); unverified=len(keys-verified); unreadable=len((verified & keys)-readable)
 req={val(r,'requirement_id'):r for r in provisions if val(r,'requirement_id')}
 source_ids={i for i,r in req.items() if val(r,'kind').lower()=='source'}
 derived_ids={i for i,r in req.items() if val(r,'kind').lower() in ('derived','metadata')}
 binding={}
 for r in read(sorted(glob.glob(str(C/'bindings/*.csv')))):
  rid=val(r,'requirement_id')
  if rid: binding[rid]=val(r,'implementation').lower()
 def counts(ids):
  return {st:sum(binding.get(i,'')==st for i in ids) for st in ('implemented','partial','none')}
 all_counts=counts(set(req)); source_counts=counts(source_ids); derived_counts=counts(derived_ids)
 executable={i for i in source_ids if val(req[i],'automation').lower()=='executable'}
 human={i for i in source_ids if val(req[i],'automation').lower()=='human'}
 undecided={i for i in source_ids if val(req[i],'automation').lower() not in ('executable','human')}
 def pct(n,d): return f'{100*n/d:.1f}%' if d else '不适用'
 reviews={}
 for category in ('text','code'):
  reviews[category]={val(r,'requirement_id') for r in read([C/f'reviews/{category}.csv']) if val(r,'requirement_id') and val(r,'result').lower() in ('pass','passed','approved')}
 double=reviews['text'] & reviews['code'] & set(req)
 double_source=double & source_ids; double_derived=double & derived_ids
 double_with_impl={i for i in double if binding.get(i) in ('implemented','partial')}
 downloaded=sum(val(r,'ledger_status').lower()=='downloaded' for r in ledger)
 hist_with_files=sum(val(r,'ledger_status').lower()!='downloaded' and val(r,'availability').lower()=='available' for r in ledger)
 lines=['# 覆盖率与自动验收报告','','> 由 `python3 tools/generate_coverage.py` 生成。所有数量按不同键或唯一 requirement_id 计。','', '## 手册第 6 节：核心统计','','| 指标 | 当前值 | 口径 |','|---|---:|---|',f'| 已核查结果数 | {checked} 条 | sources/*.csv 中具有 checked_on 的结果记录数（非分单数）。 |',f'| 正文可读版本 | {body}/{known} = {pct(body,known)} | 仅反映同时有正向 content_verified 核实标记及本地正文文件的版本键，不代表其余版本不可读。 |',f'| 全库条款转换率 | 未知 | 当前证据不足以判断全库条款的转换完成率。 |',f'| 未核版本 | {unverified} | 未有 content_verified 正向确认；不表示已确认缺失。 |',f'| 已核实但正文不可读 | {unreadable} | 主台账键中已核实但没有本地正文路径。 |',f'| 待识别来源键 | {len(keys-set(source_by_key))} | 主台账版本键在 sources 结果表中无匹配。 |',f'| 已下载记录 | {downloaded} | 主台账 ledger_status=downloaded 的行数。 |',
f'| 历史不完整但有文件 | {hist_with_files} | ledger_status 非 downloaded 但 availability=available 的行数；与已下载分开统计。 |',
f'| 在线正文（无本地副本） | 待识别 | 仅有链接、无本地副本的记录单列；不能仅凭缺少路径判定不可读。 |',f'| 原文要求（kind=source） | {len(source_ids)} | provisions 中唯一 ID。绑定实现：{source_counts["implemented"]} 已实现 / {source_counts["partial"]} 部分 / {source_counts["none"]} 未实现。 |',f'| 项目推导（derived/metadata） | {len(derived_ids)} | 不计入原文要求；绑定实现：{derived_counts["implemented"]} 已实现 / {derived_counts["partial"]} 部分 / {derived_counts["none"]} 未实现。 |',f'| 全部条款绑定状态 | {len(req)} 条 | {all_counts["implemented"]} 已实现 / {all_counts["partial"]} 部分 / {all_counts["none"]} 未实现；状态读取 bindings/*.csv 的 implementation 列。 |',f'| 可执行原文要求 | {len(executable)}/{len(source_ids)} = {pct(len(executable),len(source_ids))} | 仅 kind=source 且 automation=executable。 |',f'| 人工判断 / 未定 | {len(human)} / {len(undecided)} | 仅统计 kind=source 的唯一 ID。 |',f'| 双审（全部要求及推导项） | {len(double)}/{len(req)} = {pct(len(double),len(req))} | text.csv 与 code.csv 均通过的唯一 ID；含未实现项及 derived/metadata。 |',f'| 双审（原文要求） | {len(double_source)}/{len(source_ids)} = {pct(len(double_source),len(source_ids))} | 限 kind=source，包含其中未实现项。 |',f'| 双审（项目推导/元数据） | {len(double_derived)}/{len(derived_ids)} = {pct(len(double_derived),len(derived_ids))} | derived/metadata 单列。 |',f'| 双审且已有实现 | {len(double_with_impl)}/{len(double)} | 双审要求中排除 implementation=none 的口径；不将推导项自动等同原文要求。 |','',f'- 实现模块记录：{len({val(x,"module_path") for x in mods if val(x,"module_path")})} 个不同路径。','', '## 版本结果','','| 文档 ID | 版本/期间 | 已核查 | 正文可读 |','|---|---|---:|---:|']
 for did,v in sorted(keys):
  rs=source_by_key.get((did,v),[]); lines.append(f"| {did} | {v} | {'是' if any(val(x,'checked_on') for x in rs) else '否'} | {'是' if (did,v) in readable else '否'} |")
 # Batch-02 remains raw delivery until A7/A8 sign-off; never merge it into formal totals.
 batch_rows={}
 for category in ('text','code'):
  batch_rows[category]=read([C/f'batch-02/review/{category}.csv'])
 def state_counts(rows):
  return {state:sum(val(r,'result').lower() in aliases for r in rows) for state,aliases in {'pass':('pass','passed','approved'),'pending':('pending',),'other':('changes_requested','rejected')}.items()}
 bcode=state_counts(batch_rows['code']); fcode=state_counts(read([C/'reviews/code.csv']))
 pending_ids=sorted({val(r,'requirement_id') for r in read([C/'reviews/code.csv']) if val(r,'result').lower()=='pending' and val(r,'requirement_id')})
 lines += ['', '## 本批原始交付（不并入正式表）', '', f'- 批次代码复核：通过 {bcode["pass"]}，待审 {bcode["pending"]}，其他 {bcode["other"]}。', f'- 批次文本复核：{len(batch_rows["text"])} 条原始记录。', '', '## 全库现状（正式表）', '', f'- 正式代码复核：通过 {fcode["pass"]}，待审 {fcode["pending"]}，其他 {fcode["other"]}。', f'- 净增量：本批原始通过记录 {bcode["pass"]} 条；在 A7/A8 签署并合并前，正式全库通过净增量记为 0。', '- 待审 ID：' + (', '.join(pending_ids) if pending_ids else '无') + '。']
 (C/'report.md').write_text('\n'.join(lines)+'\n',encoding='utf-8'); print(f'Wrote {C}/report.md')
if __name__=='__main__': main()
