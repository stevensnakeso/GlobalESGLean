# A1 正文检索复核记录（2026-12-21）

范围：分单 16 项；本轮仅更新 A1 结果与本记录。`status` 保持 dispatch 原始分单状态；本轮结论写入 `finding`。本轮未下载或保存本地规范正文；两份 IFRS 正文属于仅在线候选证据，标记“待 A7 独立确认”。

| document_id | 本地正文 | 仅在线正文证据 / locator | 结论与障碍 |
|---|---|---|---|
| EU-ESRS | 无 | EUR-Lex 官方检索命中原始 OJ `CELEX:32023R2772`，显示法规及 Annex I/ESRS headings；[原始 OJ HTML](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=CELEX:32023R2772) | partial。web_fetch 返回 HTTP 202；只有官方检索正文片段/标题，未能直接取得完整规范正文。不可将 2025 consolidated text 当作目标原版。 |
| GHG-Product-Standard | 无 | [GHG Protocol 官方产品页](https://ghgprotocol.org/product-standard)及其正式 PDF `Product-Life-Cycle-Accounting-Reporting-Standard_041613.pdf` | **verified（在线正文）**。2026-12-21 HTTP 200；已读取 PDF 封面、TOC pp. i–iv、Chapter 3 p.12 与 Chapter 4 p.18；未保存本地副本。 |
| IFRS-S1-2023 | 无 | [IFRS S1 June 2023 issued HTML](https://www.ifrs.org/content/dam/ifrs/publications/html-standards-issb/english/2023/issued/issbs1.html)，访问日 2026-12-21（HTTP 200）。标题：*IFRS S1 General Requirements for Disclosure of Sustainability-related Financial Information—June 2023*。正文结构：paragraphs 1–86；Contents 分为 Objective ¶1、Scope ¶5、Conceptual Foundations ¶10、Core Content ¶25、General Requirements ¶54、Judgements/Uncertainties/Errors ¶74；Appendices A–E（Defined terms、Application guidance、Sources of guidance、Qualitative characteristics、Effective date and transition）；含 “Approval by the ISSB of IFRS S1 issued in June 2023”。可回查正文定位：¶1 Objective、¶5 Scope、¶25 Core content；¶86 为末段。 | finding=verified（仅针对本轮可读在线正文及版次身份）；status 仍按 dispatch 为 official-live-link-only。候选在线正文，待 A7 独立确认；无本地文件。 |
| IFRS-S2-2023 | 无 | [IFRS S2 June 2023 issued HTML](https://www.ifrs.org/content/dam/ifrs/publications/html-standards-issb/english/2023/issued/issbs2.html)，访问日 2026-12-21（HTTP 200）。标题：*IFRS S2 Climate-related Disclosures—June 2023*。正文结构：paragraphs 1–37；Contents 分为 Objective ¶1、Scope ¶3、Core Content ¶5（Governance ¶5、Strategy ¶8、Risk management ¶24、Metrics and targets ¶27）；Appendices A–C（Defined terms、Application guidance、Effective date and transition）；含 “Approval by the ISSB of IFRS S2 issued in June 2023”。可回查正文定位：¶1 Objective、¶3 Scope、¶5 Core content；¶37 为末段。 | finding=verified（仅针对本轮可读在线正文及版次身份）；status 仍按 dispatch 为 official-live-link-only。候选在线正文，待 A7 独立确认；无本地文件。 |
| SBTi-FLAG-Guidance | 无 | [SBTi 官方当前 PDF](https://files.sciencebasedtargets.org/production/files/SBTiFLAGGuidance.pdf)仅提供后版中的版本历史表：v0.1 于 2022-09-28 发布，有效至 2023-12-15。 | partial。只保留后版沿革证据；**awaiting 2022-edition body**。这不是 2022 版正文，也不确认新正文；找到目标版后再复审。 |

## 其余目标与障碍

其余 11 项沿用 A1.csv 的本轮 finding、blocker、next_action：EU-ESRS 仅检索片段且 EUR-Lex HTTP 202；GHG-Product-Standard 官方 PDF 已定位但未读；GHG-Value-Chain-Guidance dispatch 目标 404、替代页未证明是 2014 版；GRI Industry Series 为动态目录而非固定期间语料；ISSB adoption 2023 历史状态未定位；PCAF 历史版本集合不完整；SASB/IFRS announcement 原始 URL 404、替代公告待核；SASB 期间历史目录未建立；SBTi net-zero 更新记录不完整；SFDR 提案正文/附件仍待核；TCFD 2017 与 2020 文件名/版本冲突；FSB transfer 文章语义与原目标未充分对齐；SEC 访问受 HTTP 403 阈值阻断且诉讼/撤销状态未核。未把网页目录或检索摘要误作已读规范正文。

## 本轮新增：A7 证据摘要（2026-12-21）

### IFRS S1/S2 独立确认候选证据
- **IFRS S1（2023 issued）**：官方 HTML `https://www.ifrs.org/content/dam/ifrs/publications/html-standards-issb/english/2023/issued/issbs1.html`，HTTP 200；标题明确 *IFRS S1 General Requirements for Disclosure of Sustainability-related Financial Information—June 2023*。已核对正文 ¶1–86、Appendices A–E 及 “Approval by the ISSB ... issued in June 2023”。定位：Objective ¶1、Scope ¶5、Core content ¶25、末段 ¶86；附录分别为 Defined terms、Application guidance、Sources of guidance、Qualitative characteristics、Effective date and transition。结论：**verified（在线版次/正文可读）**，交 A7 做独立确认。
- **IFRS S2（2023 issued）**：官方 HTML `https://www.ifrs.org/content/dam/ifrs/publications/html-standards-issb/english/2023/issued/issbs2.html`，HTTP 200；标题明确 *IFRS S2 Climate-related Disclosures—June 2023*。已核对正文 ¶1–37、Appendices A–C 及批准说明。定位：Objective ¶1、Scope ¶3、Core content ¶5（Governance ¶5、Strategy ¶8、Risk management ¶24、Metrics and targets ¶27）、末段 ¶37；附录 Defined terms、Application guidance、Effective date and transition。结论：**verified（在线版次/正文可读）**，交 A7 做独立确认。

### FLAG 2022 冲突处理
A1 第 12 行（SBTi-FLAG-Guidance）不得沿用批次来源表第 2 行的旧“通过/正文已确认”判断。目标 2022 正文未取得；当前官方 PDF 仅可读后版 Version History：v0.1 发布 2022-09-28，有效 2022-09-28–2023-12-15。已撤回旧通过，保留该日期及后版沿革作为 lineage-only 证据；`finding=partial`、`content_verified=no`、`proposed_status=needs-review`，直至取得目标版正文。

### 三份优先正文候选状态
1. **GHG Protocol Product Life Cycle Accounting and Reporting Standard (2011)**：取得。官方 PDF `https://ghgprotocol.org/sites/default/files/standards/Product-Life-Cycle-Accounting-Reporting-Standard_041613.pdf` HTTP 200，3.26 MB；已读取封面及正文目录/章节，定位 TOC pp. i–iv、Chapter 3 “Summary of Steps and Requirements” p.12、Chapter 4 “Principles” p.18。机构 GHG Protocol；版次/文号 2011 standard（官方文件名 041613）；范围 product life-cycle GHG accounting/reporting。A1.csv 已改为 `finding=verified`、`content_verified=yes`，未保存本地副本（仅在线证据）。
2. **EU Delegated Regulation (EU) 2023/2772 原始 OJ（ESRS）**：受阻。官方 EUR-Lex CELEX `32023R2772` HTML/PDF 请求返回 HTTP 202，只有原始 OJ 标题、Article 1 及 Annex I/ESRS headings 检索片段，未取得完整附件正文；不可替换为 2025 consolidated text。机构 European Commission；文号 CELEX:32023R2772；访问日 2026-12-21。
3. **UK FCA PS23/16 Sustainability Disclosure Requirements and investment labels**：取得。官方页面 `https://www.fca.org.uk/publications/policy-statements/ps23-16-sustainability-disclosure-requirements-investment-labels`（页面标注 28 Nov 2023）链接原始 PDF `https://www.fca.org.uk/publication/policy/ps23-16.pdf`，HTTP 200，2.96 MB；已读封面、Contents、Foreword/Introduction 与 Appendix 1 Made rules (legal instrument) 目录。机构 FCA；文号 PS23/16；版次 November 2023；范围 SDR、投资标签、反漂绿规则及命名营销规则。由于 A1 16 键清单无 FCA 行，状态仅记录于本摘要，不新增 CSV 行。

