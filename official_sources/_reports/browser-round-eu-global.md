# Browser / Wayback retrieval round — EU and global standards (2026-12-15)

## Scope
Attempted remote Firefox headless retrieval (Firefox `/usr/bin/firefox`, geckodriver `/snap/bin/geckodriver` present) for EUR-Lex ESRS/NFRD and official global IFRS, CDSB, ICMA, PCAF, SBTi and NGFS pages. Existing archive files were not deleted or overwritten.

## Results

| Target | Method | Result | Evidence / reason |
|---|---|---|---|
| EUR-Lex ESRS CELEX:32023R2772 | Firefox `--headless --dump-dom` | Failed | Process timed out after 30 s; output contained only 72-byte Firefox compositor diagnostic, no HTML/document. No ledger update. |
| IFRS Sustainability Standards Navigator | Firefox headless | Failed | Process exceeded 60 s and was cancelled; no verified document output. |
| CDSB Framework 2019 PDF | Firefox headless | Not run to document due Firefox profile lock after prior timeout | Firefox reported “already running / not responding”; no source file created. |
| CDSB Framework 2019 Wayback snapshot | `curl` to verifiable Wayback replay URL | Failed | Retrieved 4,666-byte ASCII HTML, not a PDF (`file` identifies HTML); rejected and not added to archive. |
| NFRD, ICMA, PCAF, SBTi, NGFS | Browser round | Not completed | Firefox became unresponsive after the first timed-out sessions; no valid downloadable artifact was produced. Existing official links and prior captures remain unchanged. |

## Integrity decision

No new source document passed PDF/HTML validation in this round. Therefore `versions.csv` and `SHA256SUMS.txt` were intentionally **not modified**: adding timeout diagnostics or Wayback error HTML as source material would corrupt the archive. Existing records remain the authoritative status, including already downloaded EUR-Lex HTML/consolidated ESRS, PCAF Part A 2022 and SBTi editions.

## Reproducibility commands

```text
firefox --headless --no-remote --dump-dom https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32023R2772
firefox --headless --no-remote --dump-dom https://www.ifrs.org/issued-standards/ifrs-sustainability-standards-navigator/
curl -L -A 'Mozilla/5.0' https://web.archive.org/web/20240101000000id_/https://www.cdsb.net/sites/default/files/cdsb_framework_2019_v1.2.pdf
```

The Wayback response was retained only as `_reports/browser_attempts/CDSB_wayback.bin` for failure evidence; it is not indexed as a source document.
