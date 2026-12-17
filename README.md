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

Install Lean 4.19 and Lake (for example with `elan`). The default `lake build` target guarantees the executable target, but does not guarantee every library module is built. For explicit library verification and the console demo:

```bash
PATH="$HOME/.elan/bin:$PATH" lake build GlobalESGLean
global_esg_lean
```

For the default executable target only:

```bash
PATH="$HOME/.elan/bin:$PATH" lake build
```

## Modeling principles

1. Keep source text and jurisdiction metadata attached to every formalized rule.
2. Separate normative requirements from derived lemmas.
3. Version amendments rather than silently rewriting prior rules.
4. Record interpretation choices and unresolved ambiguity in issue discussions.
5. Add tests and proofs for cross-jurisdiction comparisons only when the source semantics justify them.

## Status

Current repository inventory (recompute when sources or mappings change):

| Measure | Current count | Definition |
|---|---:|---|
| Raw source files | 83 | PDF/HTML files under `official_sources/`, excluding top-level underscore auxiliary directories; includes metadata/head-only captures and non-normative material |
| Deduplicated versions | Not reported | Requires a canonical grouping across translations, duplicate URLs and ledger aliases; do not infer from row count |
| Lean modules | 78 | `*.lean` files under `GlobalESGLean/` |
| Provisions | Not centrally tallied | Provision counts need a consistently defined extraction/mapping; not inferred from file/module counts |
| Implemented checks | Not centrally tallied | No repository-wide auditable counter; examples and propositions are not equivalent to provisions |
| Human-verified items | Not centrally tallied | Requires explicit verification annotations; not inferred from build success |

These counts describe repository artifacts, not legal-framework coverage. The formalizations are bounded, selective models of normative content, not exhaustive reproductions or legal opinions. No blanket full-coverage claim is made. See `official_sources/_reports/LEAN_CONVERSION_MANIFEST.md` for the current source-to-module index and dated batch evidence.

## License

Apache-2.0 — see [LICENSE](LICENSE).
