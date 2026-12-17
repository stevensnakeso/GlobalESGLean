# Source review status register

Statuses are deliberately `not-reviewed` until a human has inspected the source. Update per source/version; a status is not inferred from download success. Allowed statuses: `not-reviewed`, `reviewed-ok`, `review-required`, `blocked`.

| Source/version (relative path or ledger key) | OCR | Missing pages | Table alignment | HTML shell | Reviewer | Notes |
|---|---|---|---|---|---|---|
| ALL sources pending itemized review | not-reviewed | not-reviewed | not-reviewed | not-reviewed | — | Initialize item-level findings as they are assessed; do not interpret absence of a row as passing review. |
