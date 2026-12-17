# A3 异常来源恢复记录 (2026-12-17 UTC+8)

本次检查依据官方来源检索与可用页面正文；下载失败复核数据参照 `official_sources/_reports/download-failures-review.md`。MAS 两个捕获均为 HTTP 200 的 Maintenance 页面，不能作为规范文本；两项均保留 download-failed。UK GOV.UK 页面正文已验证标题、2025-07-15 更新日期及不采用 taxonomy 的决定。其余 not-found 记录只有部分官方佐证或候选身份不匹配，未发现可验证为原主张同一文件/版本的正文，状态保持 not-found。

CSV 交接注意：尝试将证据写入 A3.csv 时，手工 CSV 中带逗号的字段导致列错位；随后规范化尝试仍未完成字段级校验。请接手人先重建/校验 A3.csv（应为 19 列，8 条记录），不要将当前文件视为可交付。已确认的主要官方来源：
- UK outcome: https://www.gov.uk/government/consultations/uk-green-taxonomy/outcome/uk-green-taxonomy-consultation-response
- Sweden Riksdag proposition: https://www.riksdagen.se/sv/dokument-och-lagar/dokument/proposition/uppskjutet-krav-pa-att-hallbarhetsrapportera-for_hd0321/html/
- Oregon OLIS SB543: https://olis.oregonlegislature.gov/liz/2023R1/Measures/Overview/SB543?pubDate=2023-04-27-12-47
- SGX official 2024 release search evidence: https://links.sgx.com/FileOpen/Joint%20Media%20Release%20ACRA-SGX%20RegCo%20on%20Mandatory%20Climate-related%20Disclosure_FINAL.ashx?App=Announcement&FileID=790226

发现：CSV 格式写入为 19 列表头，但数据逗号字段在首轮造成错列；之后重写脚本因 UK 行列数异常而在打开输出文件前失败。当前 A3.csv仍是错列状态，需修复后方可声称交付成功。