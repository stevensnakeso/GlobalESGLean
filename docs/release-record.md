# Release record — evidence snapshots

## P0-01 CI restoration — pending lead push and run

> Closeout entry prepared for the lead to finalize after pushing. Replace placeholders only from the push-triggered run; do not use older CI runs as evidence.

| Evidence | Result |
|---|---|
| Commit SHA | `[NEW_PUSH_SHA]` (baseline `29c31b5`; final commit pending) |
| Workflow run | `[PUSH_RUN_LINK_PENDING]` |
| `build` | **PENDING** — record job link and conclusion from the run for `[NEW_PUSH_SHA]`. |
| `offline-source-validation` | **PENDING** — record job link and conclusion; verify the stats diff, negative test, and axiom audit actually executed (not skipped). |
| Source bindings / exemptions | 94 bindings / 2 exemptions (reconfirm against run logs) |
| Axiom audit | `[AUDITED_DECLARATION_COUNT_PENDING]`; record actual named-declaration audit count and job/log evidence. |
| Manual `online-source-availability` task | **NOT RUN / MANUAL** unless explicitly dispatched; record status and link if dispatched. |
| Source stats | 95 tracked Lean modules; generated report matches generator output; stats diff is one line. |

Do not mark this release validated until both required jobs succeed for the new SHA and the offline job's negative test and axiom audit are confirmed in its logs.

## Accepted code baseline: `8acc130` (CI run 50015782149)

This is the **accepted code commit** tested by the recorded GitHub Actions run. Later commits that only update this release record or CI maintenance are documentation/CI commits, not the code revision attested by run 50015782149. The successful run does not attest to any later commit.

| Evidence | Result |
|---|---|
| Accepted code commit | [`8acc130`](https://github.com/stevensnakeso/GlobalESGLean/commit/8acc130) |
| Workflow run | [Run 50015782149](https://github.com/stevensnakeso/GlobalESGLean/actions/runs/50015782149) |
| `build` | **SUCCESS** — [job log](https://github.com/stevensnakeso/GlobalESGLean/actions/runs/50015782149/job/154176444426); elan available; Lean 4.19.0 installed; full build, demo and business regression passed. |
| `offline-source-validation` | **SUCCESS** — [job log](https://github.com/stevensnakeso/GlobalESGLean/actions/runs/50015782149/job/154176444954); 94/94 bindings, 89 distinct digests; ledger, fixtures, stats-diff, clean build, negative test and axiom audit passed. |
| `online-source-availability` | **NOT EXECUTED (skipped)** — [job](https://github.com/stevensnakeso/GlobalESGLean/actions/runs/50015782149/job/154176447048); it is gated to `workflow_dispatch`. This is not evidence of source availability. |
| Toolchain / utilities recorded for the checkout | Lean 4.19.0 (`leanprover/lean4:v4.19.0`, commit `6caaee842e94`); Python 3.14.4; `pdftotext` 26.01.0. |
| Theorem audit | 15 theorem/audit items; named-declaration audit only. |
| Runtime warning | Both successful jobs emitted Node.js 20 deprecation warnings for actions. A subsequent CI maintenance commit upgrades the actions; it must be independently validated on its own run. |

### Follow-up CI maintenance (not attested by run 50015782149)

The workflow now pins `actions/checkout@v6`, `actions/setup-python@v6`, and `actions/upload-artifact@v6`. These majors use Node.js 24, matching the current runner action runtime and addressing the Node.js 20 deprecation warnings; checkout v6 and upload-artifact v6 require a recent Actions runner (upload-artifact v6 specifies v2.327.1 minimum; GitHub-hosted Ubuntu runners satisfy it). The project uses their standard checkout, Python setup, and artifact upload behavior, preserving `python-version: '3.x'`. See the upstream release notes for [checkout v6](https://github.com/actions/checkout/releases/tag/v6.0.0), [setup-python v6](https://github.com/actions/setup-python/releases/tag/v6.0.0), and [upload-artifact v6](https://github.com/actions/upload-artifact/releases/tag/v6.0.0). The elan installation step still exports `$HOME/.elan/bin` immediately and appends it to `$GITHUB_PATH` for subsequent steps.

Online availability remains manual (`workflow_dispatch`) and non-blocking. It now probes each distinct HTTPS URL in `official_sources/versions.csv`, emits per-source classifications (`host-responded`, `target-document-readable`, `maintenance-page`, `unverified`) and category totals in the job log, and uploads a readable Markdown artifact retained for 30 days. The probe samples at most 64 KiB of each response. “Readable” means a body of an expected text/HTML/PDF content type was received; it does not establish authenticity, completeness, or legal effect. No online probe was run for this follow-up, so there is no link-failure list to report; do not infer sources are available.

**Required closeout:** after push, inspect the run triggered by the new commit (not run 50015782149), confirm both `build` and `offline-source-validation` conclusions and absence of Node.js 20 deprecation warnings, and record the new commit/run/job links here. If `workflow_dispatch` is run, record its run/artifact link, date, and per-source failures/classifications.

### Earlier candidate snapshot (historical, not current acceptance)

The following section was drafted for Task 7 / P2 at baseline `6fda519`. Its unfilled candidate fields are intentionally cleared; it is retained only as a historical snapshot and makes no claims about the accepted baseline above. Do not fill it with data from a later doc-only or CI-maintenance commit.

| Field | Historical candidate status |
|---|---|
| Commit / run | Not recorded in this snapshot. |
| Toolchain | Lean `leanprover/lean4:v4.19.0`; Python `3.14.4`; `pdftotext` `26.01.0` (observed at that time). |
| Build / demo / reference bindings / theorem audit | No candidate-specific results recorded here. |
| Open items | This historical candidate was superseded by the accepted code baseline documented above. |

The earlier commit statistics in this file (including `1ed96cc`, `3ad7019`, and their associated build/source counts) are **historical snapshots**, not evidence for the accepted code identity. They remain for comparison and must not be read as final release identity.

Recorded 2026-12-17 against the remote checkout `/home/user/GlobalESGLean`.

## Historical toolchain and source snapshot

- Lean: `leanprover/lean4:v4.19.0` (`lean-toolchain`); observed `Lean (version 4.19.0, x86_64-unknown-linux-gnu, commit 6caaee842e94, Release)`.
- Lake: observed `5.0.0-6caaee8` (same Lean commit).
- Python: 3.14.4. `pdftotext`: 26.01.0.
- Source snapshot registers: latest generated statistics report states 84 tracked archive PDF/HTML files, 721 deduplicated versions, 93 Lean modules, 25 available text files / 156077 words. These counts do not imply normative coverage. Current file SHA-256 at inspection: `official_sources/SHA256SUMS.txt` `e7707af7aa76af07fe3151ca3d36391255cd14401fb2363a487d063ee32ccadd`; `official_sources/hashes.csv` `dcd104f87e8cb80d3713a713f0c937b7908e83c0fc1d96a0d4490e04d6829e38`; `official_sources/versions.csv` SHA-256 prefix `8f0ce9342a0c`; re-compute exact full digest during lead closeout because concurrent source updates may change it. (as returned by `sha256sum`; recheck at final integration because source registers may change concurrently). The authoritative snapshot marker for each source file is its SHA-256 entry in `official_sources/SHA256SUMS.txt`; group-12 source work may update these while it lands.
- Group-12 source evidence work added/retrieved `JP-MOE-GF_2020.pdf`; registry note records official endpoint and body verification. It is source evidence, not a new formalized clause row.

## Acceptance commands and results

Commands were run in `/home/user/GlobalESGLean`, with `export PATH="$HOME/.elan/bin:$PATH"` so Python subprocesses can find Lake.

| Command | Result |
|---|---|
| `PATH="$HOME/.elan/bin:$PATH" lake build GlobalESGLean global_esg_lean` | **PASS** — build completed successfully (105 targets). |
| `PATH="$HOME/.elan/bin:$PATH" lake exe global_esg_lean` | **PASS** — demo ran; reported India BRSR FY2024 sample, SBTi 49 labels / 14 formalized, TNFD 14 disclosure items, PCAF 7 asset classes. |
| `python3 tools/check_ledger.py` | **PASS** — columns, statuses, dates, keys and present-file hashes validated. |
| `python3 tools/verify_hash_prefixes.py` | **PASS** — 54 Lean SHA-256 prefixes uniquely resolved; 89 full digests verified against local files. |
| `python3 tools/test_negative.py` | **PASS** — test observed expected `decide` failure for intentional `1 = 2` and confirmed specifically that failure. First invocation without PATH failed to spawn `lake`; rerun after PATH export passed. |
| `python3 tools/check_axioms.py` | **PASS** — required theorem manifest resolved; transitive `propext` and `Quot.sound` are allowlisted. This is an audit of named declarations only. |
| `python3 tools/generate_stats.py` | **PASS** — generated statistics as stated above; provisions/checks remain explicitly “not-counted.” |
| `git diff --check` | **PASS** — no whitespace errors in this docs change at check time. |
| `sha256sum official_sources/SHA256SUMS.txt official_sources/hashes.csv official_sources/versions.csv` | **PASS** — observed digest prefixes: `e7707af7aa76`, `dcd104f87e8c`, `8f0ce9342a0c`; recompute the full values at final integration. |

The checks cover the observed integration candidate only. Concurrent P1 edits and final merge can change source manifests/stats; rerun all commands on final merge. At the first status check only docs coverage was modified; later `source-stats.run.log` was observed modified by concurrent work and was not touched by group 14.

## Fixed-sample comparison: SBTi pair classification (B6)

This documents the regression fixture in `GlobalESGLean/Business/Regression.lean` and `GlobalESGLean/Standards/SBTi/Validation.lean`. Identical normalized input shape: use the valid sample near-term target for both `nearTarget` and `longTarget`, with otherwise passing boundary/evidence inputs (`twoNearTargets`).

| Input / criterion | Pre-fix behavior documented by B6 risk | Current result | Reason / source basis |
|---|---|---|---|
| Two near-term targets supplied as a target pair | The B6 defect was that two targets of the same near-term kind could be treated as a qualified pair (no explicit counterexample output preserved; prior outcome is reported from the improvement record, not independently re-run). | `pairQualified (validatePair twoNearTargets) = false` (`by decide`); `validatePair` checks `nearTarget.kind == nearTerm && longTarget.kind == longTerm`. | Corrected validation requires one near-term and one long-term target. B6 is a structural pair check, not a claim that two separate deadlines are derived from source text. Provision basis: SBTi Corporate Net-Zero Standard v1.1 criteria C15–C17 as named in `Validation.lean` provenance; version carry-forward to v1.3.2 is documented interpretation. Exact official source locator must be independently rechecked before treating this as full clause conformity. |

The old outcome is not presented as a separately reproduced binary from a tagged pre-fix worktree, so treat the comparison as regression-history documentation rather than a reproducible before/after run. Current executable result is reproducible from the named fixture.

## Known limits / release caveats

- The matrix covers selected modeled provisions, not a complete census or legal-compliance verdict. Coverage counts are 21 provision/criterion groups manually identified in the matrix; global provision/check annotations do not exist. The matrix estimates at least 30 theorem/decide examples across surveyed primary modules, not an exact whole-repository count. Human clause review evidenced: 0; 21 rows not-reviewed.
- EUR-Lex source captures include head-only captures; do not assume full instruments from those records. MAS entries include maintenance pages rather than verified substantive instruments in some cases.
- `JP-MOE-GF_2020` was just retrieved in group 12 and is not yet incorporated as a substantive modeled source.
- Attestation/evidence inputs and structured IO only route information or request human review; they do not verify source truth. Bounded arithmetic and simplified predicates do not establish complete reporting compliance.
- Chinese-language unique content has not been systematically verified against translations; unverified portions remain unmodeled.
- Labor, human rights, supply-chain due diligence and board-code coverage remain gaps; current available official source text did not support a verified, new provision row for those areas.
- Judicial/enforcement corpus is absent. Applicability, local transposition, amendments, source completeness and interpretation require human review.

## Lead closeout

Append the final merge commit hash and date after integration. Refresh the concurrent source statistics/snapshot hashes, rerun the acceptance command block against the exact final commit, and replace this paragraph with the final reproducible release identity. Do not commit this group-14 change on behalf of the lead.

## Re-verification round — work item 07 (2026-12-17)

This round's per-version/per-provision records and tier-1 history classification are in `official_sources/_reports/provision-verification-records.md`. Classification counts overlap by design: 2/19 tier-1 records have same-ID records identified in the earlier history check (EU-ESRS-2023 and UK-FCA-SDR); all 19 still lack verified historical text and effective-date evidence. This does not establish continuity, supersession, gaps, or legal applicability.

### Outcomes

| Category | Result |
|---|---|
| New this round | Added clause-level verification register for requested SBTi, SEBI BRSR, PCAF, ESRS base/amendment, ADX/UAE, HKEX C2 and GHG Protocol references. PCAF p.116, ESRS E1-6, ADX E8.1 and HK C2 ¶17 have targeted locator evidence; explicit methods and artifact digests are recorded. |
| Closed | No complete source-quality review or legal-effectiveness question was closed. The four locators above close only the narrow “targeted text located” subtask, not interpretation, quality, applicability, or compliance. |
| Pending | SBTi C4/C6/C7; SEBI requested pages; full ESRS amendment effect; ADX E8.2/UAE Resolution 67; HK ¶¶16–18 exact text/provenance; GHG Corporate Ch.4 p.25; GHG Scope 3 Table 5.4/§§5.5, 6–9; historical text and effective evidence for all 19 tier-1 records. Full OCR/page/table/license audit remains open for all. |

### Blocked / unverified external conditions

Preserved blockers: EUR-Lex access restrictions mean official direct comparison/manual capture still needed; prior MAS attempts returned maintenance HTML, not normative text. HKEX “current” local HTML provenance and edition lineage are not authenticated. External legal publication/effective/repeal dates, litigation/status effects, license/reuse permissions, and official-source completeness have not been independently verified. These are unverified external conditions, separate from local extraction and executable checks. Do not infer conformity from a successful download or locator.

### Counts and logs

Stable ledger counts remain in generated `official_sources/_reports/source-stats.md`; they are not execution logs. The independent operational dimensions are 572 link-only, 98 downloaded, **6 targeted text locators** (SBTi C4/C6/C7, India Format pp.22/26–27, PCAF p.116, ESRS, ADX, HK), and 0 fully quality-reviewed sources; additional states are 43 history-not-complete, 6 not-found, and 2 download-failed. Locator counts do not imply independent human interpretation or quality review; provision-by-provision status and digest details are in the register cited above.

Acceptance check run for this item: `python3 tools/check_ledger.py` — PASS. No source files or source manifests were edited, so `sha256sum -c official_sources/SHA256SUMS.txt` was not required by the task.

---


Executed on commit `3ad7019` (Plan 14), per the work-plan acceptance command
block. All checks PASS:

| Check | Result |
|---|---|
| `git rev-parse --short HEAD` | `3ad7019` |
| `lake env lean --version` | Lean 4.19.0 (commit 6caaee842e94) |
| `lake build GlobalESGLean global_esg_lean` | Build completed successfully (105 targets) |
| `.lake/build/bin/global_esg_lean` | OK (16 output lines with scope annotations) |
| `python3 tools/check_ledger.py` | PASS |
| `sha256sum -c official_sources/SHA256SUMS.txt` | all OK |
| `python3 tools/verify_hash_prefixes.py` | PASS (54 prefixes, 89 full digests) |
| `python3 tools/test_negative.py` | PASS (intentional 1=2 failure detected) |
| `python3 tools/check_axioms.py` | PASS (propext + Quot.sound allowlisted) |
| `python3 tools/generate_stats.py` | PASS (84 archive files, 721 versions, 93 Lean modules) |
| `git diff --exit-code -- official_sources/_reports/source-stats.md` | clean |

The final release commit of this improvement round is the commit containing
this record update (HEAD of `main` after it); its parent is `3ad7019`. Source
register hashes and statistics were recomputed after the concurrent P1 edits
settled (`1ed96cc`), so no further refresh is required.

## 资料补全手册第一批（资料登记与试点框架）

- 验收提交：`978088d9dc9775899e390986a612920eb1660424`（main）
- CI：[#12](https://github.com/stevensnakeso/GlobalESGLean/actions/runs/50036476115) —
  [build](https://github.com/stevensnakeso/GlobalESGLean/actions/runs/50036476115/job/154247290586)
  与 [offline-source-validation](https://github.com/stevensnakeso/GlobalESGLean/actions/runs/50036476115/job/154247291353)
  均 success；online-source-availability 按配置跳过（未执行，不计为正文可读证据）。
- 公理审计：19 项指定定理（含本轮恢复的 `qualified_near_coverage_bounded`），
  允许清单仍为 `propext` + `Quot.sound`。
- 覆盖率工具：`check_coverage.py` / `test_coverage.py`（8 组故障样本 + 1 正常基线）/
  `generate_coverage.py`；离线 CI 新增在线模拟测试、覆盖率检查与报告两次生成 cmp + git diff 步骤。
- 分单与盘点：A1 17、A2 19、A3 8（44 个唯一版本键）；A4 五张清单与基线集合一致
  （721/84/95/248）。
- 首批核验结论（2026-12-17 核验报告）：工程检查通过，首批交付部分通过；覆盖率统计、
  试点映射与验收记录的修订见后续提交。报告中的 31.8%/55.6% 等数值不作为资料完备或
  规则实现指标采用。
- 未决：A2 的 19 条历史记录需原文/替代证据；A3 受阻项需人工检索；手动在线任务未执行。

## 第六轮（恢复 CI，交付可复核的原文与 Lean 规则）

- 起点：`fa44dc95158f3efb9734073e89bd262781957ff1`
- 本轮提交：`5e6b1df`（报告修复）、`8c32b70`（A6-1 测试依赖）、`b7764f6`（A9 补充对照 + A7 IFRS）、
  `22f00c4`（正式表补全）、`a664a87`（evaluateC6Full）、`32cf3d8`（A6-2/A6-3）、
  `e5e754b`（批次复核转待审）、`1e1a1df`（A8 断言）、`ac960de`（A7 GHG/FCA）、`64909f3`（签收记录）
- 已核实正文（A7 独立确认）：IFRS S1 2023、IFRS S2 2023、GHG 产品标准 2011、
  FCA PS23/16、ESRS 原版 OJ 2023/2772（共 5 份，在线正文）
- 新增公开入口：evaluateC6Full、disclosureState/evaluateDetailed/missingSlots、
  evaluatePat001/evaluatePat002（PatFacility/PatTargetRecord）
- 自动检查：14 场景中 01/13/14 关闭；附录 C 6 组导入 0 失败；附录 D SBTi/PAT 各 36/36、能源跨年通过
- 待远端核验：推送后核对候选提交的 build 与 offline-source-validation；在线任务如未执行记"未执行"
