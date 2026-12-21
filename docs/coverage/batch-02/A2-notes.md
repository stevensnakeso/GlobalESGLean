# A2 — 历史与关系核验记录

基线：`74c1603`。范围为 `docs/coverage/batch-02/results/A2.csv` 的 32 条记录（19 条带本地文件），相关历史键和关系以 `official_sources/versions.csv`、`official_sources/_reports/history-record-checks.csv`、`official_sources/SHA256SUMS.txt` 与本批关系表为依据。此次仅据本地存档和既有发行方登记核验；不声称完成所有规范文本的逐条审读或完整法律历史验证。

## 摘要核验

- A2 共 32 条，均保留 `history-not-complete` / `partial` 的既有覆盖判断；有效日期未知不作推断。
- 19 个 `local_file` 均重新计算 SHA-256，并与 `official_sources/SHA256SUMS.txt` 中对应路径逐项比对。摘要结果写在 A2 对应行的 `sha256` 字段；不一致时该字段同时记录实算值与期望值。
- 历史检查 CSV 的第 21–44 条（24 条短行）补齐至 13 列。仅追加空字段；键和前 8 个值逐行不变，缺失的审核/证据字段不推断。

## 五组关系判断

关系仍为候选，不把不同类型材料或仅由登记表声称的日期升格为已证实替代关系：

1. ESRS 原始 OJ 与 2025-01-01 合并文本：保留候选修订边；原始链条/生效区间及登记 ID 不匹配仍待核实。
2. GRI 305 English → GRI 102 Climate Change 2025：保留候选、局部替代（305-1 至 305-5）主张；登记中称 2027-01-01 生效，仍需核对规范文本。不得将译本当成后继标准。
3. GRI 305 English 与 Chinese：关系为平行语言译本，不是替代；沿用登记的 2018-07-01 至 2026-12-31 范围，未独立验证等同性。
4. SEBI 2021 BRSR 格式与 2023 FAQ：仅相关文件关系；FAQ 不是已证明的修订/替代，FAQ 生效日期留空。
5. PCAF：`2022 Part A, 2nd ed.` 作为完整版本字段；目标规范键为 `PCAF-Global-Standard-2022 / 2022`，仅保留别名映射候选，不主张新版本/后继。

关系证据位置、URL、审核状态均留在 `relations.csv` 各行；候选关系不得用作未经核验的条款来源。

## 验证边界与安全网

Python `csv` 解析器已检查 A2、历史检查表和关系表各数据行列数与各自表头一致。未发现 `tools/` 中针对该历史检查表或 A2 表的生成脚本匹配项，故未改动生成逻辑；也未更改 `versions.csv`。

`rw_exec` 工具说明表明命令在已连接的远程 SSH 主机运行（本次为 `user@10.22.63.34`），而非本机 shell。因此按要求没有在本机声明 `rw_exec` 为 CC Safety Net 工具，也没有读取本机 profile 插件源码或运行声明命令。
