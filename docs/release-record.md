# Release record

## First engineering/research-extension record — 2026-12-17

- Project: GlobalESGLean
- Branch at inspection: `improve/2026-12-17`
- Base commit observed: `c9b3029422a9a83dec2d2d9c30f9c26c3b7799ea` (the release commit is assigned by the lead after integration)
- Lean toolchain declaration: `leanprover/lean4:v4.19.0` (`lean-toolchain`); runtime build still to be recorded from the release environment.
- Source snapshot: existing `official_sources/` ledger/checksums and audit dated 2026-12-15; source archive measured 288M at this inspection. No source document altered by this extension.
- Coverage change: adds unified and per-domain import entry points; documents selected current E/S/G/jurisdiction coverage and gaps. Adds a transport-level typed I/O schema (not a substantive compliance rule).
- Behavior change: structured request completeness/version gate, explicit missing-value state, evidence reference and human todo response. Existing demos remain unchanged; the gate does not compute substantive compliance.
- Verification state: record final integrated build result and any unresolved failures before tagging/publishing.

## Fixed-sample old/new rule comparison procedure

For every release, freeze a small version-controlled sample set containing positive, negative, boundary, missing, and source-version-change cases. Keep input facts, units, applicable period, evidence locator, and expected old-version result. Run old and new rule implementations against identical normalized inputs; do not normalize away changes in rounding or missing-value handling. Compare per sample:

| sample ID | old rule/version + result | new rule/version + result | changed? | reason/provision | human disposition |
|---|---|---|---|---|---|
| `sample-...` | | | | | |

A changed conclusion must be explained by (a) source text/version, (b) corrected interpretation, (c) implementation bug fix, or (d) changed/invalid input. Record the exact clause and provide a minimal counterexample. If a source revision is editorial only, verify unchanged behavior using fixed samples rather than assuming equivalence. If results differ because of data/unit changes, classify separately from rule change. Archive commands, Lean version, input fixture checksums, and machine-readable diff with the release record.

## Reusable next-release template

- Release tag/date:
- Lean version / toolchain:
- Commit:
- Source snapshot ID, ledger date, checksums:
- Coverage added/removed/changed by ESG dimension and jurisdiction:
- Rule behavior changes and reasons:
- Fixed-sample fixture/version, command, old-vs-new results:
- Source/text review and Lean/code review status:
- Known limitations and human follow-up:
