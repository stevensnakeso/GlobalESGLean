# India SEBI BRSR Core formalization demo

This demo formalizes a small, intentionally conservative subset of the [SEBI BRSR Core FAQ (2023)](https://www.sebi.gov.in/sebi_data/faqfiles/aug-2023/1691500854553.pdf).

## Computable predicates

`GlobalESGLean/IndiaBRSRDemo.lean` models an assurance engagement for a reporting year and checks:

1. the entity is a listed entity in the selected reporting population;
2. the provider is appointed;
3. the engagement covers BRSR Core;
4. the provider is marked independent;
5. the provider does not sell non-assurance services to the entity/group;
6. no conflict of interest is recorded;
7. scope and methodology are disclosed.

The first six checks operationalize the FAQ's assurance and independence concerns. The seventh is an explicit evidence-completeness guard for this demo, not a claim that it exhausts SEBI's requirements.

## Test results and proofs

- `compliant2024` evaluates to `true`.
- `noncompliant2024` evaluates to `false` because the provider sells non-assurance services.
- `compliant2024_is_compliant` and `noncompliant2024_is_not_compliant` are proved with `by decide`, so Lean's kernel checks the Boolean computation.

With Lean 4/Lake installed:

```bash
lake build
lake env lean Main.lean
```

The console entry point prints both results and the number of human-audit items.

## Human audit boundary

Machine booleans do not establish legal applicability, provider competence, accreditation, substantive independence, group-wide conflicts, KPI source-data quality, calculation boundaries, assurance level, or whether later SEBI amendments change the applicable phase. These are explicitly listed in `humanAuditItems` and require documentary and expert review.
