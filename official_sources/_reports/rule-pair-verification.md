# Task 6 — verification of a pair of source rules

**Status: not completed; no cross-source implication or counterexample is asserted.** The present candidate does not establish the required common legal input domain. No synthetic witness is substituted for source-supported overlap.

## Common comparison frame (must precede rule selection)

| Dimension | India BRSR candidate | UAE candidate | Alignment status / evidence needed |
|---|---|---|---|
| Subject | Top 1,000 listed companies by market capitalization, according to the 2021 SEBI circular | Entity/population covered by UAE Cabinet Resolution No. 67 of 2024 as described in ADX guidance | No evidence maps the same entity to both applicability regimes. Establish a shared legally applicable population or authoritative mapping. |
| Period | FY 2022–23 onward mandatory; FY 2021–22 voluntary (SEBI Circular SEBI/HO/CFD/CMD-2/P/CIR/2021/562, §7 p.2) | Annual emissions threshold | Financial-year / annual-period boundary and reporting year correspondence must be established. |
| Units / trigger measure | Market-capitalization rank (ordinal population condition) | ≥500,000 mtCO₂e annually across Scopes 1 and 2 | Not commensurate; rank cannot be equated to an emissions quantity. A common subject does not itself align predicates. |
| Version | SEBI BRSR Circular dated 10 May 2021; registered artifact hash prefix `573d7f29c75b` | ADX ESG Disclosure Guidance (2025) describing UAE Cabinet Resolution No. (67) of 2024; hash prefix `689db635c0a5` | Source editions are identified, but historical/current applicability and operative intervals remain unverified. |
| Applicability evidence | Local PDF text extraction locates §7; top-1,000 condition and voluntary/mandatory years stated | Guidance p.13 describes UAE threshold as MOCCAE reporting trigger, not ADX listing applicability | Need authoritative evidence for the same subject, operative period, and legal force. Guidance description alone is not enough to establish a joint population. |

## Comparable-rule selection

Candidate selected for evaluation: India SEBI BRSR (2021) versus the UAE reporting trigger described by ADX/MOCCAE guidance (2025), previously recorded in `GlobalESGLean/Comparisons/CrossJurisdiction.lean`.

The differences above prevent a valid comparison: Indian applicability is based on listed-company capitalization rank, while the UAE predicate is an emissions quantity for a different reporting regime. Neither source establishes the entity-population intersection or a common domain on which both predicates are legal rules. Therefore the comparable-rule selection remains **not established**. No non-empty common domain is claimed, and no executable counterexample or implication proof is offered.

## Formal status / conditions to resume

Existing Lean declarations classify the triggers as distinct types (`indiaBRSR.trigger = .marketCapitalizationRank`; `uaeMOCCAE.trigger = .annualScope12Emissions`) and prove only that the taxonomy constructors differ. Comments in `CrossJurisdiction.lean` warn this is not a legal equivalence/effect result. A `decide` witness over a hand-built combined record would not close the source-alignment gap.

Resume only when source evidence establishes: (1) a shared legally applicable entity population or explicit authoritative mapping; (2) reporting-period correspondence and boundary convention; (3) comparable trigger semantics and units over that population; (4) applicable editions and effective interval. Then define the source-grounded common input domain, demonstrate it nonempty, select a comparable rule pair, and provide at least one executable counterexample or implication proof. Until then the task remains unchecked.
