#!/usr/bin/env python3
"""Deterministic coverage report generation; runtime details intentionally omitted."""
import csv,glob,collections
from pathlib import Path
R=Path(__file__).resolve().parents[1]; C=R/'docs/coverage'
def read(paths):
 out=[]
 for f in paths:
  with open(f,encoding='utf-8-sig',newline='') as x: out.extend(list(csv.DictReader(x)))
 return out
def main():
 dispatch=read(sorted(glob.glob(str(C/'dispatch/*.csv')))); sources=read(sorted(glob.glob(str(C/'sources/*.csv')))); provisions=read(sorted(glob.glob(str(C/'provisions/*.csv')))); reviews=read(sorted(glob.glob(str(C/'reviews/*.csv'))))
 # A1/A2/A3 dispatch are work queues, not a full 44-item census.
 uniq={ (r.get('document_id','').strip(),r.get('version_or_period','').strip()):r for r in dispatch }
 allreq={r.get('requirement_id','').strip():r for r in provisions if r.get('requirement_id','').strip()}
 # Report precisely evidence-backed counts; unknown is not silently treated as zero.
 total=44; assessed=len(uniq); fulltext=sum(bool(r.get('local_file','').strip()) for r in uniq.values()); executable=sum(r.get('automation','').strip().lower()=='executable' for r in allreq.values()); reviewed={r.get('requirement_id','') for r in reviews if r.get('source_review','').lower() in ('pass','passed','approved') and r.get('code_review','').lower() in ('pass','passed','approved') and r.get('result_commit','').strip()}
 completed=len(reviewed & set(allreq)); pct=lambda n,d: f'{100*n/d:.1f}%' if d else '未知'
 lines=['# 覆盖率与自动验收报告','', '> 本报告由 `python3 tools/generate_coverage.py` 生成；来源下载状态如实保留。未提供的范围/字段标为“未知”，不得解释为零。','', '## 手册第 6 节：四个问题','', '| 问题 | 当前统计 | 口径 / 限制 |','|---|---:|---|',f'| 44 条查了多少？ | {assessed} 个唯一版本键；目标 44 条 | 只数 dispatch 中的唯一 `(document_id, version_or_period)`；不同分单表重复不重复计数。 |',f'| 正文可用比例？ | {fulltext}/{assessed} = {pct(fulltext,assessed)} | `local_file` 有值仅表示登记了本地文件；不代表正文质量已核验。可核验正文状态未知。 |',f'| 试点可执行比例？ | {executable}/{len(allreq)} 条需求标为 executable = {pct(executable,len(allreq))} | 只统计条款表 `automation=executable`；`human`、derived 等不计为完整执行。 |',f'| 完整复核比例？ | {completed}/{len(allreq)} = {pct(completed,len(allreq))} | 必须同时有 source_review、code_review 通过及结果 commit；当前 reviews 表缺失时为未知/0 条有证据，不等同于未复核。 |','', '## 按版本和试点','', '### 来源版本（dispatch 唯一键）','', '| 文档 ID | 版本/期间 | 状态 | 本地证据 | 备注/阻塞 |','|---|---|---|---|---|']
 for (did,v),r in sorted(uniq.items()): lines.append('| '+' | '.join((did or '未知',v or '未知',r.get('status','待补'),r.get('local_file','') or '未知',(r.get('notes','') or '').replace('|','\\|').replace('\n',' ')))+' |')
 lines+=['','### 试点条款','', '| Pilot | 来源版本 | 条款数 | 可执行 | 完整双审 | 未完成要求 / 阻塞 |','|---|---|---:|---:|---:|---|']
 groups=collections.defaultdict(list)
 for r in allreq.values(): groups[r.get('pilot_id','未知')].append(r)
 for pilot,rs in sorted(groups.items()):
  vers=sorted({r.get('document_id','')+' / '+r.get('version_or_period','') for r in rs}); exe=sum(r.get('automation','').lower()=='executable' for r in rs); rev=sum(r.get('requirement_id','') in reviewed for r in rs)
  pending=[]
  for r in sorted(rs,key=lambda z:z.get('requirement_id','')):
   if r.get('automation','').lower()!='executable' or r.get('blocker','').strip() or r.get('requirement_id','') not in reviewed:
    pending.append(f"{r.get('requirement_id','?')}: {r.get('blocker','') or r.get('requirement','') or r.get('automation','review pending')}")
  lines.append('| '+' | '.join((pilot, '<br>'.join(vers),str(len(rs)),str(exe),str(rev),'<br>'.join(pending) or '无已登记阻塞'))+' |')
 lines+=['','## 条款覆盖率与数据完整性','', '条款覆盖率：**未知**。虽然已有 inventory 来源/文档可用性记录，但它们不是完整条款清点范围，且未提供范围完整性标志；现存 provision 表只是试点要求清单，不能据此声称覆盖率。','',f'- 来源工作表记录：{len(sources)} 行；dispatch 版本：{assessed} 个唯一键。状态分布：'+('; '.join(f'{k or "未标注"} {v}' for k,v in sorted(collections.Counter(r.get('status','') for r in dispatch).items())) or '待补')+'.','- `inventory/` 和 `reviews/` 表缺失时按“待补”处理；因此完整清点、双审通过均没有可核验证据。','- 缺失不等于零：目前没有独立“未提供”的数值状态字段，不用 Nat/0 表示缺失。C6 覆盖字段若只允许 Nat，无法表达未提供；须以缺失标志/Option 化字段或显式 blocker 扩展，并保留失败样本。','- 自动验收只校验 CSV 字段、键、关联、路径/摘要、日期与状态一致性；原文语义、版本法律效力、替代关系仍需 A7/A8 独立复核。','']
 target=C/'report.md'; target.write_text('\n'.join(lines),encoding='utf-8'); print(f'Wrote {target}')
if __name__=='__main__': main()
