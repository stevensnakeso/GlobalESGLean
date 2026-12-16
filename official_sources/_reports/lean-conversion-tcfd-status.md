# TCFD Status Reports Lean conversion report

Generated during the lead-led fix pass (the assigned subagent crashed repeatedly;
the lead completed this batch directly). Checksums are the first 12 hex characters from
`official_sources/SHA256SUMS.txt`.

These are annual monitoring documents (not new normative instruments), modeled as a
versioned series sharing the structures in `StatusReportSeries.lean`, per the project
principle "version amendments rather than silently rewriting prior rules".

| source path | sha256 (short) | module path | what was formalized | notes |
|---|---|---|---|---|
| `official_sources/global/TCFD/history/TCFD_Status_Report_2021.pdf` | `431ba4b72b10` | `GlobalESGLean/Standards/TCFD/StatusReport2021.lean` | Fourth annual report (Oct 2021): 2,600+ endorsing organizations (+70% yoy), 12 governments/central banks, 1,600-company review with ~200 TCFD-aligned reporters, Japan TCFD Consortium 350 companies | Monitoring facts as stated in the source. |
| `official_sources/global/TCFD/history/TCFD_Status_Report_2022.pdf` | `eb8d6c9fbd62` | `GlobalESGLean/Standards/TCFD/StatusReport2022.lean` | Fifth annual report: CDP figure of 680+ financial institutions (US$130+ trillion AUM) calling on ~10,400 companies; 1,651-company review population; 226 companies' challenges | Monitoring facts as stated in the source. |
| `official_sources/global/TCFD/history/TCFD_Status_Report_2023.pdf` | `8eba07919374` | `GlobalESGLean/Standards/TCFD/StatusReport2023.lean` | FSB Progress Report (12 Oct 2023): ~4,800 supporting companies/organisations; 20 jurisdictions with additional actions; 17 of 24 jurisdictions reporting actions (prior year 14); mandatory-approach counts | Monitoring facts as stated in the source. |
| — | — | `GlobalESGLean/Standards/TCFD/StatusReportSeries.lean` | Shared series structures (`SupporterPopulation`, `JurisdictionFact`, `StatusReport`) and the series year list | Infrastructure module for the three reports. |

## Validation

- `cd /home/user/GlobalESGLean && PATH="$HOME/.elan/bin:$PATH" lake build GlobalESGLean` completed successfully (exit 0).
- Lean toolchain: leanprover/lean4:v4.19.0 (Lake 5.0.0-6caaee8).