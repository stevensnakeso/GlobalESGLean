# A1 正文检索复核记录（2026-12-21）

范围：分单 16 项；本轮仅更新 A1 结果与本记录。`status` 保持 dispatch 原始分单状态；本轮结论写入 `finding`。本轮未下载或保存本地规范正文；两份 IFRS 正文属于仅在线候选证据，标记“待 A7 独立确认”。

| document_id | 本地正文 | 仅在线正文证据 / locator | 结论与障碍 |
|---|---|---|---|
| EU-ESRS | 无 | EUR-Lex 官方检索命中原始 OJ `CELEX:32023R2772`，显示法规及 Annex I/ESRS headings；[原始 OJ HTML](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=CELEX:32023R2772) | partial。web_fetch 返回 HTTP 202；只有官方检索正文片段/标题，未能直接取得完整规范正文。不可将 2025 consolidated text 当作目标原版。 |
| GHG-Product-Standard | 无 | [GHG Protocol 官方产品页](https://ghgprotocol.org/product-standard)确认标准名称及正式下载链接 `Product-Life-Cycle-Accounting-Reporting-Standard_041613.pdf`、E-Reader | partial。附件由官方页链接，但本轮未打开附件正文/封面，故无条款级 locator，不能宣称已核验正文。 |
| IFRS-S1-2023 | 无 | [IFRS S1 June 2023 issued HTML](https://www.ifrs.org/content/dam/ifrs/publications/html-standards-issb/english/2023/issued/issbs1.html)，访问日 2026-12-21（HTTP 200）。标题：*IFRS S1 General Requirements for Disclosure of Sustainability-related Financial Information—June 2023*。正文结构：paragraphs 1–86；Contents 分为 Objective ¶1、Scope ¶5、Conceptual Foundations ¶10、Core Content ¶25、General Requirements ¶54、Judgements/Uncertainties/Errors ¶74；Appendices A–E（Defined terms、Application guidance、Sources of guidance、Qualitative characteristics、Effective date and transition）；含 “Approval by the ISSB of IFRS S1 issued in June 2023”。可回查正文定位：¶1 Objective、¶5 Scope、¶25 Core content；¶86 为末段。 | finding=verified（仅针对本轮可读在线正文及版次身份）；status 仍按 dispatch 为 official-live-link-only。候选在线正文，待 A7 独立确认；无本地文件。 |
| IFRS-S2-2023 | 无 | [IFRS S2 June 2023 issued HTML](https://www.ifrs.org/content/dam/ifrs/publications/html-standards-issb/english/2023/issued/issbs2.html)，访问日 2026-12-21（HTTP 200）。标题：*IFRS S2 Climate-related Disclosures—June 2023*。正文结构：paragraphs 1–37；Contents 分为 Objective ¶1、Scope ¶3、Core Content ¶5（Governance ¶5、Strategy ¶8、Risk management ¶24、Metrics and targets ¶27）；Appendices A–C（Defined terms、Application guidance、Effective date and transition）；含 “Approval by the ISSB of IFRS S2 issued in June 2023”。可回查正文定位：¶1 Objective、¶3 Scope、¶5 Core content；¶37 为末段。 | finding=verified（仅针对本轮可读在线正文及版次身份）；status 仍按 dispatch 为 official-live-link-only。候选在线正文，待 A7 独立确认；无本地文件。 |
| SBTi-FLAG-Guidance | 无 | [SBTi 官方当前 PDF](https://files.sciencebasedtargets.org/production/files/SBTiFLAGGuidance.pdf)仅提供后版中的版本历史表：v0.1 于 2022-09-28 发布，有效至 2023-12-15。 | partial。只保留后版沿革证据；**awaiting 2022-edition body**。这不是 2022 版正文，也不确认新正文；找到目标版后再复审。 |

## 其余目标与障碍

其余 11 项沿用 A1.csv 的本轮 finding、blocker、next_action：EU-ESRS 仅检索片段且 EUR-Lex HTTP 202；GHG-Product-Standard 官方 PDF 已定位但未读；GHG-Value-Chain-Guidance dispatch 目标 404、替代页未证明是 2014 版；GRI Industry Series 为动态目录而非固定期间语料；ISSB adoption 2023 历史状态未定位；PCAF 历史版本集合不完整；SASB/IFRS announcement 原始 URL 404、替代公告待核；SASB 期间历史目录未建立；SBTi net-zero 更新记录不完整；SFDR 提案正文/附件仍待核；TCFD 2017 与 2020 文件名/版本冲突；FSB transfer 文章语义与原目标未充分对齐；SEC 访问受 HTTP 403 阈值阻断且诉讼/撤销状态未核。未把网页目录或检索摘要误作已读规范正文。

## 完成统计与审计
- 分单 16 项；原始 `status` 以 dispatch 为准，本轮结论落在 `finding`。
- IFRS S1、S2：2 条在线正文候选，HTTP 200，定位及版次信息已记录，待 A7 独立确认；未保存本地副本。
- SBTi FLAG 2022：仅有后版沿革，不是目标版正文。
- Appendix A / dispatch-status parity check: PASS; `A1 bad-rows: []` (16 records). `tools/check_coverage.py`: PASS, coverage tables structurally consistent.
