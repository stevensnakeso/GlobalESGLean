# EUR-Lex blocked entries — round 2

Browser-assisted capture used Firefox headless through geckodriver (WebDriver). For successful items, HTML legal-content pages were navigated and page source saved. Remote direct HTTP fallback was checked and returned HTTP 202 with a zero-byte body. Browser-assisted PDF download (`pdfjs.disabled`) was attempted for the two remaining blocked entries but Firefox sessions timed out before a usable response; Windows-host `web_fetch` was not used.

## EU-ESRS — Consolidated version 2025-01-01
- Source: https://eur-lex.europa.eu/legal-content/EN/TXT/PDF/?uri=CELEX:02023R2772-20250101
- Method/result: Firefox headless WebDriver browser attempt failed; remote HTTP fallback returned status 202 and zero bytes.
- Reason: Consolidated version: browser navigation attempted; geckodriver/Firefox sessions repeatedly timed out or were terminated. Remote HTTP fetch returned 202 with zero bytes.

## NFRD — 2014/95/EU
- Source: https://eur-lex.europa.eu/eli/dir/2014/95/oj
- Method/result: Firefox headless WebDriver navigation and `/source` capture succeeded; HTML file saved (91089 bytes).
- Validation: non-empty HTML; SHA-256 `a362b3849e6d243be874edce9c59c7c25c2df92797d2aaebf4edb35d15665551`.
- File: `europe/EU/NFRD-2014-95-EU.html`

## CSRD — 2022/2464
- Source: https://eur-lex.europa.eu/eli/dir/2022/2464/oj
- Method/result: Firefox headless WebDriver navigation and `/source` capture succeeded; HTML file saved (107591 bytes).
- Validation: non-empty HTML; SHA-256 `f5c60b39543ad2fe320c0a7b42cc02a18c0d145b9d55fd4ba3d9b4aa231088ce`.
- File: `europe/EU/CSRD-2022-2464.html`

## ESRS — EU 2023/2772
- Source: https://eur-lex.europa.eu/eli/reg_del/2023/2772/oj
- Method/result: Firefox headless WebDriver navigation and `/source` capture succeeded; HTML file saved (93087 bytes).
- Validation: non-empty HTML; SHA-256 `af5f58ef64de72b7d0a289faec9992ee07f5d4dcd220aa20a84f72c5af0b8d73`.
- File: `europe/EU/ESRS-2023-2772.html`

## ESRS-amendment — EU 2025/1416
- Source: https://eur-lex.europa.eu/eli/reg_del/2025/1416/oj
- Method/result: Firefox headless WebDriver browser attempt failed; remote HTTP fallback returned status 202 and zero bytes.
- Reason: 2025/1416: browser attempts against OJ:L_202501416 timed out/Firefox session failed; remote HTTP fetch returned 202 with zero bytes.

## EU-Taxonomy — EU 2020/852
- Source: https://eur-lex.europa.eu/eli/reg/2020/852/oj
- Method/result: Firefox headless WebDriver navigation and `/source` capture succeeded; HTML file saved (108274 bytes).
- Validation: non-empty HTML; SHA-256 `58f420ad719195404869cb711f6973170d7cee397fc2e13188d2fe28d779c325`.
- File: `europe/EU/EU-Taxonomy-2020-852.html`

## Climate-Delegated — EU 2021/2139
- Source: https://eur-lex.europa.eu/eli/reg_del/2021/2139/oj
- Method/result: Firefox headless WebDriver navigation and `/source` capture succeeded; HTML file saved (108473 bytes).
- Validation: non-empty HTML; SHA-256 `9cccf69662cab2ac45bf7624bb519caee206cbbc89f2d6d1cdc2bd2cb064ec42`.
- File: `europe/EU/Climate-Delegated-2021-2139.html`

## Complementary-Delegated — EU 2023/2485
- Source: https://eur-lex.europa.eu/eli/reg_del/2023/2485/oj
- Method/result: Firefox headless WebDriver navigation and `/source` capture succeeded; HTML file saved (102579 bytes).
- Validation: non-empty HTML; SHA-256 `c774ee465364af2f7960cf60c82de140f7e486d7e1104c5166a24f7728b4fce0`.
- File: `europe/EU/Complementary-Delegated-2023-2485.html`

## Taxonomy-Disclosure — EU 2021/2178
- Source: https://eur-lex.europa.eu/eli/reg_del/2021/2178/oj
- Method/result: Firefox headless WebDriver navigation and `/source` capture succeeded; HTML file saved (106752 bytes).
- Validation: non-empty HTML; SHA-256 `15d2c424001d74a755b77401bd614ecb54895a557f5c182e0ee6acdd3adeb929`.
- File: `europe/EU/Taxonomy-Disclosure-2021-2178.html`

## SFDR — EU 2019/2088
- Source: https://eur-lex.europa.eu/eli/reg/2019/2088/oj
- Method/result: Firefox headless WebDriver navigation and `/source` capture succeeded; HTML file saved (100037 bytes).
- Validation: non-empty HTML; SHA-256 `04828cdf4984620d1ad0a3a5b482ff9f2d26231c5c91f79e6c408e2145c9f466`.
- File: `europe/EU/SFDR-2019-2088.html`
