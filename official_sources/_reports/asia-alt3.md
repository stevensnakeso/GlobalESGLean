# Asia/Africa blocked documents — alternate retrieval round 3

## ID-OJK-POJK-51-2017 (Indonesia)
- **Method:** Wayback availability API queried for the OJK English PDF URL; response contained `"archived_snapshots": {}` (no snapshot). Searched legal databases and downloaded `https://peraturan.bpk.go.id/Download/120559/SAL%20POJK%2051%20-%20keuangan%20berkelanjutan.pdf`.
- **Result:** HTTP 200, 138,547 bytes; first four bytes `%PDF`; SHA-256 `bc9cd0c6e5639b43721ae23c056537fdf1946045a62e770237e1c711cd510092`.
- **Conclusion:** Downloaded usable government legal-database mirror (non-official mirror; original OJK URL retained in CSV). Effective date is 26 July 2017.

## ZA-JSE-SDG-2022 (South Africa)
- **Method:** Wayback route unavailable. Direct JSE June 2022 path returned HTTP 403 HTML challenge. An alternate official JSE path (`https://www.jse.co.za/sites/default/files/media/documents/JSE%20Sustainability%20Disclosure%20Guidance_1.pdf`) was tried.
- **Result:** HTTP 200, 1,862,481 bytes; first four bytes `%PDF`; SHA-256 `dac92bbefb1032a90f3c59c6f9e31f6e61ce2ac232e63b21a8b38237e0a388f9`.
- **Conclusion:** Downloaded from an alternate official JSE URL; guidance issued June 2022 and voluntary for listed issuers.

## NG-NSE-SDG-2018 (Nigeria)
- **Method:** Wayback availability API queried for old NSE URL; no snapshots. Searched NGX replacement site and found the Sustainability Disclosure Guidelines download page. Direct download URL returned HTTP 504 and an HTML error body (9,063 bytes; magic `<!DO`, not PDF). Old NSE URL is obsolete/redirects to unrelated content.
- **Result:** No valid file saved; download failed.
- **Conclusion:** Manual browser download is recommended from the NGX page `https://ngxgroup.com/ngx-download/sustainability-disclosure-guidelines/`, or request the PDF from NGX/SEC Nigeria. The HTML error page is not treated as a document.
