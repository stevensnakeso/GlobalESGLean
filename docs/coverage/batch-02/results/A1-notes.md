# A1 follow-up evidence notes (2026-12-18, UTC+8)

Scope: 16 dispatch records from `docs/coverage/batch-02/dispatch/A1.csv`. This check used web_fetch and web_search. A landing page or HTTP success was not treated as normative text. Full access limitations remain explicitly partial/blocked.

| document_id | Evidence/locator | Result |
|---|---|---|
| EU-ESRS | EUR-Lex TXT/?uri=CELEX:32023R2772 returned HTTP 202, no body. | blocked; retry ELI/HTML/PDF |
| GHG-Product-Standard | Official Product Standard page: names Product Life Cycle Accounting and Reporting Standard and links 041613 PDF + E-Reader. | partial; attachment body itself not fetched |
| GHG-Value-Chain-Guidance | Dispatch URL official 404; official Scope 3 Calculation Guidance page resolves to companion material, describes methods for 15 categories and links category documents dated Apr 2013. | partial; cannot establish requested 2014 edition |
| GRI-Industry-Series | Official Sector Program page dates GRI 11 (Oct 2021/Jan 2023 effective), GRI 12 (Mar 2022/Jan 2024), GRI 13 (Jun 2022/Jan 2024), GRI 14 (Feb 2024/Jan 2026). | partial; dynamic catalogue and no complete series bodies |
| IFRS-S1-2023 | Navigator states free access to 2023 Issued Standards HTML/PDF for registered users; logged-out view asks sign-in. | partial; no normative paragraphs visible |
| IFRS-S2-2023 | Same Navigator limitation as S1. | partial; no normative paragraphs visible |
| ISSB-Adoption-Status-2023 | Search result: IFRS Advisory Council Nov 2023 update notes roadmap supporting jurisdictional adoption. | partial; no dated jurisdictional status list verified |
| PCAF-Handbook-History | Official PCAF-hosted Korean translation search excerpt cites PCAF (2020), Global GHG Accounting and Reporting Standard, Version 1.0, Nov 18 2020. | partial; incomplete 2020–23 history |
| SASB-IFRS-Integration-Announcement | IFRS official article URL resolved by search as “IFRS Foundation completes consolidation with Value Reporting Foundation”; dated 1 Aug 2022; indexed excerpt states consolidation. | partial; direct full body not fetched |
| SASB-Industry-Standards-History | IFRS SASB Standards navigator remains current/dynamic; no archived period-specific versions verified. | partial |
| SBTi-FLAG-Guidance | Official PDF at files.sciencebasedtargets.org indexed text includes “ABOUT SBTI”, contents and version history: 0.1 released Sep 28 2022; effective Sep 28 2022–Dec 15 2023. | verified, online only; section/version history locator available in PDF text index; still download/check for independent integrity |
| SBTi-Net-Zero-Updates | Current SBTi corporate net-zero page contains Version 1.3 and Version 2 navigation, but not date-complete change history for 2022–24. | partial |
| SFDR-Review-Proposal-2025 | EUR-Lex official print endpoint search result identifies 52025PC0841 / procedure 2025/0361/COD and proposal subject; full English text/annex not verified. | partial |
| TCFD-Scenario-Analysis-Guidance | Dispatch URL filename says 2020 guidance; target record is 2017 Technical Supplement. No 2017 body evidence retrieved. | blocked |
| TCFD-Transfer-Announcement-2023 | FSB official search result “FSB outlines next steps on climate roadmap…” (12 Jul 2023) states monitoring transfers from TCFD to ISSB in 2024; not proven to be the claimed “phase out” titled record. | partial |
| US-SEC-CLIMATE | SEC target returns HTTP 403 Request Rate Threshold Exceeded notice, not the rule; no litigation/rescission check done. | blocked |

No local normative file was produced. `content_verified=yes` is reserved for SBTi FLAG, where the official PDF's body and version-history text were exposed by the indexed document result. All other rows are marked no; blocked rows are never yes. File `A1.csv` records final URLs, access labels, blockers and next steps per row. Redistribution and SHA-256 remain unknown/not computed; no files downloaded.

CC Safety Net clarification: `rw_exec` tool description explicitly says it executes shell commands on the remote host. Therefore the requested local-machine declaration is inapplicable; no `cc-safety-net rule tool add rw_exec` command was run.
