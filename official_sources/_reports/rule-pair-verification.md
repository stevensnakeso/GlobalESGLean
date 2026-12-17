# Task 6 — verification of a pair of source rules

**Status: not completed; no cross-source implication/counterexample is asserted.** The available sources support recording the differences, but not a fully aligned common legal input domain with matching reporting periods. This report deliberately does not turn unlike triggers into a purported relationship.

## Candidate selected and source evidence

The most concrete archived candidate is India SEBI BRSR (2021) versus the UAE threshold described by ADX/MOCCAE guidance (2025), already recorded in `GlobalESGLean/Comparisons/CrossJurisdiction.lean`.

* India: `official_sources/asia-pacific/IN/India_SEBI_BRSR_Circular_2021.pdf`, SEBI Circular SEBI/HO/CFD/CMD-2/P/CIR/2021/562 dated 10 May 2021, §7 p.2. The source says BRSR is mandatory for the top 1,000 listed companies by market capitalization from FY 2022–23, and voluntary for FY 2021–22. Local PDF text extraction was checked with `pdftotext -layout`; the circular front matter identifies its date and subject. The registered file hash prefix is `573d7f29c75b` (see `official_sources/hashes.csv`).
* UAE: `official_sources/middle-east/AE/ADX_ESG_Disclosure_Guidance_2025_en.pdf`, guidance's account of UAE Cabinet Resolution No. (67) of 2024, p.13. It describes an annual 500,000 mtCO₂e-or-more threshold across Scopes 1 and 2. Hash prefix `689db635c0a5` (see `official_sources/hashes.csv`). This is described as a MOCCAE reporting trigger, not ADX listing applicability.

The triggers are not commensurate: an Indian listed-company capitalization rank versus an emissions quantity for a UAE reporting regime. Even though the UAE trigger states an annual period and the India circular specifies financial years, neither source establishes an entity-population mapping or common legal jurisdiction/domain for applying both predicates to the same unit of analysis. In particular, numeric equality between a rank and an emissions amount is meaningless. Accordingly, there is no source-supported common input domain to which both rules can be applied as legal predicates. Selecting an arbitrary record with both a rank and emissions figure would only create a synthetic model, not evidence of overlapping applicability.

## Formal status / open conditions

Existing Lean declarations classify the triggers as distinct types (`indiaBRSR.trigger = .marketCapitalizationRank`; `uaeMOCCAE.trigger = .annualScope12Emissions`) and prove only that the taxonomy constructors differ. The comments in `CrossJurisdiction.lean` explicitly warn that this is not a legal equivalence/effect result. That classification is not the required cross-source implication or executable counterexample. A `decide` witness over a hand-built combined record would not close the source-alignment gap.

To resume this task, source evidence must establish (1) a shared legally applicable entity population (or explicit mapping), (2) the reporting-period correspondence and boundary convention, and (3) comparable trigger semantics on that population. Then fix the relevant editions, define the common input domain, prove it nonempty, and test an implication or counterexample over the source predicates. Until those facts are sourced, the task must remain unchecked.

## TNFD semantics check

`GlobalESGLean/Standards/TNFD/LEAP.lean` preserves the requested distinction: `labelsComplete` checks only phase-label coverage, whereas `substantivelyReady` additionally requires the Locate working hypothesis. The user-facing `locatePhaseComplete` delegates to `substantivelyReady`; `canPrepareDisclosures` is expressly a phase-coverage preparation gate, not a substantive-readiness certification. The `labelsWithoutHypothesis` examples show labels complete / substantively not ready, and `decide`-checked examples verify the distinction. No misleading user-facing output was found in this file. The older `scopeCoverageAlignment` compatibility entry in `Comparisons/SemanticComparison.lean` is separately scoped as information-insufficient, and its docstring states the missing period/exemption inputs; it is unrelated to TNFD label coverage.

## Command-safety note

The `rw_exec` tool description states commands run on the remote host. Therefore its shell command was not declared in local CC Safety Net: the requested rule applies only when the shell executes on this machine. No `cc-safety-net` command was run.
