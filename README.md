# GlobalESGLean

A Lean 4 formalization project for ESG (Environmental, Social, and Governance) guidelines across countries and regions worldwide.

## Scope

This repository aims to encode jurisdiction-specific ESG guidelines as machine-checkable definitions, propositions, and proofs while preserving provenance and versioning:

- **Environmental**: emissions, climate targets, resource use, biodiversity, pollution
- **Social**: labor, human rights, inclusion, supply-chain due diligence
- **Governance**: board oversight, controls, disclosure, ethics, risk management
- **Jurisdictions**: national, regional, and international frameworks

The project is intended as a reusable foundation for comparing requirements, detecting logical relationships, and proving consistency properties. It does not provide legal advice.

## Repository layout

```text
GlobalESGLean/
├── GlobalESGLean/        # Lean modules (shared types, GRI 305 demo, India BRSR demos)
├── Main.lean             # console demo executable entry point
├── docs/                 # demo write-ups
├── official_sources/     # versioned official ESG source archive
│   ├── versions.csv      # master per-edition source ledger
│   ├── registry.csv      # seed source registry
│   ├── JURISDICTION_SCOPE_M49.csv # UN M49 countries/areas review inventory
│   ├── SHA256SUMS.txt    # checksums of mirrored source documents
│   ├── COVERAGE_AUDIT_2026-12-15.md # jurisdiction/path coverage audit
│   ├── MANUAL_COLLECTION_CHECKLIST.md # manual-retrieval checklist
│   ├── _fragments/       # collection-time CSV snapshots (historical paths)
│   ├── _reports/         # reports and validation evidence
│   ├── africa/ZA/        # geography / ISO 3166-1 alpha-2 jurisdiction code
│   ├── asia-pacific/HK/  # country or territory sources
│   ├── europe/EU/        # EU supranational instruments
│   ├── north-america/US/Federal/ # federal sources vs subnational sources
│   └── global/GRI/       # international standards body sources
├── lakefile.toml         # Lake package definition
├── lean-toolchain        # Lean version
└── README.md
```

## Getting started

Install Lean 4 and Lake (for example with `elan`), then run:

```bash
lake build
```

## Modeling principles

1. Keep source text and jurisdiction metadata attached to every formalized rule.
2. Separate normative requirements from derived lemmas.
3. Version amendments rather than silently rewriting prior rules.
4. Record interpretation choices and unresolved ambiguity in issue discussions.
5. Add tests and proofs for cross-jurisdiction comparisons only when the source semantics justify them.

## Status

Early-stage scaffold. Initial modules define shared ESG dimensions and a minimal guideline representation; jurisdiction-specific modules will be added incrementally.

## License

Apache-2.0 (planned; add the full license text before publishing substantial contributions).
