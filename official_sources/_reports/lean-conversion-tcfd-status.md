# TCFD Status Reports Lean conversion report

Enriched as selective annual monitoring fact sets (not normative formalizations).
Checksums are first 12 hex characters from `official_sources/SHA256SUMS.txt`.

| source path | sha256 (short) | module path | enriched fact categories and counts | notes |
|---|---|---|---|---|
| `official_sources/global/TCFD/history/TCFD_Status_Report_2021.pdf` | `431ba4b72b10` | `GlobalESGLean/Standards/TCFD/StatusReport2021.lean` | Supporters/financial institutions/AUM (3); jurisdiction actions (4); corporate review/reporters (2); consortium members/guides (2); 7 generic metrics | Selective headline facts; source notes carry units, qualifiers and section/page hints. |
| `official_sources/global/TCFD/history/TCFD_Status_Report_2022.pdf` | `eb8d6c9fbd62` | `GlobalESGLean/Standards/TCFD/StatusReport2022.lean` | Supporters/company and other-organization breakdown (3); jurisdiction actions (2); CDP financial institutions/AUM (2); review population/challenge count (2); 7 generic metrics | CDP call figures are distinguished from TCFD supporter counts; source figures are not normalized across populations. |
| `official_sources/global/TCFD/history/TCFD_Status_Report_2023.pdf` | `8eba07919374` | `GlobalESGLean/Standards/TCFD/StatusReport2023.lean` | Supporters (1); jurisdiction progress and denominators (3); corporate analysis population (1); CDP institutions/AUM (2); 6 generic metrics | Company analysis sample and jurisdiction survey counts have distinct denominators; selective headlines only. |
| — | — | `GlobalESGLean/Standards/TCFD/StatusReportSeries.lean` | Shared `MonitoringFact` (label/value/unit/source note), plus existing supporter and jurisdiction structures; arithmetic count comparison helper | Facts remain attestations from source documents, not machine-verified evidence. |

Cross-year examples: supporter headline value increased by 1,360 from 2,600 (2021) to 3,960 (2022), using the report's nominal headline counts; 2023 jurisdiction action survey reports 17/24 versus 14/24 in the prior-year comparison, a difference of 3.

## Validation

Build command: `cd /home/user/GlobalESGLean && PATH="$HOME/.elan/bin:$PATH" lake build GlobalESGLean`.
