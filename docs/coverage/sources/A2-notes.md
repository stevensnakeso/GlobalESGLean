# A2 历史版本核查证据笔记

核查日：2026-12-17（UTC+8）。输入：docs/coverage/dispatch/A2.csv（19条，均按分单保留）。

本轮审阅可见的本地证据台账为 official_sources/versions.csv 与 official_sources/_reports/history-record-checks.csv。对 A2 的逐项历史链并未由上述台账单独证明；台账中的发布日期、生效声称或文件存在不等于核验原文内容、法律生效日期或终止日期。因此未将任何关系标为 confirmed，也未推断生效区间。未知日期留空。候选版本关系及其证据范围见 relations.csv；candidate 不用于确认有效状态。

逐条均标记 partial，原因是现有依据仅能定位官方来源/台账线索，不能在当前检查中逐一定位原文修订公告、条款段落、替代或废止条文。A2.csv 的 blocker 与 next_action 记录了关闭条件。时间倒置及区间冲突检查：未建立可确认日期对，故无法声称已验证为零；后续须先核对官方原文与更正公告。

安全网声明：rw_exec 工具描述明确说明命令在当前 SSH 连接的远程主机运行；本任务目标亦是远程 /home/user/GlobalESGLean。依用户给出的判定规则，不对本机 rw_exec 声明 cc-safety-net 工具规则，避免将远程执行误报成本机执行。
