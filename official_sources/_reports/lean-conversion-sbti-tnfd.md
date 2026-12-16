# SBTi / TNFD / TCFD-recommendations Lean conversion report

Generated during the lead-led fix pass (the original batch subagents crashed repeatedly;
the lead completed this batch directly). Checksums are the first 12 hex characters from
`official_sources/SHA256SUMS.txt`.

| source path | sha256 (short) | module path | what was formalized | notes |
|---|---|---|---|---|
| `official_sources/global/SBTi/SBTi_Corporate_Net_Zero_Standard_v1.1_2023.pdf` | `42a29a967c1b` | `GlobalESGLean/Standards/SBTi/NetZeroV1_1.lean` | Near-term/long-term target structures; complete Section 7 criteria matrix C1–C37 and recommendations R1–R12 with coverage statuses (14 formalized, 11 qualitativeAttested, 11 conditional, 13 outOfScope); key predicates include scope coverage, exclusions, target windows, ambition and neutralization; illustrative samples with `decide`-checked examples | Selective model of criteria C1–C37; not a complete reproduction. |
| `official_sources/global/SBTi/SBTi_Corporate_Net_Zero_Standard_v1.3.2_2026.pdf` | `883b048989ff` | `GlobalESGLean/Standards/SBTi/NetZeroV1_3_2.lean` | Version chain 1.0 → 1.1 → 1.3.1 → 1.3.2 as recorded in the source; v1.3.1/v1.3.2 are non-substantive revisions per the source's own version history, so v1.1 criteria are carried forward | Version-tagged metadata module cross-referencing `NetZeroV1_1.lean`. |
| `official_sources/global/TNFD/history/TNFD_Recommendations_v1_2023.pdf` | `669ad368f842` | `GlobalESGLean/Standards/TNFD/Recommendations.lean` | Four core disclosure categories (governance, strategy, risk & resilience management, metrics & targets); all 14 Figure 20 recommended disclosure items instantiated with source identifiers and English renderings; `decide`-checked item count, category coverage and identifier uniqueness; TCFD-extension relationship documented | Mirrored PDF is the Chinese edition (Sept 2023); descriptions are English renderings. The 14 cross-industry items are distributed 3 governance, 4 strategy, 4 risk & impact management and 3 metrics & targets. |
| `official_sources/global/TNFD/history/TNFD_LEAP_Guidance_v2_2023.pdf` | `19097f8ce671` | `GlobalESGLean/Standards/TNFD/LEAP.lean` | LEAP phase enum (Locate/Evaluate/Assess/Prepare), canonical order, phase-gating logic (`earlierPhases`, `phaseGateSatisfied`), working-hypothesis and assessment-completion predicates; `decide`-checked examples | Large source (~143k words); phase structure modeled, not every step. Filename says 2023 but the document cover states "Version 2.0 — October 2026"; recorded as a provenance note in the module. |
| `official_sources/global/TCFD/history/TCFD_Final_Recommendations_2017.pdf` | `6db0ec106229` | `GlobalESGLean/Standards/TCFD/Recommendations2017.lean`; `GlobalESGLean/Standards/GRI/DisclosureMapping.lean` | Four pillars and all 11 Figure 4 recommended disclosures; mapping inventory records subject comparators with GRI 102 topics where supported and leaves enterprise-risk integration unmapped. | Figure 4 includes a risk-management-c item (“integration into overall risk management”) omitted from the prior abbreviated list; mapping is comparative, not equivalence. |

## Validation

- `cd /home/user/GlobalESGLean && PATH="$HOME/.elan/bin:$PATH" lake build GlobalESGLean` completed successfully (exit 0; 72/72 modules, incl. the full repository).
- Lean toolchain: leanprover/lean4:v4.19.0 (Lake 5.0.0-6caaee8).

## Notes and limitations

- Formalizations are bounded, illustrative interpretations, not exhaustive reproductions or legal opinions; interpretation choices are recorded in module docstrings.
- The TNFD Recommendations mirror is the Chinese edition; the TCFD Status Reports (separate batch) are monitoring documents.