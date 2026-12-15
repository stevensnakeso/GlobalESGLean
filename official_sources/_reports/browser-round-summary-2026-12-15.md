# 浏览器补抓轮次汇总（2026-12-15）

本轮启用多智能体，使用远程 Firefox/geckodriver、Wayback replay 和网页访问方式，针对 `MANUAL_COLLECTION_CHECKLIST.md` 中的失败项及部分 live-link-only 项进行尝试。

## 成功抓取

本轮**没有新增通过格式/完整性验证的文件**。因此未修改 `versions.csv` 和 `SHA256SUMS.txt`，避免把错误页或诊断输出当作源文件。

## 失败/未完成

- 日本 MOE 2020：原始/Wayback 文件仍需完整 PDF；此前 5 MiB 截断文件缺 trailer/xref。
- 新加坡 MAS：网页访问返回 `Maintenance`，虽 HTTP 200，但不是规则正文。
- EUR-Lex ESRS：浏览器 headless 超时；PDF endpoint 返回 HTTP 202/空响应。
- IFRS Navigator：浏览器超过 60 秒无可验证输出。
- CDSB 2019：Wayback 返回 4666 字节 ASCII HTML，不是 PDF；已作为失败证据保留，不入库。
- NFRD、ICMA、PCAF、SBTi、NGFS：Firefox 在前序超时后 profile 锁定/无响应，本轮未产生可验证文件。
- 美洲/亚太部分代理：浏览器尝试因远程浏览器会话失败退出，未产生新文件；原有失败原因仍以总账本和区域报告为准。

## 证据

详细记录见：

- `_reports/browser-round-eu-global.md`
- `_reports/browser_attempts/CDSB_wayback.bin`
- `MANUAL_COLLECTION_CHECKLIST.md`
- `versions.csv`

## 完整性决定

本轮没有任何新文件同时满足来源可追溯、内容类型正确、PDF/HTML 可验证和校验记录完整四项条件，故不更新主账本。`rw_exec` 在远程 SSH 主机运行，不在本机运行，因此未添加本机 cc-safety-net 声明。
