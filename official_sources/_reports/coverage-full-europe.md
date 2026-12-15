# Europe full coverage audit (UN M49 region=Europe)

**Boundary and count.** M49 region Europe (150), subregions Eastern Europe (151), Northern Europe (154), Southern Europe (039), Western Europe (155), as listed in [UNSD M49 overview](https://unstats.un.org/unsd/methodology/m49/overview/). Parsed the English country/area table from official M49 page retrieved on 2026-12-15; 51 distinct M49 area entries (ISO3/M49 code) are individually represented as `M49-<ISO3>` rows in CSV. Russia is included; Cyprus and Türkiye are excluded because they are Western Asia per M49. This scope is a geographic statistical boundary, not political recognition.

## EU-wide instruments and evidence
The `europe/EU/` directory already contains EUR-Lex official HTML captures for NFRD 2014/95/EU, CSRD 2022/2464, ESRS 2023/2772, Taxonomy 2020/852, Climate Delegated 2021/2139, Complementary Delegated 2023/2485, Taxonomy Disclosure 2021/2178, SFDR 2019/2088. CSV rows identify each file. SHA-256 hashes were calculated during this audit; they were not written into the existing registry or SHA list, per instruction. PDF fetch attempts previously returned zero bytes; do not treat the HTML evidence as a validated PDF.

## EU 27 member-state transposition and competent authority status
Common substantive framework: directly applicable regulations (ESRS delegated act, Taxonomy regulations, SFDR) apply across member states; CSRD/NFRD are directives requiring national transposition. This task's scope forbids editing registry and did not authorize writing per-country files, so this report logs the exact official national-law discovery source and records transposition/authority as **not individually verified** below rather than inferring it from EU membership. Check transposition tables at EUR-Lex/N-Lex and national gazettes; competent authority depends on issuer/listing and domestic enforcement allocation.

| ISO2 | State | Official national-law/authority source to verify | Current audit finding |
|---|---|---|---|
| AT | Austria | RIS, https://www.ris.bka.gv.at/ ; FMA, https://www.fma.gv.at/ | EU laws apply; national CSRD transposition/authority not individually verified |
| BE | Belgium | Justel, https://www.ejustice.just.fgov.be/ ; FSMA, https://www.fsma.be/ | Same |
| BG | Bulgaria | State Gazette, https://dv.parliament.bg/ ; FSC, https://www.fsc.bg/ | Same |
| HR | Croatia | Narodne novine, https://narodne-novine.nn.hr/ ; HANFA, https://www.hanfa.hr/ | Same |
| CY | Cyprus | Official Gazette, https://www.mof.gov.cy/mof/gpo/gazette.nsf ; CySEC, https://www.cysec.gov.cy/ | Same |
| CZ | Czechia | e-Sbírka, https://www.e-sbirka.cz/ ; CNB, https://www.cnb.cz/ | Same |
| DK | Denmark | Retsinformation, https://www.retsinformation.dk/ ; Danish FSA, https://www.finanstilsynet.dk/ | Same |
| EE | Estonia | Riigi Teataja, https://www.riigiteataja.ee/ ; Finantsinspektsioon, https://www.fi.ee/ | Same |
| FI | Finland | Finlex, https://www.finlex.fi/ ; FIN-FSA, https://www.finanssivalvonta.fi/ | Same |
| FR | France | Légifrance, https://www.legifrance.gouv.fr/ ; AMF, https://www.amf-france.org/ | Same |
| DE | Germany | Gesetze-im-Internet, https://www.gesetze-im-internet.de/ ; BaFin, https://www.bafin.de/ | Same |
| GR | Greece | National Printing Office, https://www.et.gr/ ; HCMC, https://www.hcmc.gr/ | Same |
| HU | Hungary | National Legislation Database, https://njt.hu/ ; MNB, https://www.mnb.hu/ | Same |
| IE | Ireland | Irish Statute Book, https://www.irishstatutebook.ie/ ; IAASA, https://www.iaasa.ie/ | Same |
| IT | Italy | Normattiva, https://www.normattiva.it/ ; CONSOB, https://www.consob.it/ | Same |
| LV | Latvia | Likumi, https://likumi.lv/ ; Latvijas Banka, https://www.bank.lv/ | Same |
| LT | Lithuania | e-Seimas, https://e-seimas.lrs.lt/ ; Bank of Lithuania, https://www.lb.lt/ | Same |
| LU | Luxembourg | Legilux, https://legilux.public.lu/ ; CSSF, https://www.cssf.lu/ | Same |
| MT | Malta | Legislation Malta, https://legislation.mt/ ; MFSA, https://www.mfsa.mt/ | Same |
| NL | Netherlands | wetten.overheid.nl, https://wetten.overheid.nl/ ; AFM, https://www.afm.nl/ | Same |
| PL | Poland | ISAP, https://isap.sejm.gov.pl/ ; KNF, https://www.knf.gov.pl/ | Same |
| PT | Portugal | Diário da República, https://diariodarepublica.pt/ ; CMVM, https://www.cmvm.pt/ | Same |
| RO | Romania | Portal Legislativ, https://legislatie.just.ro/ ; ASF, https://asfromania.ro/ | Same |
| SK | Slovakia | Slov-Lex, https://www.slov-lex.sk/ ; NBS, https://nbs.sk/ | Same |
| SI | Slovenia | PISRS, https://pisrs.si/ ; ATVP, https://www.a-tvp.si/ | Same |
| ES | Spain | BOE, https://www.boe.es/ ; CNMV, https://www.cnmv.es/ | Same |
| SE | Sweden | Svensk författningssamling, https://svenskforfattningssamling.se/ ; Finansinspektionen, https://www.fi.se/ | Same |

**Historical-version control:** EU NFRD remains the predecessor and national transposition statutes remain relevant historical text. CSRD phased reporting (first cohort FY2024) and ESRS initial application from FY2024; subsequent Omnibus/timing changes require a separate dated amendment review. The requested amendment Regulation (EU) 2025/1416 was not found in existing EU capture set; this audit does not assume its bibliographic correctness and flags for verification against EUR-Lex. No PDF produced here passed both `%PDF` and pdfinfo checks.

## Every M49 area entry (51)
CSV has one row per entry, categorized to governing state below. Dependencies/territories with no independent securities/reporting regulator generally fall under sovereign state's law; EU outermost regions fall under applicable EU law, while OCT status can differ. No separate ESG law is established here absent an official instrument; row status reflects coverage source, not absence of law.

- Eastern Europe: Belarus, Bulgaria, Czechia, Hungary, Poland, Republic of Moldova, Romania, Russian Federation, Slovakia, Ukraine.
- Northern Europe: Åland Islands, Denmark, Estonia, Faroe Islands, Finland, Guernsey, Iceland, Ireland, Isle of Man, Jersey, Latvia, Lithuania, Norway, Svalbard and Jan Mayen Islands, Sweden, United Kingdom.
- Southern Europe: Albania, Andorra, Bosnia and Herzegovina, Croatia, Gibraltar, Greece, Holy See, Italy, Malta, Montenegro, North Macedonia, Portugal, San Marino, Serbia, Slovenia, Spain.
- Western Europe: Austria, Belgium, France, Germany, Liechtenstein, Luxembourg, Monaco, Netherlands (Kingdom of the), Switzerland.

## Non-EU coverage notes
United Kingdom: FCA SDR PS23/16 and UK SRS are in prior broad fragment; verify current FCA Handbook rules and final UK SRS official publication. Switzerland: SIX listing and climate disclosure rules require dated rulebook capture. Norway/Iceland: EEA adoption of EU reporting instruments must be checked against EEA Joint Committee incorporation decisions, not assumed from EU applicability. Russia: official Bank of Russia sustainability XBRL taxonomy page snapshot exists in `europe/RU/`. Belarus, Ukraine, Moldova and Western Balkan states require national gazette searches for securities disclosure directives and exchange requirements. For each M49 dependency, identify sovereign applicability (Denmark/Faroe/Greenland excluded from M49 Europe except Faroes; Finland/Åland; UK/Guernsey/Jersey/Isle of Man/Gibraltar; Norway/Svalbard; Netherlands kingdom). CSV currently marks these source-led rows `official-live-link-only`; it does not claim a complete national law search.

## Failure / manual follow-up
- Previous EUR-Lex PDF requests returned empty bodies (0 bytes); original canonical links are in old fragment. Open each ELI record in browser, use download/print PDF, validate `%PDF` and `pdfinfo`, hash with sha256sum.
- Exact instrument-level national transposition schedules and competent enforcement allocation for all 27 EU countries were **not individually verified**. Search each national gazette and regulator listed above for “Directive (EU) 2022/2464” and predecessor Directive 2014/95/EU; download enacted amending act plus prior version and record effective date.
- For M49 non-sovereign areas, use the sovereign state's legal gazette plus stock exchange listing rules to determine territorial reach; do not infer independent absence from lack of directory.

**Identifier and coverage clarification (revision).** The 51 row suffixes `M49-<ISO3>` are ISO 3166-1 alpha-3 codes taken from the M49 table, not ISO2; they are unique (51/51) and each was matched to the official M49 entry. CSV now also has 27 country-specific EU27-* search/status rows with ISO2 in the identifier and notes. These record each state's official gazette/authority research entry points, not verified transposing acts: exact CSRD/NFRD instrument, effective date, and competent authority remain unverified for every member state. Aggregate EUR-Lex rows are not evidence of national transposition. No claim of transposition completeness is made.
