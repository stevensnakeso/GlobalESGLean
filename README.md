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
├── GlobalESGLean/        # Lean modules
│   ├── Basic.lean        # shared ESG types and guideline representation
│   ├── GRI305Demo.lean, IndiaBRSR*.lean # early demo modules
│   ├── Sources/          # jurisdiction formalizations
│   │   ├── Africa/ Canada/ China/ EU/ Europe/ HK/ India/
│   │   ├── Indonesia/ Japan/ LatinAmerica/ MiddleEast/
│   │   ├── Singapore/ UN/ US/
│   └── Standards/        # global standards-body formalizations
│       ├── GHGProtocol/ GRI/ PCAF/ SBTi/ TCFD/ TNFD/
├── Main.lean             # console demo executable entry point
├── docs/                 # demo write-ups
├── official_sources/     # versioned official ESG source archive
│   ├── versions.csv      # master per-edition source ledger
│   ├── registry.csv      # seed source registry
│   ├── SHA256SUMS.txt    # checksums of mirrored source documents
│   ├── _reports/         # collection audits and conversion reports
│   │   ├── LEAN_CONVERSION_MANIFEST.md # source → module manifest
│   │   └── lean-conversion-*.md         # per-batch conversion reports
│   ├── africa/ asia-pacific/ europe/ middle-east/
│   ├── north-america/ latin-america/ global/ # geography sources
├── lakefile.toml         # Lake package definition
├── lean-toolchain        # Lean version
└── README.md
```

## Source-to-Lean conversion workflow

Every convertible document in `official_sources/` (PDF/HTML) is converted in a
two-stage pipeline: (1) the document is rendered into readable natural-language
text (`pdftotext` for PDFs, tag-stripping for HTML); (2) the text is formalized
into a Lean module under `GlobalESGLean/Sources/` (jurisdiction) or
`GlobalESGLean/Standards/` (global standards body). Each module carries a
provenance docstring (source path, SHA-256 prefix, issuer, version) and
`decide`-checked illustrative examples. Translation duplicates (zh/ja/fr
mirrors) are cross-referenced rather than re-formalized; head-only HTML
captures are preserved as metadata-only modules. See
`official_sources/_reports/LEAN_CONVERSION_MANIFEST.md` for the full mapping.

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

Active. All 74 mirrored source documents in `official_sources/` (PDF/HTML) have
been converted into 70 Lean modules (66 conversion modules plus 4 early demo
modules), verified with `lake build GlobalESGLean` (Lean 4.19.0). Formalizations
are bounded, selective models of normative content — not exhaustive reproductions
or legal opinions; coverage boundaries are recorded in each module's docstrings
and in `official_sources/_reports/`. Known limitations and planned deepening
(e.g. EUR-Lex full-text retrieval, per-category GHG Scope 3 equations) are
tracked in the conversion reports.

## License

Apache-2.0 (planned; add the full license text before publishing substantial contributions).
