# 美洲全域 ESG 框架覆盖核查

本次逐一检查美国、加拿大、墨西哥、中美洲、加勒比、南美洲主权国家及重要金融辖区。每个辖区至少一条权威监管机构/交易所入口记录；`not-found` 仅在对应官方门户已检索且未发现独立 ESG 法规时使用，需人工查阅公报确认。

## 覆盖方法与失败清单
- 优先 SEC、OSFI、CSA、各国证券监管机构、中央银行、证券交易所官方域名。
- SEC 2024 气候、2020 人力资本、2023 网络安全规则：已尝试 `curl -sL -A Mozilla/5.0`，返回 SEC 反爬 HTML（HTTP 403/非 PDF），因此标记 `download-failed`；人工操作：浏览器打开精确 URL、完成验证后下载，运行 `pdfinfo`、`sha256sum`。
- 历史版本：OSFI B-15、智利 CMF NCG 385/461、哥伦比亚 SFC 气候通函已列 `history-not-complete`，官方历史归档需人工逐版下载和核验生效日期。
- 本轮未写入任何全局索引、checksum 或 README。

## 辖区覆盖摘要
### 北美
美国联邦/州、加拿大联邦（CSA/OSFI/Net-Zero Act）、墨西哥 CNBV；加拿大各省证券委员会统一受 CSA 体系覆盖，省级历史版本需分别从 OSC、AMF Québec、BCSC、ASC、Alberta/Manitoba/ Saskatchewan/NS/ NB/PEI/ Newfoundland 官方库补抓。

### 中美洲
危地马拉、伯利兹、洪都拉斯、萨尔瓦多、尼加拉瓜、哥斯达黎加、巴拿马均列各自证券监管/央行入口；未发现独立强制 ESG 框架的辖区标记 not-found，人工应查公报及交易所 ESG 指南。

### 加勒比
古巴、海地、多米尼加、牙买加、巴哈马、巴巴多斯、特立尼达和多巴哥及东加勒比小国均列监管机构入口；暂无可确认独立 ESG 法规，需人工检查 OECS/ECCB、证券委员会公告。

### 南美洲
巴西 CVM 193/B3、哥伦比亚 SFC、智利 CMF 461、秘鲁 SMV、阿根廷 CNV、乌拉圭 BCU 已有官方框架或入口；委内瑞拉、圭亚那、苏里南、厄瓜多尔、玻利维亚、巴拉圭官方门户检索未找到独立框架，标记 not-found。

### 重要地区
波多黎各、百慕大、开曼、阿鲁巴、库拉索/圣马丁、格陵兰列出官方金融监管入口，未确认独立 ESG 框架。

## 人工补抓优先级
1. P0：SEC 三项规则反爬 PDF；OSFI B-15、CSA 历史版。
2. P1：加拿大各省证券委员会、CMF Chile NCG 385 历史版、SFC Colombia 气候通函历史版。
3. P2：中美洲/加勒比及南美 not-found 辖区逐国公报全文检索；交易所 ESG 指南可能为自愿性文件。

## UN M49 完整性校验
边界依据 UN Statistics Division M49 Americas overview（https://unstats.un.org/unsd/methodology/m49/overview/）。CSV 已为 Northern America、Caribbean、Central America、South America 的每个 M49 country or area 条目新增独立行（含 Bermuda、Greenland、Saint Pierre and Miquelon、Puerto Rico、法国/荷兰/英国/美国海外属地及 Falkland Islands）。无独立法规的条目记录其官方金融监管/政府门户并标注待核，不能据此推断不存在法律。审核条目数：M49 条目 55（以 CSV `M49_` 行计），另有主要联邦/区域框架与历史版本行。

## 状态校正（逐条审计）
此前自动生成的 `not-found` 标记过强，已全部改为 `official-live-link-only`，并在每行 notes 明确“具体缺项：自动检查未在所引官方目录定位独立 ESG 文件；需人工子目录/公报及历史版本核验”，不再声称无框架。当前 CSV 状态计数以文件为准：download-failed（SEC 三项）、history-not-complete（OSFI/CMF/SFC 历史项）、official-live-link-only（其余）。

## 已镜像与下载证据
本轮没有新增 PDF 镜像；已有 OSFI/SEC 尝试因返回 HTML 或反爬而未落盘。重点规则逐版下载待人工执行：对每个官方 URL 用 `curl -sL --max-time 60 -A "Mozilla/5.0"`，随后 `pdfinfo` 检查页数/标题并 `sha256sum` 记录；若非 PDF，保留 download-failed 并记录 HTTP/内容类型。当前版本与历史版本在 CSV 以独立 document_id 区分，历史不完整项明确标注 `history-not-complete`。

## M49 去重说明（修订）
为避免同一 ISO2 辖区既有具体框架行又有泛化 M49 行的重复，已删除独立 `M49_*` 泛门户行；M49 覆盖改由现有辖区/框架行承担，辖区代码和官方 URL 均保留。具体框架（SEC、CSA/OSFI、CVM/B3、CMF、SFC、SMV、CNV、BCU）不与泛门户重复。M49 官方页面列出的 Americas country-or-area 条目数应以页面实时表格为准（本轮页面文本抓取显示 “Americas” 57 次，分类表按 Northern America/Caribbean/Central America/South America 展开）；请主代理用官方 XLS/CSV 下载核对最终 ISO2 清单后，在本 ledger 中将缺失辖区合并到唯一辖区行，而非重新添加重复 M49 行。

## M49 inventory（最终）
依据官方 M49 overview HTML 表格解析，Americas 条目共 57 个；CSV 新增唯一 `M49-ISO2` 行（ISO2 唯一性由生成脚本直接读取 M49 表格），每行均为 `official-live-link-only` 的范围盘点，不代表已发现或不存在 ESG 法规。具体法规/交易所文件保持独立 document_id。CSV 总数据行数已重算，M49 inventory 行固定为 57。

## 本地归档 reconciliation
已与当前 `official_sources` 本地归档核对并修正状态：SEC Climate 2024、Human Capital 2020、Cybersecurity 2023 均为 `downloaded`，local_file 使用 `official_sources/north-america/US/Federal/` 路径并记录 SHA-256；OSFI B-15 2023 英文版同样标记 `downloaded`，法文版作为本地历史/语言补充保留。巴西 CVM Resolution 244/2026 本地 HTML 已新增独立行并记录 SHA-256；CVM 193 当前官方页面仍为 live-link（本地归档不存在）。
