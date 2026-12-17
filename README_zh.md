> 中文译本，以英文 `README.md` 为准。

# GlobalESGLean

一个使用 Lean 4 对全球各国家和地区 ESG（环境、社会与治理）指南进行形式化 (formalization) 的项目。

## 范围

本仓库旨在将特定司法辖区的 ESG 指南编码为可由机器检查的定义、命题和证明，同时保留来源出处与版本信息：

- **环境**：排放、气候目标、资源利用、生物多样性、污染
- **社会**：劳工、人权、包容性、供应链尽职调查
- **治理**：董事会监督、控制、披露、伦理、风险管理
- **司法辖区**：国家、区域和国际框架

本项目旨在成为可复用的基础，用于比较要求、发现逻辑关系并证明一致性属性。本项目不提供法律意见。

## 仓库布局

```text
GlobalESGLean/
├── GlobalESGLean/        # Lean 模块
│   ├── Basic.lean        # ESG 共用类型与指南表示
│   ├── GRI305Demo.lean, IndiaBRSR*.lean # 早期演示模块
│   ├── Sources/          # 按司法辖区形式化
│   │   ├── Africa/ Canada/ China/ EU/ Europe/ HK/ India/
│   │   ├── Indonesia/ Japan/ LatinAmerica/ MiddleEast/
│   │   ├── Singapore/ UN/ US/
│   └── Standards/        # 全球标准制定机构的形式化
│       ├── GHGProtocol/ GRI/ PCAF/ SBTi/ TCFD/ TNFD/
├── Main.lean             # 控制台演示可执行程序入口
├── docs/                 # 演示说明文档
├── official_sources/     # 按版本归档的官方 ESG 来源
│   ├── versions.csv      # 按版本/版次维护的主来源台账
│   ├── registry.csv      # 初始来源登记表
│   ├── SHA256SUMS.txt    # 镜像来源文件的校验和
│   ├── _reports/         # 收集审计和转换报告
│   │   ├── LEAN_CONVERSION_MANIFEST.md # 来源 → 模块清单
│   │   └── lean-conversion-*.md         # 分批转换报告
│   ├── africa/ asia-pacific/ europe/ middle-east/
│   ├── north-america/ latin-america/ global/ # 按地理区域组织的来源
├── lakefile.toml         # Lake 包定义
├── lean-toolchain        # Lean 版本
└── README.md
```

## 来源到 Lean 的转换流程

`official_sources/` 中每份可转换的文档（PDF/HTML）都经过两阶段流程：(1) 将文档转换为可读的自然语言文本（PDF 使用 `pdftotext`，HTML 去除标签）；(2) 将文本形式化为 `GlobalESGLean/Sources/`（司法辖区）或 `GlobalESGLean/Standards/`（全球标准制定机构）下的 Lean 模块。每个模块都带有来源出处文档注释（来源路径、SHA-256 前缀、发布方、版本），以及经 `decide` 判定程序检查的说明性示例。翻译重复版本（zh/ja/fr 镜像）会互相引用，而不重复形式化；仅含页面头部的 HTML 抓取会作为仅含元数据的模块保留。完整映射见 `official_sources/_reports/LEAN_CONVERSION_MANIFEST.md`。

## 开始使用

安装 Lean 4.19 和 Lake（例如使用 `elan`）。默认的 `lake build` 目标保证可执行目标会被构建，但不保证每个库模块都已构建。若要显式验证库并运行控制台演示：

```bash
PATH="$HOME/.elan/bin:$PATH" lake build GlobalESGLean global_esg_lean
.lake/build/bin/global_esg_lean
```

仅构建默认可执行目标：

```bash
PATH="$HOME/.elan/bin:$PATH" lake build
```

## 建模原则

1. 将来源文本和司法辖区元数据附加到每条形式化规则。
2. 将规范性要求与派生引理分开。
3. 对修订版进行版本化，而不是静默改写既有规则。
4. 在议题讨论中记录解释选择和未解决的歧义。
5. 只有当来源语义足以支持跨司法辖区比较时，才为其添加测试和证明。

## 状态

当前仓库清点（来源或映射变更时应重新计算）：

| 指标 | 当前数量 | 定义 |
|---|---:|---|
| 官方来源文档 | 74 | 转换清单覆盖的镜像 PDF/HTML 文档（含重复项/占位文件；范围见清单）；生成统计报告另计 84 个归档 PDF/HTML 文件，口径不同 |
| Lean 模块 | 95 | Git 跟踪的 `GlobalESGLean/` 下全部 `.lean` 文件；见[生成统计报告](official_sources/_reports/source-stats.md) |
| 条款 | 未统计 | 尚无明确的全仓库条款注释 |
| 已实现检查 | 未统计 | 尚无明确的全仓库检查注释 |
| 人工验证项 | 未统计 | 需要明确验证注释；不能从构建成功推断 |

仓库提供来源台账、哈希前缀和来源有效性校验、公理审计、负向测试及 CI。可运行的验证工具包括 `tools/check_ledger.py`、`tools/verify_hash_prefixes.py`、`tools/test_source_validation.py`、`tools/check_axioms.py` 和 `tools/test_negative.py`；CI 工作流也执行项目验证。条款、已实现检查和人工验证在显式注释尚未建立前均保持未统计。

这些数量描述的是仓库工件，而非法律框架覆盖程度。形式化内容是规范性内容的有界整数模型 (bounded integer model)，经过选择且受范围限制，并非穷尽式复现或法律意见。本项目不作全面覆盖的笼统声明。当前来源到模块的索引及分批证据见 `official_sources/_reports/LEAN_CONVERSION_MANIFEST.md`。

## 许可证

Apache-2.0 — 参见 [LICENSE](LICENSE)。
