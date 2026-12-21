# A8 独立复核回归记录

- 基线：`ff3767fa61124b97783984365d4f3c8bb6ddca9d`（`git rev-parse HEAD` 核对一致）。
- 项目构建：`PATH="$HOME/.elan/bin:$PATH" lake build GlobalESGLean`，成功（Build completed successfully）。
- 独立断言：在项目根目录执行 `PATH="$HOME/.elan/bin:$PATH" lake env lean tools/reviews/A8Check.lean`，退出码 0。该临时 Lean 文件位于 reviews 目录，已由该命令实跑；文件中的 `example ... := by decide` 每条都是可编译断言，不仅是对已有结果的文字复述。它 import `GlobalESGLean.Business.Regression`，故同时检查实际公开组合入口。

## 各试点区分案例

1. **P01 / SBTi C4：**边界输入 share=4000bp、coverage=6700bp、exception=false 时 C6 检查为 pass；share=3999bp、coverage=6699bp、exception=false 时为 notApplicable。4000 与 3999 结果区分了触发边界。`validatePair` C4 分支另检查：fossilFuelSales=true 时不依赖 share，C4 报 pass；none 为 unresolved。构建及独立断言成功。
2. **P02 / SBTi C6（指定失败样本）：**精确复跑 `pairInputAtCoverages 4000 0 9000`，检查 `orderedChecks[9]` 的 C6Coverage 为 fail；同输入仅把 nearCoverage 改为 6700 后为 pass。`Nat` coverage 没有缺失值分支，因此实现无法辨认 missing 和显式 0；A6 对限制与失败样本的标注真实且没有过度声称。独立 Lean 断言成功。
3. **P03 / SBTi C7：**long-term coverage 8999=false、9000=true；C7 exclusions 1000bp pass、1001bp fail（`validatePair` 的第 13 项）。这些边界区分阈值及等值处理。独立 Lean 断言成功。
4. **P04 / India BRSR energy：**renewable=100,total=100 得 passed；101/100 精确得到 `.renewableExceedsTotal`，且 failed。相等与超额区分不等式和错误码；模块已有的断言另验证 incompatible unit 阻止算术并给 insufficientEvidence。独立 Lean 断言成功。
5. **P05 / PCAF sovereign：**`denominatorKind .sovereignDebt = .pppAdjustedGDP`；有效 denominator evidence 的无效日期 `2026-02-30` 被拒。已有断言覆盖 denominator 缺失/零/错误家族、单位/日期/来源及正确值。本次独立 Lean 断言及构建成功。

## 公理审计

独立运行文件输出：

- `checkedWeightedScore_numerator_bounds` 依赖 `[propext, Quot.sound]`；
- `reportingTotal_le_inventoryGross` 依赖 `[propext]`。

两者均在允许范围内，没有发现额外公理。项目 `AxiomAudit` 构建输出对 SBTi `qualified_c6_lower` 为 `[propext, Quot.sound]`，允许；样例判定断言无额外公理。

## 入口与缺陷总结

- 核验入口包含 `validatePair` → `orderedChecks`/`pairQualified`、India `evaluate`、PCAF `verifiedDenominatorBool`，并经 `lake env lean` 对输入断言实跑。
- 18 条均能按 A6 状态如实确认：implemented 8、partial 6、none 4；partial/none 是已确认的覆盖状态，不当作代码失败。
- 发现需退回 A6 的代码映射问题：**无**。P02-C6-002 的 missing-vs-zero 仍是已披露、未覆盖限制，不能作为已实现要求；P05-SOV-003 的 evidence contract 正确是内部控制/derived，并非 PCAF 原文要求。


## 第二轮复核（2026-12-18；基线 8362c47）

- 本轮保留既有 CI #12 的实际运行证据及其原有基线记录，不将其表述为本轮运行。
- 本轮复核按当前拆分的 P04-ENERGY-001…006 与绑定表逐条校正：001/002/003、006 为 none（披露义务需人工核对）；004 为 derived renewable≤total（100/100 通过、101/100 失败）；005 为 implemented 的身份/单位/证据控制。代码复核记录为 pass，含 004 的既有 Lean 断言证据（`tools/reviews/A8Check.lean`）；本轮并未重新运行构建。
- 同步 P01 当前绑定：C5、R2 均为 partial；C5 的独立 500/501 边界测试，以及 R2 optional-emissions exclusion gate 已实现，其余会计/显著性/分类证据仍需人工确认。
- 补录 PCAF 正式源键 `PCAF-Global-Standard-2022` / `2022`；A3 `content_verified` 规范为 yes/no/unknown，叙述性材料移至 `evidence_locator`。
- 新运行时结果待推送后填写：运行 SHA `<待填：推送后的 commit SHA>`；CI/运行链接 `<待填：推送后链接>`。不得用占位符替代 CI #12 的既有实际证据。

## 源码与复核材料版本锚定

- 38 行复核记录的 `revision` 列值是对应的 `requirement_id`（行级记录键），不是源码版本或材料版本；`result_commit` 列现有的 `ff3767f...` 是源码/代码复核锚定（源码版本 `ff3767f`）。
- 源码版本与材料版本分离：源码锚定 = `ff3767f`；材料锚定 = 待推送提交（占位），不得把尚未推送的版本虚填为提交哈希。待材料推送后，再将确切材料提交锚点补入记录。
- 因此保留两份 CSV 的 38 行 `revision` 与 `result_commit` 现值，不将材料修订伪装成源码版本；本次仅修正 P04-ENERGY-005 的声明名/证据描述。


## 第二批复核材料绑定（2026-12-19；当前 HEAD 8a1c84c）

- 两份正式表的 38 行及 batch-02 code 表的 10 行均新增 `material_commit` 与 `material_sha256`；材料暂指 `8a1c84c`，待推送后以实际远端提交更新。原 `result_commit` 保留为被审源码锚点。
- `material_sha256` 已按摘要函数固定字段顺序计算并写入；复核结论未参与摘要。工具校验通过。
- 本轮仅将条款文字/绑定已变化的 P04-ENERGY-001…006 结论转为 pending，包含披露义务、派生一致性、身份控制及鉴证项目；其他条款结论不因报告材料提交而失效。005 是内部身份/单位/证据控制，006 是未建模鉴证声明/机构名，均留待重新独立复核。
