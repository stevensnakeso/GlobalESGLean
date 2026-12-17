# 覆盖率与自动验收报告

> 本报告由 `python3 tools/generate_coverage.py` 生成；来源下载状态如实保留。未提供的范围/字段标为“未知”，不得解释为零。

## 手册第 6 节：四个问题

| 问题 | 当前统计 | 口径 / 限制 |
|---|---:|---|
| 44 条查了多少？ | 44 个唯一版本键；目标 44 条 | 只数 dispatch 中的唯一 `(document_id, version_or_period)`；不同分单表重复不重复计数。 |
| 正文可用比例？ | 14/44 = 31.8% | `local_file` 有值仅表示登记了本地文件；不代表正文质量已核验。可核验正文状态未知。 |
| 试点可执行比例？ | 10/18 条需求标为 executable = 55.6% | 只统计条款表 `automation=executable`；`human`、derived 等不计为完整执行。 |
| 完整复核比例？ | 18/18 = 100.0% | 必须同时有 source_review、code_review 通过及结果 commit；当前 reviews 表缺失时为未知/0 条有证据，不等同于未复核。 |

## 按版本和试点

### 来源版本（dispatch 唯一键）

| 文档 ID | 版本/期间 | 状态 | 本地证据 | 备注/阻塞 |
|---|---|---|---|---|
| CA-OSFI-B303 | edition represented by seed registry entry; historical coverage not established | history-not-complete | 未知 | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| CDSB-ISSB-Merger-2022 | 2022 | official-live-link-only | 未知 | CDSB consolidation announcement page |
| EU-ESRS | Delegated Regulation 2023/2772 original OJ | official-live-link-only | 未知 | HTML page mirrored at eu/EU/ESRS-2023-2772.html (round2 browser capture); PDF endpoint blocked HTTP 202; no Wayback PDF snapshot available. |
| EU-ESRS-2023 | edition represented by seed registry entry; historical coverage not established | history-not-complete | 未知 | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| GHG-Product-Standard | 2011 | official-live-link-only | 未知 | Official product standard page |
| GHG-Value-Chain-Guidance | 2014 | official-live-link-only | 未知 | Official value chain guidance page |
| GLOBAL-GHG-CORP | edition represented by seed registry entry; historical coverage not established | history-not-complete | official_sources/global/GHG_Protocol/GHG_Protocol_Corporate_Standard.pdf | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| GLOBAL-GRI-1 | edition represented by seed registry entry; historical coverage not established | history-not-complete | official_sources/global/GRI/GRI_1_Foundation_2021.pdf | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| GLOBAL-GRI-305 | edition represented by seed registry entry; historical coverage not established | history-not-complete | official_sources/global/GRI/history/GRI_305_Emissions_2016_zh.pdf | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| GRI-Industry-Series | 2022-2025 | official-live-link-only | 未知 | Industry standards catalogue |
| HK-HKEX-CLIMATE-CONSULT-2024 | edition represented by seed registry entry; historical coverage not established | history-not-complete | official_sources/asia-pacific/HK/HKEX_Climate_Disclosure_Consultation_Conclusions_2024.pdf | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| HK-HKEX-CLIMATE-IG-2024 | edition represented by seed registry entry; historical coverage not established | history-not-complete | official_sources/asia-pacific/HK/HKEX_Climate_Disclosure_Implementation_Guidance_2024_en.pdf | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| HK-HKEX-CLIMATE-IG-2024-ZH | edition represented by seed registry entry; historical coverage not established | history-not-complete | official_sources/asia-pacific/HK/HKEX_Climate_Disclosure_Implementation_Guidance_2024_zh.pdf | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| HK-HKEX-ESG-CODE-C2 | edition represented by seed registry entry; historical coverage not established | history-not-complete | 未知 | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| HK-HKEX-FAQ-2026-EN | edition represented by seed registry entry; historical coverage not established | history-not-complete | official_sources/asia-pacific/HK/HKEX_ESG_Climate_FAQ_Consolidated_2026_en.pdf | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| HK-HKEX-FAQ-2026-ZH | edition represented by seed registry entry; historical coverage not established | history-not-complete | official_sources/asia-pacific/HK/HKEX_ESG_Climate_FAQ_Consolidated_2026_zh.pdf | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| HK-HKEX-GUIDANCE-ISSB-2024 | edition represented by seed registry entry; historical coverage not established | history-not-complete | official_sources/asia-pacific/HK/HKEX_ESG_Code_ISSB_Implementation_Guide_2025_en.pdf | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| HK-HKICPA-HKFRS-S1S2 | edition represented by seed registry entry; historical coverage not established | history-not-complete | 未知 | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| IFRS-S1-2023 | 2023 | official-live-link-only | 未知 | English PDF access requires IFRS navigator/download session; exact 2023 standard page retained |
| IFRS-S2-2023 | 2023 | official-live-link-only | 未知 | English PDF access requires IFRS navigator/download session; exact 2023 standard page retained |
| IN-SEBI-BRSR | edition represented by seed registry entry; historical coverage not established | history-not-complete | official_sources/asia-pacific/IN/India_SEBI_BRSR_Core_FAQ_2023.pdf | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| IND-SEBI-BRSR-CIRC-2023 | edition represented by seed registry entry; historical coverage not established | history-not-complete | official_sources/asia-pacific/IN/India_SEBI_BRSR_Core_Circular_2023.pdf | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| IND-SEBI-BRSR-FORMAT-2021 | edition represented by seed registry entry; historical coverage not established | history-not-complete | official_sources/asia-pacific/IN/India_SEBI_BRSR_Format_2021.pdf | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| IND-SEBI-BRSR-MEMO-2021 | edition represented by seed registry entry; historical coverage not established | history-not-complete | official_sources/asia-pacific/IN/India_SEBI_BRSR_2021_Memorandum.pdf | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| IND-SEBI-BRSR-REC-2024 | edition represented by seed registry entry; historical coverage not established | history-not-complete | official_sources/asia-pacific/IN/India_SEBI_BRSR_Recommendations_2024.pdf | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| ISSB-Adoption-Status-2023 | 2023 | official-live-link-only | 未知 | Jurisdictional adoption report is dynamic IFRS webpage |
| Netherlands-ESG | framework | not-found | 未知 | Round2: no standalone national ESG framework; CSRD/ESRS applies via EU law. |
| PCAF-Handbook-History | 2020-2023 | official-live-link-only | 未知 | Publication archive |
| SASB-IFRS-Integration-Announcement | 2022 | official-live-link-only | 未知 | Announcement page |
| SASB-Industry-Standards-History | 2018-2023 | official-live-link-only | 未知 | Standards catalogue is live/dynamic |
| SBTi-FLAG-Guidance | 2022 | official-live-link-only | 未知 | Official FLAG guidance page/PDF requires browser access |
| SBTi-Net-Zero-Updates | 2022-2024 | official-live-link-only | 未知 | Updates page |
| SFDR-Review-Proposal-2025 | proposal (COM/2025/841) | official-live-link-only | 未知 | SFDR review proposal aligning with Omnibus simplification; proposal stage, not yet adopted (round3 survey). |
| SG-MAS-SD | 2024-current | download-failed | 未知 | Invalid capture: title=Maintenance/robots=noindex, not a MAS rule page; exact operative rule and historical versions require manual retrieval. |
| SG-MAS-SGX | edition represented by seed registry entry; historical coverage not established | download-failed | 未知 | Invalid capture: saved HTML title is Maintenance with robots=noindex, not a MAS/SGX sustainability rule page. Exact source page returned a maintenance response; obtain operative MAS/SGX rule and historical editions manually. |
| Sweden-ESG | framework | not-found | 未知 | Round2: no standalone all-company framework; CSRD/ESRS; SOE sustainability reporting obligations. |
| TCFD-Scenario-Analysis-Guidance | 2017 | official-live-link-only | 未知 | Official scenario analysis guidance link |
| TCFD-Transfer-Announcement-2023 | 2023 | official-live-link-only | 未知 | FSB transfer and TCFD disbandment notice |
| UK-Taxonomy | framework | not-found | 未知 | Round2: gov.uk consultation outcome (2025-07-15) concludes taxonomy would not be effective / not adopted. |
| US-SEC-CLIMATE | Final rule 2024-03 | official-live-link-only | 未知 | Static download not obtained; check litigation and rescission status separately before applying |
| US-SEC-CLIMATE-2024 | edition represented by seed registry entry; historical coverage not established | history-not-complete | 未知 | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| US_NJ_ESG | 2023 | not-found | 未知 | Round2 investigation: S2814 is STEM fellowship bill; no comprehensive NJ ESG law; sectoral disclosure only. |
| US_OR_ESG | 2023 | not-found | 未知 | Round2 investigation: SB 543 is polystyrene/foodware, not ESG; no standalone Oregon ESG disclosure law verified. |
| Ukraine-ESG | framework | not-found | 未知 | Round2: NSSMC/IFC describing guidance under development, not an issued instrument. |

### 试点条款

| Pilot | 来源版本 | 条款数 | 可执行 | 完整双审 | 未完成要求 / 阻塞 |
|---|---|---:|---:|---:|---|
| P01 | SBTi-Net-Zero-Standard-v1.1 / 2023 | 5 | 2 | 5 | P01-C4-002: validatePair models bool but source marks fossil-fuel exception not modeled<br>P01-C4-003: Coverage formalized, category completeness unresolved<br>P01-C5-001: Context for total-emissions denominator; coverage implementation needs exclusions accounted<br>P01-R2-001: Not required, encouraged if significant; may be targeted, but excluded from C6/C7 thresholds. |
| P02 | SBTi-Net-Zero-Standard-v1.1 / 2023 | 2 | 2 | 2 | P02-C6-002: Implementation models branch; verify formal distinction in outputs |
| P03 | SBTi-Net-Zero-Standard-v1.1 / 2023 | 3 | 2 | 3 | P03-C7-003: Include all relevant categories; missing relevant category evidence must be reviewed. |
| P04 | SEBI-BRSR / 2021 BRSR format | 5 | 2 | 5 | P04-ENERGY-001: Disclose each and renewable total A+B+C; report energy in Joules or multiples.<br>P04-ENERGY-002: Disclose each and non-renewable total D+E+F.<br>P04-ENERGY-005: State whether external independent assessment/evaluation/assurance was carried out; if yes name agency. |
| P05 | PCAF-Global-Standard-2022 / 2022 Part A, 2nd ed. | 3 | 2 | 3 | P05-SOV-001: Use PPP-adjusted GDP (international USD) as denominator in attribution; formula: sovereign debt exposure × Scope 1 emissions / PPP-adjusted GDP. |

## 条款覆盖率与数据完整性

条款覆盖率：**未知**。虽然已有 inventory 来源/文档可用性记录，但它们不是完整条款清点范围，且未提供范围完整性标志；现存 provision 表只是试点要求清单，不能据此声称覆盖率。

- 来源工作表记录：48 行；dispatch 版本：44 个唯一键。状态分布：download-failed 2; history-not-complete 19; not-found 6; official-live-link-only 17.
- `inventory/` 和 `reviews/` 表缺失时按“待补”处理；因此完整清点、双审通过均没有可核验证据。
- 缺失不等于零：目前没有独立“未提供”的数值状态字段，不用 Nat/0 表示缺失。C6 覆盖字段若只允许 Nat，无法表达未提供；须以缺失标志/Option 化字段或显式 blocker 扩展，并保留失败样本。
- 自动验收只校验 CSV 字段、键、关联、路径/摘要、日期与状态一致性；原文语义、版本法律效力、替代关系仍需 A7/A8 独立复核。
