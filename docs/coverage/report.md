# 覆盖率与自动验收报告

> 由 `python3 tools/generate_coverage.py` 生成。所有数量按不同键或唯一 requirement_id 计。

## 手册第 6 节：核心统计

| 指标 | 当前值 | 口径 |
|---|---:|---|
| 已核查结果数 | 46 条 | sources/*.csv 中具有 checked_on 的结果记录数（非分单数）。 |
| 正文可读版本 | 1/721 = 0.1% | 仅反映同时有正向 content_verified 核实标记及本地正文文件的版本键，不代表其余版本不可读。 |
| 全库条款转换率 | 未知 | 当前证据不足以判断全库条款的转换完成率。 |
| 未核版本 | 718 | 未有 content_verified 正向确认；不表示已确认缺失。 |
| 已核实但正文不可读 | 2 | 主台账键中已核实但没有本地正文路径。 |
| 待识别来源键 | 676 | 主台账版本键在 sources 结果表中无匹配。 |
| 已下载记录 | 98 | 主台账 ledger_status=downloaded 的行数。 |
| 历史不完整但有文件 | 20 | ledger_status 非 downloaded 但 availability=available 的行数；与已下载分开统计。 |
| 在线正文（无本地副本） | 待识别 | 仅有链接、无本地副本的记录单列；不能仅凭缺少路径判定不可读。 |
| 原文要求（kind=source） | 17 | provisions 中唯一 ID。绑定实现：3 已实现 / 12 部分 / 2 未实现。 |
| 项目推导（derived/metadata） | 6 | 不计入原文要求；绑定实现：2 已实现 / 4 部分 / 0 未实现。 |
| 全部条款绑定状态 | 23 条 | 5 已实现 / 16 部分 / 2 未实现；状态读取 bindings/*.csv 的 implementation 列。 |
| 可执行原文要求 | 5/17 = 29.4% | 仅 kind=source 且 automation=executable。 |
| 人工判断 / 未定 | 12 / 0 | 仅统计 kind=source 的唯一 ID。 |
| 双审（全部要求及推导项） | 0/23 = 0.0% | text.csv 与 code.csv 均通过的唯一 ID；含未实现项及 derived/metadata。 |
| 双审（原文要求） | 0/17 = 0.0% | 限 kind=source，包含其中未实现项。 |
| 双审（项目推导/元数据） | 0/6 = 0.0% | derived/metadata 单列。 |
| 双审且已有实现 | 0/0 | 双审要求中排除 implementation=none 的口径；不将推导项自动等同原文要求。 |

- 实现模块记录：98 个不同路径。

## 版本结果

| 文档 ID | 版本/期间 | 已核查 | 正文可读 |
|---|---|---:|---:|
| AE-ADX-ESG-2025 | June 2025 | 否 | 否 |
| AE-DFM-ESG-2025 | 2025 | 否 | 否 |
| AE-SCA-ESG-2021 | 2021 and updates | 否 | 否 |
| AF-AO-ESG-current | current/unknown | 否 | 否 |
| AF-AO-ESG-history | historical versions (search required) | 否 | 否 |
| AF-APAC-COVERAGE | current | 否 | 否 |
| AF-BF-ESG-current | current/unknown | 否 | 否 |
| AF-BF-ESG-history | historical versions (search required) | 否 | 否 |
| AF-BI-ESG-current | current/unknown | 否 | 否 |
| AF-BI-ESG-history | historical versions (search required) | 否 | 否 |
| AF-BJ-ESG-current | current/unknown | 否 | 否 |
| AF-BJ-ESG-history | historical versions (search required) | 否 | 否 |
| AF-BW-ESG-current | current/unknown | 否 | 否 |
| AF-BW-ESG-history | historical versions (search required) | 否 | 否 |
| AF-CD-ESG-current | current/unknown | 否 | 否 |
| AF-CD-ESG-history | historical versions (search required) | 否 | 否 |
| AF-CF-ESG-current | current/unknown | 否 | 否 |
| AF-CF-ESG-history | historical versions (search required) | 否 | 否 |
| AF-CG-ESG-current | current/unknown | 否 | 否 |
| AF-CG-ESG-history | historical versions (search required) | 否 | 否 |
| AF-CI-ESG-current | current/unknown | 否 | 否 |
| AF-CI-ESG-history | historical versions (search required) | 否 | 否 |
| AF-CM-ESG-current | current/unknown | 否 | 否 |
| AF-CM-ESG-history | historical versions (search required) | 否 | 否 |
| AF-CV-ESG-current | current/unknown | 否 | 否 |
| AF-CV-ESG-history | historical versions (search required) | 否 | 否 |
| AF-DJ-ESG-current | current/unknown | 否 | 否 |
| AF-DJ-ESG-history | historical versions (search required) | 否 | 否 |
| AF-DZ-ESG-current | current/unknown | 否 | 否 |
| AF-DZ-ESG-history | historical versions (search required) | 否 | 否 |
| AF-EG-ESG-current | current/unknown | 否 | 否 |
| AF-EG-ESG-history | historical versions (search required) | 否 | 否 |
| AF-ER-ESG-current | current/unknown | 否 | 否 |
| AF-ER-ESG-history | historical versions (search required) | 否 | 否 |
| AF-ET-ESG-current | current/unknown | 否 | 否 |
| AF-ET-ESG-history | historical versions (search required) | 否 | 否 |
| AF-GA-ESG-current | current/unknown | 否 | 否 |
| AF-GA-ESG-history | historical versions (search required) | 否 | 否 |
| AF-GH-ESG-current | current/unknown | 否 | 否 |
| AF-GH-ESG-history | historical versions (search required) | 否 | 否 |
| AF-GM-ESG-current | current/unknown | 否 | 否 |
| AF-GM-ESG-history | historical versions (search required) | 否 | 否 |
| AF-GN-ESG-current | current/unknown | 否 | 否 |
| AF-GN-ESG-history | historical versions (search required) | 否 | 否 |
| AF-GQ-ESG-current | current/unknown | 否 | 否 |
| AF-GQ-ESG-history | historical versions (search required) | 否 | 否 |
| AF-GW-ESG-current | current/unknown | 否 | 否 |
| AF-GW-ESG-history | historical versions (search required) | 否 | 否 |
| AF-KE-ESG-current | current/unknown | 否 | 否 |
| AF-KE-ESG-history | historical versions (search required) | 否 | 否 |
| AF-KM-ESG-current | current/unknown | 否 | 否 |
| AF-KM-ESG-history | historical versions (search required) | 否 | 否 |
| AF-LR-ESG-current | current/unknown | 否 | 否 |
| AF-LR-ESG-history | historical versions (search required) | 否 | 否 |
| AF-LS-ESG-current | current/unknown | 否 | 否 |
| AF-LS-ESG-history | historical versions (search required) | 否 | 否 |
| AF-LY-ESG-current | current/unknown | 否 | 否 |
| AF-LY-ESG-history | historical versions (search required) | 否 | 否 |
| AF-MA-ESG-current | current/unknown | 否 | 否 |
| AF-MA-ESG-history | historical versions (search required) | 否 | 否 |
| AF-MG-ESG-current | current/unknown | 否 | 否 |
| AF-MG-ESG-history | historical versions (search required) | 否 | 否 |
| AF-ML-ESG-current | current/unknown | 否 | 否 |
| AF-ML-ESG-history | historical versions (search required) | 否 | 否 |
| AF-MR-ESG-current | current/unknown | 否 | 否 |
| AF-MR-ESG-history | historical versions (search required) | 否 | 否 |
| AF-MU-ESG-current | current/unknown | 否 | 否 |
| AF-MU-ESG-history | historical versions (search required) | 否 | 否 |
| AF-MW-ESG-current | current/unknown | 否 | 否 |
| AF-MW-ESG-history | historical versions (search required) | 否 | 否 |
| AF-MZ-ESG-current | current/unknown | 否 | 否 |
| AF-MZ-ESG-history | historical versions (search required) | 否 | 否 |
| AF-NA-ESG-current | current/unknown | 否 | 否 |
| AF-NA-ESG-history | historical versions (search required) | 否 | 否 |
| AF-NE-ESG-current | current/unknown | 否 | 否 |
| AF-NE-ESG-history | historical versions (search required) | 否 | 否 |
| AF-NG-ESG-history | historical versions (search required) | 否 | 否 |
| AF-RW-ESG-current | current/unknown | 否 | 否 |
| AF-RW-ESG-history | historical versions (search required) | 否 | 否 |
| AF-SC-ESG-current | current/unknown | 否 | 否 |
| AF-SC-ESG-history | historical versions (search required) | 否 | 否 |
| AF-SD-ESG-current | current/unknown | 否 | 否 |
| AF-SD-ESG-history | historical versions (search required) | 否 | 否 |
| AF-SL-ESG-current | current/unknown | 否 | 否 |
| AF-SL-ESG-history | historical versions (search required) | 否 | 否 |
| AF-SN-ESG-current | current/unknown | 否 | 否 |
| AF-SN-ESG-history | historical versions (search required) | 否 | 否 |
| AF-SO-ESG-current | current/unknown | 否 | 否 |
| AF-SO-ESG-history | historical versions (search required) | 否 | 否 |
| AF-SS-ESG-current | current/unknown | 否 | 否 |
| AF-SS-ESG-history | historical versions (search required) | 否 | 否 |
| AF-ST-ESG-current | current/unknown | 否 | 否 |
| AF-ST-ESG-history | historical versions (search required) | 否 | 否 |
| AF-SZ-ESG-current | current/unknown | 否 | 否 |
| AF-SZ-ESG-history | historical versions (search required) | 否 | 否 |
| AF-TD-ESG-current | current/unknown | 否 | 否 |
| AF-TD-ESG-history | historical versions (search required) | 否 | 否 |
| AF-TG-ESG-current | current/unknown | 否 | 否 |
| AF-TG-ESG-history | historical versions (search required) | 否 | 否 |
| AF-TN-ESG-current | current/unknown | 否 | 否 |
| AF-TN-ESG-history | historical versions (search required) | 否 | 否 |
| AF-TZ-ESG-current | current/unknown | 否 | 否 |
| AF-TZ-ESG-history | historical versions (search required) | 否 | 否 |
| AF-UG-ESG-current | current/unknown | 否 | 否 |
| AF-UG-ESG-history | historical versions (search required) | 否 | 否 |
| AF-ZA-ESG-history | historical versions (search required) | 否 | 否 |
| AF-ZM-ESG-current | current/unknown | 否 | 否 |
| AF-ZM-ESG-history | historical versions (search required) | 否 | 否 |
| AF-ZW-ESG-current | current/unknown | 否 | 否 |
| AF-ZW-ESG-history | historical versions (search required) | 否 | 否 |
| AG_ECCB | current | 否 | 否 |
| AR_CNVSF | current | 否 | 否 |
| AR_ESG | current | 否 | 否 |
| AS-APAC-COVERAGE | current | 否 | 否 |
| AU-APAC-COVERAGE | current | 否 | 否 |
| AU-ASIC-SR | edition represented by seed registry entry; historical coverage not established | 否 | 否 |
| AU_ASIC_sustainability | 2024-current | 否 | 否 |
| AU_ASX_CG | 4th edition | 否 | 否 |
| AW_CBA | current | 否 | 否 |
| BB_FSC | current | 否 | 否 |
| BD-APAC-COVERAGE | current | 否 | 否 |
| BD_BSEC_ESG | current | 否 | 否 |
| BH-BHB-ESG | latest | 否 | 否 |
| BM_BMA | current | 否 | 否 |
| BN-APAC-COVERAGE | current | 否 | 否 |
| BO_ASFI | current | 否 | 否 |
| BR-CVM-193 | edition represented by seed registry entry; historical coverage not established | 否 | 否 |
| BR-CVM-244 | edition represented by seed registry entry; historical coverage not established | 否 | 否 |
| BR_B3_ESG | current | 否 | 否 |
| BR_CVM193 | current | 否 | 否 |
| BR_CVM244_local | 2026 | 否 | 否 |
| BR_CVM_193 | 2023 | 否 | 否 |
| BR_CVM_244 | 2026 | 否 | 否 |
| BR_GREEN_TAXONOMY | 2023 | 否 | 否 |
| BS_SC | current | 否 | 否 |
| BT-APAC-COVERAGE | current | 否 | 否 |
| BZ_IFS | current | 否 | 否 |
| Belgium-ESG | framework | 否 | 否 |
| CA-OSFI-B15-FR | 2023 | 否 | 否 |
| CA-OSFI-B303 | edition represented by seed registry entry; historical coverage not established | 是 | 否 |
| CA_CSA_NI51522 | 2019 | 否 | 否 |
| CA_CSA_NI51_522 | 2019 | 否 | 否 |
| CA_FED_NET_ZERO_ACT | 2016 | 否 | 否 |
| CA_OSFI_B15 | 2023 | 否 | 否 |
| CA_OSFI_B15_PDF | 2023 | 否 | 否 |
| CA_OSFI_B15_history | 2021 | 否 | 否 |
| CA_SUSTAINABLE_FINANCE | 2023 | 否 | 否 |
| CC-APAC-COVERAGE | current | 否 | 否 |
| CDSB-Framework-2019 | 2019 | 否 | 否 |
| CDSB-ISSB-Merger-2022 | 2022 | 是 | 否 |
| CI-BRVM-ESG | latest | 否 | 否 |
| CK-APAC-COVERAGE | current | 否 | 否 |
| CL_CMF461 | current | 否 | 否 |
| CL_CMF_385_history | 2016-2021 | 否 | 否 |
| CL_CMF_461 | 2021 | 否 | 否 |
| CN-APAC-COVERAGE | current | 否 | 否 |
| CN-ESG-APPLICATION-GUIDE | 2024 | 否 | 否 |
| CN-MOF-BASIC | edition represented by seed registry entry; historical coverage not established | 否 | 否 |
| CO_ESG | current | 否 | 否 |
| CO_SFC_Circular029 | 2021 | 否 | 否 |
| CO_SFC_ESG | current | 否 | 否 |
| CR_SUGEVAL | current | 否 | 否 |
| CSRD | 2022/2464 | 否 | 否 |
| CU_BCC | current | 否 | 否 |
| CW_CBCS | current | 否 | 否 |
| CX-APAC-COVERAGE | current | 否 | 否 |
| China_MOF_standards | current | 否 | 否 |
| China_exchange_ESG | 2024-current | 否 | 否 |
| China_green_catalog | 2021 | 否 | 否 |
| Climate-Delegated | EU 2021/2139 | 否 | 否 |
| Complementary-Delegated | EU 2023/2485 | 否 | 否 |
| DM_ECCB | current | 否 | 否 |
| DO_SIV | current | 否 | 否 |
| Denmark-ESG | framework | 否 | 否 |
| EC_SCVS | current | 否 | 否 |
| EG-FRA-ESG | latest | 否 | 否 |
| ESRS | EU 2023/2772 | 否 | 否 |
| ESRS-amendment | EU 2025/1416 | 否 | 否 |
| EU-CLIMATE-DEL-2021 | enacted OJ text | 否 | 否 |
| EU-COMPL-DEL-2023 | enacted OJ text | 否 | 否 |
| EU-CSRD | 2022/2464 | 否 | 否 |
| EU-CSRD-2022 | enacted OJ text | 否 | 否 |
| EU-Climate-Delegated | EU 2021/2139 | 否 | 否 |
| EU-Complementary | EU 2023/2485 | 否 | 否 |
| EU-Disclosure | EU 2021/2178 | 否 | 否 |
| EU-ESRS | Consolidated version 2025-01-01 | 否 | 否 |
| EU-ESRS | Delegated Regulation 2023/2772 original OJ | 是 | 否 |
| EU-ESRS | Delegated Regulation 2025/1416 stop-the-clock amendment | 否 | 否 |
| EU-ESRS-2023 | edition represented by seed registry entry; historical coverage not established | 是 | 否 |
| EU-ESRS-2023 | enacted OJ text | 否 | 否 |
| EU-NFRD | 2014/95/EU | 否 | 否 |
| EU-NFRD-2014 | enacted OJ text | 否 | 否 |
| EU-SFDR | EU 2019/2088 | 否 | 否 |
| EU-SFDR-2019 | enacted OJ text | 否 | 否 |
| EU-TAX-DISC-2021 | enacted OJ text | 否 | 否 |
| EU-TAX-REPORTING-2020 | enacted OJ text | 否 | 否 |
| EU-TAXONOMY-2020 | enacted OJ text | 否 | 否 |
| EU-Taxonomy | EU 2020/852 | 否 | 否 |
| EU27-AT-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-BE-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-BG-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-CY-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-CZ-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-DE-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-DK-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-EE-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-ES-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-FI-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-FR-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-GR-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-HISTORICAL | NFRD 2014/95/EU transpositions | 否 | 否 |
| EU27-HR-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-HU-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-IE-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-IT-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-LT-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-LU-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-LV-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-MT-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-NL-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-PL-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-PT-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-RO-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-SE-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-SI-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-SK-CSRD-SEARCH | CSRD transposition verification pending | 否 | 否 |
| EU27-TRANSPOSITION | CSRD-2022/2464 member-state transposition status | 否 | 否 |
| FJ-APAC-COVERAGE | current | 否 | 否 |
| FM-APAC-COVERAGE | current | 否 | 否 |
| Finland-ESG | framework | 否 | 否 |
| France-AGEC | 2020 | 否 | 否 |
| France-Transition-law | 2015 | 否 | 否 |
| GD_ECCB | current | 否 | 否 |
| GH-GSE-ESG | latest | 否 | 否 |
| GHG-CORP | Corporate Accounting and Reporting Standard 2004 revised edition | 否 | 否 |
| GHG-Corporate-Standard | 2004 | 否 | 否 |
| GHG-Product-Standard | 2011 | 是 | 否 |
| GHG-SCOPE2 | Scope 2 Guidance 2015 | 否 | 否 |
| GHG-SCOPE2 | Scope 2 Revision Guide Framework 2024 | 否 | 否 |
| GHG-SCOPE3 | Corporate Value Chain (Scope 3) Standard 2011 | 否 | 否 |
| GHG-Scope2-Guidance | 2015 | 否 | 否 |
| GHG-Scope2-Revision | 2024 | 否 | 否 |
| GHG-Scope3-Standard | 2011 | 否 | 否 |
| GHG-Value-Chain-Guidance | 2014 | 是 | 否 |
| GLOBAL-GHG-CORP | edition represented by seed registry entry; historical coverage not established | 是 | 否 |
| GLOBAL-GRI-1 | edition represented by seed registry entry; historical coverage not established | 是 | 否 |
| GLOBAL-GRI-305 | edition represented by seed registry entry; historical coverage not established | 是 | 否 |
| GLOBAL-IFRS-S1S2 | edition represented by seed registry entry; historical coverage not established | 否 | 否 |
| GL_GOV | current | 否 | 否 |
| GRI-1 | Foundation 2021 | 否 | 否 |
| GRI-1-Foundation-2021 | 2021 | 否 | 否 |
| GRI-102 | Climate Change 2025 GSSB approved text | 否 | 否 |
| GRI-102 | Climate Change and Just Transition 2025 earlier approval draft | 否 | 否 |
| GRI-102-Climate-Change-2025 | 2025 | 否 | 否 |
| GRI-305 | Emissions 2016 Chinese | 否 | 否 |
| GRI-305 | Emissions 2016 English | 否 | 否 |
| GRI-305-Emissions-2016-en | 2016 | 否 | 否 |
| GRI-305-Emissions-2016-zh | 2016 | 否 | 否 |
| GRI-Industry-Series | 2022-2025 | 是 | 否 |
| GT_BV_guide | current | 否 | 否 |
| GU-APAC-COVERAGE | current | 否 | 否 |
| GY_BOI | current | 否 | 否 |
| Germany-FCSG | 2021 | 否 | 否 |
| HK-APAC-COVERAGE | current | 否 | 否 |
| HK-EEB-EMSD-BLDG-GHG-2026 | edition represented by seed registry entry; historical coverage not established | 否 | 否 |
| HK-FSTB-ROADMAP-2024 | edition represented by seed registry entry; historical coverage not established | 否 | 否 |
| HK-FSTB-ROADMAP-2024-ZH | edition represented by seed registry entry; historical coverage not established | 否 | 否 |
| HK-HKEX-CLIMATE-CONSULT-2024 | edition represented by seed registry entry; historical coverage not established | 是 | 否 |
| HK-HKEX-CLIMATE-IG-2024 | edition represented by seed registry entry; historical coverage not established | 是 | 否 |
| HK-HKEX-CLIMATE-IG-2024-ZH | edition represented by seed registry entry; historical coverage not established | 是 | 否 |
| HK-HKEX-ESG-CODE-C2 | edition represented by seed registry entry; historical coverage not established | 是 | 否 |
| HK-HKEX-FAQ-2026-EN | edition represented by seed registry entry; historical coverage not established | 是 | 否 |
| HK-HKEX-FAQ-2026-ZH | edition represented by seed registry entry; historical coverage not established | 是 | 否 |
| HK-HKEX-GUIDANCE-ISSB-2024 | edition represented by seed registry entry; historical coverage not established | 是 | 否 |
| HK-HKICPA-GUIDANCE-PART1-2025 | edition represented by seed registry entry; historical coverage not established | 否 | 否 |
| HK-HKICPA-GUIDANCE-PART2-2025 | edition represented by seed registry entry; historical coverage not established | 否 | 否 |
| HK-HKICPA-HKFRS-S1S2 | edition represented by seed registry entry; historical coverage not established | 是 | 否 |
| HK-HKICPA-UPDATE-319 | edition represented by seed registry entry; historical coverage not established | 否 | 否 |
| HKEX-APP-C2 | 2023-12-31 snapshot | 否 | 否 |
| HKEX-APP-C2 | 2023-12-31 snapshot (Traditional Chinese) | 否 | 否 |
| HKEX-APP-C2 | 2025 climate amendments/current text | 否 | 否 |
| HKEX-APP-C2-ZH-ALT | 2023-12-31 snapshot (Traditional Chinese) | 否 | 否 |
| HKEX-C2-2025 | 2025-current | 否 | 否 |
| HKEX-ESG-ISSB | edition represented by seed registry entry; historical coverage not established | 否 | 否 |
| HKEX-ESG-REV | 2015 consultation conclusions | 否 | 否 |
| HKEX-ESG-REV | 2019 consultation conclusions | 否 | 否 |
| HKEX-ESG-REV | 2019 consultation conclusions (Traditional Chinese) | 否 | 否 |
| HKEX-ESG-REV | 2019 consultation conclusions Traditional Chinese | 否 | 否 |
| HM-APAC-COVERAGE | current | 否 | 否 |
| HN_CNBS | current | 否 | 否 |
| HT_BRH | current | 否 | 否 |
| ICMA-GBP-2014 | 2014 | 否 | 否 |
| ICMA-GBP-2017 | 2017 | 否 | 否 |
| ICMA-GBP-2021 | 2021 | 否 | 否 |
| ICMA-GSS-2023 | 2023 | 否 | 否 |
| ICMA-SLBP-2017 | 2017 | 否 | 否 |
| ICMA-SLBP-2020 | 2020 | 否 | 否 |
| ICMA-SLBP-2023 | 2023 | 否 | 否 |
| ICMA-SLLP | 2020 | 否 | 否 |
| ID-APAC-COVERAGE | current | 否 | 否 |
| ID-OJK-POJK-51 | 2017-current | 否 | 否 |
| IDX_sustainability | 2021-current | 否 | 否 |
| IFRS-S1-2023 | 2023 | 是 | 否 |
| IFRS-S2-2023 | 2023 | 是 | 否 |
| IL-TASE-ESG-2023 | 2023 onward | 否 | 否 |
| IN-APAC-COVERAGE | current | 否 | 否 |
| IN-SEBI-BRSR | edition represented by seed registry entry; historical coverage not established | 是 | 否 |
| IN-SEBI-BRSR-CORE | 2023 | 否 | 否 |
| IN-SEBI-BRSR-INDSTD | 2024 | 否 | 否 |
| IND-SEBI-BRSR-CIRC-2023 | edition represented by seed registry entry; historical coverage not established | 是 | 否 |
| IND-SEBI-BRSR-FORMAT-2021 | edition represented by seed registry entry; historical coverage not established | 是 | 否 |
| IND-SEBI-BRSR-MEMO-2021 | edition represented by seed registry entry; historical coverage not established | 是 | 否 |
| IND-SEBI-BRSR-REC-2024 | edition represented by seed registry entry; historical coverage not established | 是 | 否 |
| IR-APAC-COVERAGE | current | 否 | 否 |
| ISSB-Adoption-Status-2023 | 2023 | 是 | 否 |
| India_BRSR_2024_2025-26 | 2024-2025/26 | 否 | 否 |
| Ireland-ESG | framework | 否 | 否 |
| Italy-ESG | framework | 否 | 否 |
| JM_FSC | current | 否 | 否 |
| JP-APAC-COVERAGE | current | 否 | 否 |
| JP-MOE-GF | 2022 (English PDF; originally labelled 2024) | 否 | 否 |
| JP-MOE-GF | Green Bond Guidelines 2017 | 否 | 否 |
| JP-MOE-GF | Green Bond and Sustainability-Linked Bond Guidelines 2020 | 否 | 否 |
| JP-MOE-GF | Green Bond and Sustainability-Linked Bond Guidelines 2022 (Japanese) | 否 | 否 |
| JP-MOE-GF | Green Bond and Sustainability-Linked Bond/Loan Guidelines 2026 | 否 | 否 |
| JP-MOE-GF-2022-EN | 2022 (English PDF; originally labelled 2024) | 否 | 否 |
| JP-MOE-GF-2022-JA | 2022 Japanese | 否 | 否 |
| Japan_JBRC_guidance | current | 否 | 否 |
| Japan_METI_green_guidelines | current | 否 | 否 |
| Japan_TSE_climate | current | 否 | 否 |
| KE-NSE-ESG-2021 | November 2021 | 否 | 否 |
| KG-APAC-COVERAGE | current | 否 | 否 |
| KH-APAC-COVERAGE | current | 否 | 否 |
| KI-APAC-COVERAGE | current | 否 | 否 |
| KN_ECCB | current | 否 | 否 |
| KP-APAC-COVERAGE | current | 否 | 否 |
| KR-APAC-COVERAGE | current | 否 | 否 |
| KW-BK-ESG | latest | 否 | 否 |
| KY_CIMA | current | 否 | 否 |
| KZ-APAC-COVERAGE | current | 否 | 否 |
| Korea_KESG | current | 否 | 否 |
| Korea_KRX_ESG | current | 否 | 否 |
| Korea_Ktaxonomy | current | 否 | 否 |
| LA-APAC-COVERAGE | current | 否 | 否 |
| LC_ECCB | current | 否 | 否 |
| LK-APAC-COVERAGE | current | 否 | 否 |
| LK_CSE_ESG | current | 否 | 否 |
| M49-AE-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-AG | M49-current | 否 | 否 |
| M49-AI | M49-current | 否 | 否 |
| M49-ALA | 2026 inventory | 否 | 否 |
| M49-ALB | 2026 inventory | 否 | 否 |
| M49-AM-ESG-current | current/unknown | 否 | 否 |
| M49-AM-ESG-history | historical versions (search required) | 否 | 否 |
| M49-AM-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-AND | 2026 inventory | 否 | 否 |
| M49-AO-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-AR | M49-current | 否 | 否 |
| M49-AUT | 2026 inventory | 否 | 否 |
| M49-AW | M49-current | 否 | 否 |
| M49-AZ-ESG-current | current/unknown | 否 | 否 |
| M49-AZ-ESG-history | historical versions (search required) | 否 | 否 |
| M49-AZ-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-BB | M49-current | 否 | 否 |
| M49-BEL | 2026 inventory | 否 | 否 |
| M49-BF-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-BGR | 2026 inventory | 否 | 否 |
| M49-BH-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-BI-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-BIH | 2026 inventory | 否 | 否 |
| M49-BJ-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-BL | M49-current | 否 | 否 |
| M49-BLR | 2026 inventory | 否 | 否 |
| M49-BM | M49-current | 否 | 否 |
| M49-BO | M49-current | 否 | 否 |
| M49-BQ | M49-current | 否 | 否 |
| M49-BR | M49-current | 否 | 否 |
| M49-BS | M49-current | 否 | 否 |
| M49-BV | M49-current | 否 | 否 |
| M49-BW-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-BZ | M49-current | 否 | 否 |
| M49-CA | M49-current | 否 | 否 |
| M49-CD-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-CF-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-CG-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-CHE | 2026 inventory | 否 | 否 |
| M49-CI-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-CL | M49-current | 否 | 否 |
| M49-CM-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-CO | M49-current | 否 | 否 |
| M49-CR | M49-current | 否 | 否 |
| M49-CU | M49-current | 否 | 否 |
| M49-CV-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-CW | M49-current | 否 | 否 |
| M49-CY-ESG-current | current/unknown | 否 | 否 |
| M49-CY-ESG-history | historical versions (search required) | 否 | 否 |
| M49-CY-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-CZE | 2026 inventory | 否 | 否 |
| M49-DEU | 2026 inventory | 否 | 否 |
| M49-DJ-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-DM | M49-current | 否 | 否 |
| M49-DNK | 2026 inventory | 否 | 否 |
| M49-DO | M49-current | 否 | 否 |
| M49-DZ-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-EC | M49-current | 否 | 否 |
| M49-EG-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-EH-ESG-current | current/unknown | 否 | 否 |
| M49-EH-ESG-history | historical versions (search required) | 否 | 否 |
| M49-EH-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-ER-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-ESP | 2026 inventory | 否 | 否 |
| M49-EST | 2026 inventory | 否 | 否 |
| M49-ET-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-FIN | 2026 inventory | 否 | 否 |
| M49-FK | M49-current | 否 | 否 |
| M49-FRA | 2026 inventory | 否 | 否 |
| M49-FRO | 2026 inventory | 否 | 否 |
| M49-GA-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-GBR | 2026 inventory | 否 | 否 |
| M49-GD | M49-current | 否 | 否 |
| M49-GE-ESG-current | current/unknown | 否 | 否 |
| M49-GE-ESG-history | historical versions (search required) | 否 | 否 |
| M49-GE-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-GF | M49-current | 否 | 否 |
| M49-GGY | 2026 inventory | 否 | 否 |
| M49-GH-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-GIB | 2026 inventory | 否 | 否 |
| M49-GL | M49-current | 否 | 否 |
| M49-GM-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-GN-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-GP | M49-current | 否 | 否 |
| M49-GQ-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-GRC | 2026 inventory | 否 | 否 |
| M49-GS | M49-current | 否 | 否 |
| M49-GT | M49-current | 否 | 否 |
| M49-GW-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-GY | M49-current | 否 | 否 |
| M49-HN | M49-current | 否 | 否 |
| M49-HRV | 2026 inventory | 否 | 否 |
| M49-HT | M49-current | 否 | 否 |
| M49-HUN | 2026 inventory | 否 | 否 |
| M49-IL-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-IMN | 2026 inventory | 否 | 否 |
| M49-IO-ESG-current | current/unknown | 否 | 否 |
| M49-IO-ESG-history | historical versions (search required) | 否 | 否 |
| M49-IO-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-IQ-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-IRL | 2026 inventory | 否 | 否 |
| M49-ISL | 2026 inventory | 否 | 否 |
| M49-ITA | 2026 inventory | 否 | 否 |
| M49-JEY | 2026 inventory | 否 | 否 |
| M49-JM | M49-current | 否 | 否 |
| M49-JO-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-KE-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-KM-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-KN | M49-current | 否 | 否 |
| M49-KW-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-KY | M49-current | 否 | 否 |
| M49-LB-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-LC | M49-current | 否 | 否 |
| M49-LIE | 2026 inventory | 否 | 否 |
| M49-LR-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-LS-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-LTU | 2026 inventory | 否 | 否 |
| M49-LUX | 2026 inventory | 否 | 否 |
| M49-LVA | 2026 inventory | 否 | 否 |
| M49-LY-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-MA-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-MCO | 2026 inventory | 否 | 否 |
| M49-MDA | 2026 inventory | 否 | 否 |
| M49-MF | M49-current | 否 | 否 |
| M49-MG-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-MKD | 2026 inventory | 否 | 否 |
| M49-ML-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-MLT | 2026 inventory | 否 | 否 |
| M49-MNE | 2026 inventory | 否 | 否 |
| M49-MQ | M49-current | 否 | 否 |
| M49-MR-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-MS | M49-current | 否 | 否 |
| M49-MU-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-MW-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-MX | M49-current | 否 | 否 |
| M49-MZ-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-NA-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-NE-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-NG-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-NI | M49-current | 否 | 否 |
| M49-NLD | 2026 inventory | 否 | 否 |
| M49-NOR | 2026 inventory | 否 | 否 |
| M49-OM-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-PA | M49-current | 否 | 否 |
| M49-PE | M49-current | 否 | 否 |
| M49-PM | M49-current | 否 | 否 |
| M49-POL | 2026 inventory | 否 | 否 |
| M49-PR | M49-current | 否 | 否 |
| M49-PRT | 2026 inventory | 否 | 否 |
| M49-PS-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-PY | M49-current | 否 | 否 |
| M49-QA-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-RE-ESG-current | current/unknown | 否 | 否 |
| M49-RE-ESG-history | historical versions (search required) | 否 | 否 |
| M49-RE-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-ROU | 2026 inventory | 否 | 否 |
| M49-RUS | 2026 inventory | 否 | 否 |
| M49-RW-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-SA-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-SC-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-SD-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-SH-ESG-current | current/unknown | 否 | 否 |
| M49-SH-ESG-history | historical versions (search required) | 否 | 否 |
| M49-SH-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-SJM | 2026 inventory | 否 | 否 |
| M49-SL-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-SMR | 2026 inventory | 否 | 否 |
| M49-SN-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-SO-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-SR | M49-current | 否 | 否 |
| M49-SRB | 2026 inventory | 否 | 否 |
| M49-SS-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-ST-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-SV | M49-current | 否 | 否 |
| M49-SVK | 2026 inventory | 否 | 否 |
| M49-SVN | 2026 inventory | 否 | 否 |
| M49-SWE | 2026 inventory | 否 | 否 |
| M49-SX | M49-current | 否 | 否 |
| M49-SY-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-SZ-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-TC | M49-current | 否 | 否 |
| M49-TD-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-TF-ESG-current | current/unknown | 否 | 否 |
| M49-TF-ESG-history | historical versions (search required) | 否 | 否 |
| M49-TF-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-TG-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-TN-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-TR-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-TT | M49-current | 否 | 否 |
| M49-TZ-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-UG-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-UKR | 2026 inventory | 否 | 否 |
| M49-US | M49-current | 否 | 否 |
| M49-UY | M49-current | 否 | 否 |
| M49-VAT | 2026 inventory | 否 | 否 |
| M49-VC | M49-current | 否 | 否 |
| M49-VE | M49-current | 否 | 否 |
| M49-VG | M49-current | 否 | 否 |
| M49-VI | M49-current | 否 | 否 |
| M49-YE-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-YT-ESG-current | current/unknown | 否 | 否 |
| M49-YT-ESG-history | historical versions (search required) | 否 | 否 |
| M49-YT-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-ZA-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-ZM-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-ZW-inventory | UN M49 current scope inventory | 否 | 否 |
| M49-audit | UN M49 overview checked 2026-12-15 | 否 | 否 |
| MA-CMAS-ESG | latest | 否 | 否 |
| ME-AE-ESG-history | historical versions (search required) | 否 | 否 |
| ME-BH-ESG-current | current/unknown | 否 | 否 |
| ME-BH-ESG-history | historical versions (search required) | 否 | 否 |
| ME-IL-ESG-current | current/unknown | 否 | 否 |
| ME-IL-ESG-history | historical versions (search required) | 否 | 否 |
| ME-IQ-ESG-current | current/unknown | 否 | 否 |
| ME-IQ-ESG-history | historical versions (search required) | 否 | 否 |
| ME-JO-ESG-current | current/unknown | 否 | 否 |
| ME-JO-ESG-history | historical versions (search required) | 否 | 否 |
| ME-KW-ESG-current | current/unknown | 否 | 否 |
| ME-KW-ESG-history | historical versions (search required) | 否 | 否 |
| ME-LB-ESG-current | current/unknown | 否 | 否 |
| ME-LB-ESG-history | historical versions (search required) | 否 | 否 |
| ME-OM-ESG-current | current/unknown | 否 | 否 |
| ME-OM-ESG-history | historical versions (search required) | 否 | 否 |
| ME-PS-ESG-current | current/unknown | 否 | 否 |
| ME-PS-ESG-history | historical versions (search required) | 否 | 否 |
| ME-QA-ESG-current | current/unknown | 否 | 否 |
| ME-QA-ESG-history | historical versions (search required) | 否 | 否 |
| ME-SA-ESG-current | current/unknown | 否 | 否 |
| ME-SA-ESG-history | historical versions (search required) | 否 | 否 |
| ME-SY-ESG-current | current/unknown | 否 | 否 |
| ME-SY-ESG-history | historical versions (search required) | 否 | 否 |
| ME-TR-ESG-current | current/unknown | 否 | 否 |
| ME-TR-ESG-history | historical versions (search required) | 否 | 否 |
| ME-YE-ESG-current | current/unknown | 否 | 否 |
| ME-YE-ESG-history | historical versions (search required) | 否 | 否 |
| MH-APAC-COVERAGE | current | 否 | 否 |
| MM-APAC-COVERAGE | current | 否 | 否 |
| MN-APAC-COVERAGE | current | 否 | 否 |
| MO-APAC-COVERAGE | current | 否 | 否 |
| MP-APAC-COVERAGE | current | 否 | 否 |
| MU-Green-Bonds-2021 | 2021 | 否 | 否 |
| MV-APAC-COVERAGE | current | 否 | 否 |
| MX_CNVB_sustainable_finance | 2024 | 否 | 否 |
| MX_ESG | current | 否 | 否 |
| MY-APAC-COVERAGE | current | 否 | 否 |
| MY_Bursa_ESG | current | 否 | 否 |
| NC-APAC-COVERAGE | current | 否 | 否 |
| NF-APAC-COVERAGE | current | 否 | 否 |
| NFRD | 2014/95/EU | 否 | 否 |
| NG-NGX-ESG | latest | 否 | 否 |
| NG-NSE-SDG-2018 | 2018 | 否 | 否 |
| NGFS-Phase-I | 2020 | 否 | 否 |
| NGFS-Phase-II | 2021 | 否 | 否 |
| NGFS-Phase-III | 2022 | 否 | 否 |
| NGFS-Phase-IV | 2023 | 否 | 否 |
| NI_BCN | current | 否 | 否 |
| NP-APAC-COVERAGE | current | 否 | 否 |
| NR-APAC-COVERAGE | current | 否 | 否 |
| NU-APAC-COVERAGE | current | 否 | 否 |
| NZ-APAC-COVERAGE | current | 否 | 否 |
| NZ_XRB_climate | current | 否 | 否 |
| Netherlands-ESG | framework | 是 | 否 |
| Norway-climate-disclosure | 2013-2022 | 否 | 否 |
| OJK_PO51_2017_en | 2017 | 否 | 否 |
| OM-MS-ESG | latest | 否 | 否 |
| PA_SMV | current | 否 | 否 |
| PCAF-Global-Standard-2022 | 2022 | 是 | 是 |
| PCAF-Handbook-History | 2020-2023 | 是 | 否 |
| PE_ESG | current | 否 | 否 |
| PE_SMV | current | 否 | 否 |
| PF-APAC-COVERAGE | current | 否 | 否 |
| PG-APAC-COVERAGE | current | 否 | 否 |
| PH-APAC-COVERAGE | current | 否 | 否 |
| PH_SEC_ESG | current | 否 | 否 |
| PK-APAC-COVERAGE | current | 否 | 否 |
| PK_SECP_ESG | current | 否 | 否 |
| PN-APAC-COVERAGE | current | 否 | 否 |
| PR_OCIF | current | 否 | 否 |
| PW-APAC-COVERAGE | current | 否 | 否 |
| PY_BVPASA | current | 否 | 否 |
| Poland-ESG | framework | 否 | 否 |
| Portugal-ESG | framework | 否 | 否 |
| QA-QSE-ESG | latest | 否 | 否 |
| RU-XBRL-TAXONOMY | 7.5.1.0 | 否 | 否 |
| Russia-ESG | framework | 否 | 否 |
| SA-CMA-ESG | latest | 否 | 否 |
| SA-SRB-Taxonomy | consultation/latest | 否 | 否 |
| SASB-IFRS-Integration-Announcement | 2022 | 是 | 否 |
| SASB-Industry-Standards-History | 2018-2023 | 是 | 否 |
| SB-APAC-COVERAGE | current | 否 | 否 |
| SBTi-FLAG-Guidance | 2022 | 是 | 否 |
| SBTi-Net-Zero-Standard-v1 | v1.3.2 (served 2026); requested v1.0 (2021) | 否 | 否 |
| SBTi-Net-Zero-Standard-v1.1 | 2023 | 否 | 否 |
| SBTi-Net-Zero-Updates | 2022-2024 | 是 | 否 |
| SEBI-BRSR | 2021 BRSR format | 否 | 否 |
| SEBI-BRSR-CORE | 2023 FAQ | 否 | 否 |
| SEBI-BRSR-CORE | 2023 circular 122 | 否 | 否 |
| SEBI-BRSR-CORE | 2024 Industry Standards | 否 | 否 |
| SEBI_BRSR_2021_direct | 2021 | 否 | 否 |
| SFDR | EU 2019/2088 | 否 | 否 |
| SFDR-Review-Proposal-2025 | proposal (COM/2025/841) | 是 | 否 |
| SG-APAC-COVERAGE | current | 否 | 否 |
| SG-MAS-SD | 2024-current | 是 | 否 |
| SG-MAS-SGX | edition represented by seed registry entry; historical coverage not established | 是 | 否 |
| SG_MAS | current | 否 | 否 |
| SG_SGX_Rule_711 | 2021-current | 否 | 否 |
| SN-BVMT-ESG | latest | 否 | 否 |
| SR_CBM | current | 否 | 否 |
| SV_BCR | current | 否 | 否 |
| Spain-ESG | framework | 否 | 否 |
| Sweden-ESG | framework | 是 | 否 |
| Swiss-Taxonomy | 2024 | 否 | 否 |
| Switzerland-SECO-climate | 2013-2024 | 否 | 否 |
| Switzerland-SIX-ESG | 2021 | 否 | 否 |
| TCFD-Final-Recommendations | 2017 | 否 | 否 |
| TCFD-Scenario-Analysis-Guidance | 2017 | 是 | 否 |
| TCFD-Status-Report-2021 | 2021 | 否 | 否 |
| TCFD-Status-Report-2022 | 2022 | 否 | 否 |
| TCFD-Status-Report-2023 | 2023 | 否 | 否 |
| TCFD-Transfer-Announcement-2023 | 2023 | 是 | 否 |
| TH-APAC-COVERAGE | current | 否 | 否 |
| TH_SET_ESG | current | 否 | 否 |
| TJ-APAC-COVERAGE | current | 否 | 否 |
| TK-APAC-COVERAGE | current | 否 | 否 |
| TL-APAC-COVERAGE | current | 否 | 否 |
| TM-APAC-COVERAGE | current | 否 | 否 |
| TN-CMF-ESG | latest | 否 | 否 |
| TNFD-Beta-Materials | 2022-2023 | 否 | 否 |
| TNFD-LEAP-Guidance-v2 | 2023 | 否 | 否 |
| TNFD-Recommendations-v1 | 2023 | 否 | 否 |
| TO-APAC-COVERAGE | current | 否 | 否 |
| TT_SIA | current | 否 | 否 |
| TV-APAC-COVERAGE | current | 否 | 否 |
| Taxonomy-Disclosure | EU 2021/2178 | 否 | 否 |
| Turkey-ESG | framework | 否 | 否 |
| UK-FCA-SDR | 2023 policy statement | 否 | 否 |
| UK-FCA-SDR | edition represented by seed registry entry; historical coverage not established | 否 | 否 |
| UK-SRS | 2025 UK Sustainability Reporting Standards | 否 | 否 |
| UK-SUST-TAC-REC-2024 | 2024-12-18 final recommendations | 否 | 否 |
| UK-Taxonomy | framework | 是 | 否 |
| UM-APAC-COVERAGE | current | 否 | 否 |
| US-CAL-SB253 | edition represented by seed registry entry; historical coverage not established | 否 | 否 |
| US-SEC-CLIMATE | Final rule 2024-03 | 是 | 否 |
| US-SEC-CLIMATE-2024 | edition represented by seed registry entry; historical coverage not established | 是 | 否 |
| US_CA_CAL_ESG_Taxonomy | current | 否 | 否 |
| US_CA_CARB_SB253 | 2024 | 否 | 否 |
| US_CA_SB253 | 2023 | 否 | 否 |
| US_CA_SB261 | 2023 | 否 | 否 |
| US_IL_ESG | 2021 | 否 | 否 |
| US_NJ_ESG | 2023 | 是 | 否 |
| US_NY_LL95 | 2019 | 否 | 否 |
| US_OR_ESG | 2023 | 是 | 否 |
| US_SEC_Climate_Rule | 2024 | 否 | 否 |
| US_SEC_Cybersecurity | 2023 | 否 | 否 |
| US_SEC_Human_Capital | 2020 | 否 | 否 |
| US_SEC_climate | 2024 | 否 | 否 |
| US_SEC_cyber | 2023 | 否 | 否 |
| US_SEC_humancapital | 2020 | 否 | 否 |
| US_WA_ESG | 2024 | 否 | 否 |
| UY_BCU | current | 否 | 否 |
| UY_ESG | current | 否 | 否 |
| UZ-APAC-COVERAGE | current | 否 | 否 |
| Ukraine-ESG | framework | 是 | 否 |
| VC_ECCB | current | 否 | 否 |
| VE_SUDEBAN | current | 否 | 否 |
| VN-APAC-COVERAGE | current | 否 | 否 |
| VN_Circular_96 | 2020 | 否 | 否 |
| VU-APAC-COVERAGE | current | 否 | 否 |
| WF-APAC-COVERAGE | current | 否 | 否 |
| WS-APAC-COVERAGE | current | 否 | 否 |
| ZA-Companies-Act-s51 | Companies Act 2008 s51 | 否 | 否 |
| ZA-GFT | edition represented by seed registry entry; historical coverage not established | 否 | 否 |
| ZA-GFT-2022 | 1st edition 2022 | 否 | 否 |
| ZA-JSE-SDG-2022 | June 2022 | 否 | 否 |

## 本批原始交付（不并入正式表）

- 批次代码复核：通过 4，待审 19，其他 0。
- 批次文本复核：23 条原始记录。

## 全库现状（正式表）

- 正式代码复核：通过 0，待审 23，其他 0。
- 净增量：本批原始通过记录 4 条；在 A7/A8 签署并合并前，正式全库通过净增量记为 0。
- 待审 ID：P01-C4-001, P01-C4-002, P01-C4-003, P01-C5-001, P01-R2-001, P02-C6-001, P02-C6-002, P02-C6-003, P03-C7-001, P03-C7-002, P03-C7-003, P04-ENERGY-001, P04-ENERGY-002, P04-ENERGY-003, P04-ENERGY-004, P04-ENERGY-005, P04-ENERGY-006, P05-SOV-001, P05-SOV-002, P05-SOV-003, P06-PAT-001, P06-PAT-002, P06-PAT-003。
