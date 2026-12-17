# Official-source extraction and statistics

Generated deterministically by `python3 tools/generate_stats.py` from Git-tracked inputs.

## Current computed statistics

| Measure | Count | Definition |
|---|---:|---|
| Archive source files | 84 | Tracked PDF/HTML files under `official_sources/`, excluding caches, failed downloads, and reports |
| Available text files | 25 | Tracked TXT/Markdown/HTML files in the same excluded scope |
| Available text words | 156077 | Whitespace-delimited words in available text files |
| Deduplicated versions | 721 | Unique `(document_id, version_or_period)` pairs in tracked `versions.csv` |
| Lean modules | 93 | Tracked `GlobalESGLean/**/*.lean` files |
| Provisions | 未统计 (not-counted) | No explicit repository-wide provision annotation |
| Implemented checks | 未统计 (not-counted) | No explicit repository-wide check annotation |

Archive-material counts include every tracked PDF/HTML artifact, including metadata-only or translation captures. Available-text counts only indicate extractable text files and do not claim normative coverage. PDF OCR is not performed by this script.
