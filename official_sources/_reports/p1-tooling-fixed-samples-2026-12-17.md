# P1 tooling fixed-sample record — 2026-12-17

Base revision: `bb6fab2948f086cde2e82d698e92a4d14a65f8bb` (working tree changes are uncommitted; no commit was created). The re-verification plan attachment was not present in this checkout, so the record uses the reconstructed reference-binding fixtures requested for this round. No provisions are asserted by these tooling fixtures.

## B — source path binding

| Fixed sample | Old result (global-only verifier) | New result (path-bound verifier) | Rationale | Provision basis |
|---|---|---|---|---|
| Correct reference: `official_sources/building.html` with its own digest | PASS | PASS | Control: a valid digest remains accepted when it belongs to the cited file. | Not a normative provision; synthetic byte fixture verifies path-to-ledger behavior. |
| Two valid unique digests swapped between `building.html` and `pcaf.html` | Incorrect PASS | FAIL | Global uniqueness did not establish that a digest belonged to the cited document; now the path-specific ledger digest set is checked. | Not applicable; synthetic fixture models the documented HK/PCAF cross-source substitution. |
| Same text has multiple ledger versions/rows at the same path and digest | PASS (global lookup) | PASS | Deduplicated matching digest remains valid when multiple rows identify the same path/text; avoids false ambiguity. | Not applicable; ledger identity/hash relationship only. |
| Digest present but source format is unrecognizable (`Provenance: source unknown`) | Incorrect PASS when globally unique | FAIL | Explicit source/provenance labels without a parsable source file may no longer fall back to global uniqueness. | Not applicable; malformed-reference negative fixture. |

Evidence: `python3 tools/test_source_validation.py` passed after the fix. Before the fix, the new swapped-digest assertion failed with `problems == []` (exit 1), showing that the invalid substitution was accepted. The corrected verifier reports `PASS: 66 Lean SHA-256 prefixes uniquely resolve; 89 full digests verified against local files` on the current checkout.

## C — reproducible release hygiene

| Fixed sample | Old result | New result | Rationale | Provision basis |
|---|---|---|---|---|
| Volatile `source-stats.run.log` | Tracked under `official_sources/_reports/`; machine/time/tool output dirtied the source-report tree | Moved to ignored `build-artifacts/source-stats.run.log`; generator now writes there | Keep volatile run metadata out of committed source reports while preserving reproducibility of the fixed statistics report. | Not applicable; build/release artifact hygiene, not normative source content. |
| Python caches | Not explicitly ignored | `tools/__pycache__/` and `.pytest_cache/` ignored | Prevent local interpreter/test byproducts from entering releases. | Not applicable. |

CI references were checked: `.github/workflows/ci.yml` invokes `tools/verify_hash_prefixes.py` and contains no run-log location reference. `tools/generate_stats.py` was updated; README and the conversion manifest now identify the ignored artifact destination. `source-stats.md` remains the fixed, tracked statistics artifact.
