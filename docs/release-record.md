# Release record — final group 14 integration candidate

## Candidate release record (Task 7 / P2; baseline `6fda519`)

This is the release-evidence structure for the candidate under review. The final merge commit and remote run URL are intentionally left for the lead to fill after the remaining round commits and push; no claim of final release is made here.

| Field | Candidate value / evidence |
|---|---|
| Commit | **to be filled by lead** (comparison baseline: `6fda519`; current checkout was inspected at baseline before this documentation update) |
| Toolchain | Lean `leanprover/lean4:v4.19.0` (Lean commit `6caaee842e94`); Lake `5.0.0-6caaee8`; Python `3.14.4`; `pdftotext` `26.01.0` |
| Build result | **to be rerun by lead on final candidate**: `PATH="$HOME/.elan/bin:$PATH" lake build GlobalESGLean global_esg_lean`; prior baseline result PASS (105 targets), but this record does not transfer that result to later edits |
| Demo / remote run | **remote run link to be filled by lead after push**; prior local executable result is not a remote-run attestation |
| Reference bindings | **94** (candidate planning count; rerun the repository binding check at closeout) |
| Theorem audit | **15** theorem/audit items (rerun `python3 tools/check_axioms.py`; named-declaration audit only) |
| Open items | Final hash/date and pushed run URL; rerun build/demo/ledger/hash/negative/axiom/stats checks; complete source-quality and legal-effectiveness review; resolve all pending provision and tier-1 history evidence listed below. |

The earlier commit statistics in this file (including `1ed96cc`, `3ad7019`, and their associated build/source counts) are **historical snapshots**, not evidence for this candidate. They remain for comparison and must not be read as the final release identity. The lead should append the final commit hash and exact command outputs once the candidate is pushed.

Recorded 2026-12-17 against the remote checkout `/home/user/GlobalESGLean`. The checkout was on `main`; `git log --oneline -10` showed the following newest-first chain (P1/group 12 source-evidence work may still be landing concurrently):

```text
1ed96cc Stats refresh after P1 commits: 84 archive files, 93 Lean modules
27d5a7c Plan 12: source evidence retries, registers and validation enforcement
2a0a1fe Plan 13 (+07 follow-up): period selectors call actual rules; cross-region pair
98e4771 Plan 11: public imports and documentation examples
5b06b6a Plan 10: expanded axiom audit with theorem manifest
3c32ca3 Plan 09: combined SBTi validation entry + 49-label classification (B6)
7642fb0 Plan 08: India BRSR structured intake-to-verdict flow (B5)
ff84797 Plan 07 (risk B4): review records vs applicability status
1b5cb08 Plan 04+05 (risks B2/B3): PCAF denominator wiring; zero-denominator entries closed
e31c0a4 Plan 03 (risk B1): unified comparison fields; equivalence vs field-consistency
```

`1ed96cc` is the latest commit observed, not the final release merge. The lead must append the final merge/commit hash and rerun the documented checks against the merged tree. The coverage matrix is modified by group 14 and is intentionally uncommitted.

## Toolchain and source snapshot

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
