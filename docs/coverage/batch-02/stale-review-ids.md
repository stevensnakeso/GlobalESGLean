# A9 stale review IDs — pending A7/A8 re-review

`tools/check_coverage.py` compares each passing review's `result_commit` with current `HEAD` only over `GlobalESGLean/`. These rows point to `ff3767fa61124b97783984365d4f3c8bb6ddca9d`, whose Lean source tree differs from current HEAD; they therefore fail closed until independently re-reviewed and updated with the actual result commit/material binding.

| Review table | Requirement ID |
|---|---|
| text | P01-C4-001 |
| text | P01-C4-002 |
| text | P01-C4-003 |
| text | P01-R2-001 |
| text | P01-C5-001 |
| text | P02-C6-001 |
| text | P02-C6-002 |
| text | P03-C7-001 |
| text | P03-C7-002 |
| text | P03-C7-003 |
| text | P05-SOV-001 |
| text | P05-SOV-002 |
| text | P05-SOV-003 |
| code | P01-C4-001 |
| code | P01-C4-002 |
| code | P01-C4-003 |
| code | P01-R2-001 |
| code | P01-C5-001 |
| code | P02-C6-001 |
| code | P02-C6-002 |
| code | P03-C7-001 |
| code | P03-C7-002 |
| code | P03-C7-003 |
| code | P05-SOV-001 |
| code | P05-SOV-002 |
| code | P05-SOV-003 |

Total: 26 review rows (13 IDs in each independent review table). This is an expected pending A7/A8 re-review state, not a checker regression.
