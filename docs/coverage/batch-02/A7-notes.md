# A7 原文复核交接（第四轮）

## 被审边界与命令
- `result_commit`: `73ceb8904aed39e71304cbd6eb6cde75f1a1b362`（当前 HEAD）。
- `material_commit`: 同上；本轮按同一源码与材料提交绑定，未改 Lean/工具。
- 原文条款：`docs/coverage/provisions/P04.csv`（P04 本轮重写），P01/P02/P03/P05/P06 条款及既有官方来源。
- 复跑：`PATH="$HOME/.elan/bin:$PATH" lake build GlobalESGLean`（退出码 0）；`lake env lean tools/reviews/Batch02Check.lean`（退出码 0）；`python3 tools/check_coverage.py` 在写入新表前发现旧批次绑定错误，更新后应再次由 A0 运行。
- 结论字段固定摘要顺序；复核结论不参与 `material_sha256`。

## 逐项结论
### 第一组：旧复核 13 ID（P01/P02/P03/P05）
以下 ID 在当前 73ceb89 上均保留 **待审**，不批量恢复通过。原因是旧证据绑定 `ff3767f…`，当前源码/条款或实现边界有变化，未取得逐条当前版本原文与实现证据：
- P01-C4-001、P01-C4-002、P01-C4-003、P01-R2-001、P01-C5-001；
- P02-C6-001、P02-C6-002；
- P03-C7-001、P03-C7-002、P03-C7-003；
- P05-SOV-001、P05-SOV-002、P05-SOV-003。

### 第二组：P04-ENERGY-001…006
- **通过（原文）**：001、002、003。SEBI BRSR 2021 PDF p.22 EI1 及 p.26–27 LI1（A/B/C、D/E/F）与当前 P04 条款一致；保留 FY 双列、单位及分类边界。
- **待审（原文）**：004（项目派生不等式，非 SEBI 原文）、005（内部身份/适用性/证据工作流，非法律要求）、006（鉴证 Y/N 与机构名条件未在实现建模）。
- **通过（代码）**：002、003。`IndiaEnergyDisclosure.fixedPartsCheck` 要求恰好 3 个组件，和为 total 才 `consistent`；两组件即使和相等也为 `missing fixed-components`。异单位为 `incomparable`，缺失值为 `missing`；`evaluatePreviousYear` 对 previousYear 重跑同一三项检查。`lake build` 退出码 0。
- **待审（代码）**：001（无完整披露字段完整性断言）、004（派生比较在 IndiaBRSRFlow，需人工确认边界）、005（内部控制不等于源条款）、006（鉴证/机构名未建模）。

### 第三组：P02-C6-003、P06-PAT-001…003
- **通过（原文）**：P02-C6-003、P06-PAT-001、P06-PAT-002、P06-PAT-003。保留 SBTi v1.1 p.50 C6 67%/Scope 3 覆盖及 BRSR 2021 PDF p.22 EI2 条件、if-any 边界。
- **通过（代码）**：同四项。`Batch02Check.lean` 退出码 0；当前 `SBTiCoverageInput.evaluateC6` 覆盖 3999/4000 触发边界、6700 通过、10001 越界，Option coverage 不把缺失当 0；PAT 三态与冲突/补救项测试通过。注意定理打印含 `[propext]`，结论仍是有界屏幕检查，非来源真实性证明。

## 关系核查（review/sources.csv）
- ESRS：`EU-ESRS-2023` original OJ → `EU-ESRS` consolidated 2025-01-01，方向 original-to-consolidated，类型 revised-by；发布日期 2023-12-22，拟生效 2024-01-01；因端点键不一致且未逐条检查修订链，保留 candidate。
- GRI 305/102：GRI-305 Emissions 2016 English → GRI-102 Climate Change 2025，old-to-new，**partial supersedes**，拟自 2027-01-01；仅 305-1…305-5 范围，生效通知未独立核实，candidate。
- GRI 305 译本：English 2016 ↔ Chinese 2016，parallel-language，translation；不视为 successor，日期为库存区间（2018-07-01 至 2026-12-31），candidate。
- SEBI：2021 BRSR format → 2023 FAQ，format-to-FAQ，related-document；FAQ 仅相关文件，不证明替代/修订，生效日期未知，candidate。
- PCAF：Part A 2nd ed. 2022 → canonical key `PCAF-Global-Standard-2022/2022`，alias-to-canonical，alias；保留规范键，不主张 successor，candidate。

## IFRS 独立在线确认
已按要求打开 ISSB IFRS S1/S2 2023 issued HTML（S1 与 S2）。标题分别为 *IFRS S1 General Requirements for Disclosure of Sustainability-related Financial Information* 与 *IFRS S2 Climate-related Disclosures*；页面标注 2023 issued 标准，正文按段落编号并含 Appendix A/B/C（S1）及 Appendix A/B/C/D（S2，含 industry-based guidance/illustrative guidance 相关附录），页面末含 ISSB/IFRS Foundation 批准与版权说明。结论：`IFRS-S1-2023/2023`、`IFRS-S2-2023/2023` **在线独立确认通过**；该确认不替代本地 PDF 哈希归档。

## 正式表变更建议（由 A0 合并）
- 恢复通过：P04-ENERGY-001/002/003（原文）；P04-ENERGY-002/003（代码）；P02-C6-003、P06-PAT-001/002/003（原文与代码双侧）。
- 待审：第一组 13 ID；P04-ENERGY-004/005/006 两侧（除上述代码通过项外）；P04-ENERGY-001 代码。
- 退回：当前无新证据足以判定退回；若后续发现来源/分类与代码冲突，再退回对应 ID。
