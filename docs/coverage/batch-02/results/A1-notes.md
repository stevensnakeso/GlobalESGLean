# A1 正文检索复核记录（2026-12-21）

范围：分单 16 项；只更新本批 A1 结果文件。finding 使用合法值 `verified` / `partial` / `blocked`，owner 均保持 A1。在线正文和本地文件分别记录：本轮没有下载/保存任何本地规范正文；可检索正文均为仅在线证据。

| document_id | 本地正文 | 仅在线正文证据 / locator | 结论与障碍 |
|---|---|---|---|
| EU-ESRS | 无 | EUR-Lex 官方检索命中原始 OJ `CELEX:32023R2772`，显示 2023-07-31 法规、Article 1、Annex I 与 ESRS 1 标题；[原始 OJ HTML](https://eur-lex.europa.eu/legal-content/EN/TXT/HTML/?uri=CELEX:32023R2772) | partial。web_fetch 对 EUR-Lex 返回 HTTP 202；只有官方检索正文片段/标题，未能直接取得完整规范正文。不可将 2025 consolidated text 当作目标原版。 |
| GHG-Product-Standard | 无 | [GHG Protocol 官方产品页](https://ghgprotocol.org/product-standard)确认标准名称及正式下载链接 `Product-Life-Cycle-Accounting-Reporting-Standard_041613.pdf`、E-Reader，并说明全生命周期范围 | partial。附件虽由官方页链接，本轮未打开附件正文/封面，故无条款级 locator；尚不能宣称已核验正文。 |
| IFRS-S1-2023 | 无 | [IFRS S1 June 2023 issued HTML](https://www.ifrs.org/content/dam/ifrs/publications/html-standards-issb/english/2023/issued/issbs1.html)：标准标题/June 2023、批准说明，¶¶1–86、Appendices A–E；Objective ¶1、Scope ¶5、Core content ¶25 | verified；官方 2023 指定版正文在线可读，无本地副本。 |
| IFRS-S2-2023 | 无 | [IFRS S2 June 2023 issued HTML](https://www.ifrs.org/content/dam/ifrs/publications/html-standards-issb/english/2023/issued/issbs2.html)：标题/June 2023、批准说明，¶¶1–37、Appendices A–C；Objective ¶1、Scope ¶3、Core content ¶5 | verified；官方 2023 指定版正文在线可定位，无本地副本。 |
| SBTi-FLAG-Guidance | 无 | [SBTi 官方当前 PDF](https://files.sciencebasedtargets.org/production/files/SBTiFLAGGuidance.pdf)索引文本仅见版本历史表 v0.1：2022-09-28 发布、有效期至 2023-12-15 | partial；这是后版中的版本历史证据，不是 2022 版正文。delta 已更正为“沿革证据”，不得计作新增正文；找到 2022 版正文后再复审。 |

其余 11 项保持上轮结论与障碍，未宣称新增规范正文。GHG 标准页面能定位附件但未读附件；不能把 landing page 当作附件正文。EU 也仅有检索片段，finding 保持 partial。

## 完成统计
- 领取：16 项。
- 完成/核实：2 项（IFRS-S1-2023、IFRS-S2-2023）。
- 部分：12 项（包括 EU-ESRS、GHG-Product-Standard、SBTi-FLAG-Guidance）。
- 受阻：2 项（沿用表中 blocked）。
- 新增正文：2 项，均仅在线、无本地文件（IFRS S1/S2 June 2023）。
- 待审 ID：EU-ESRS（HTTP 202，全文待取）；GHG-Product-Standard（附件正文待取）；SBTi-FLAG-Guidance（2022 版正文待找）；其他 partial/blocked 项依 A1.csv `next_action` 处理。

CC Safety Net：`rw_exec` 工具说明明确表示命令在远端主机执行；不在本机运行，因此不声明本地 shell tool。未运行 `cc-safety-net rule tool add`。
