# Manual collection checklist

Generated 2026-12-15 from `versions.csv` (220 ledger rows). These documents could not be mirrored automatically and need manual retrieval, or are live-only references kept for provenance.

- Automated mirror failures / blocked: **38** (must collect manually)
- Not found via automation (needs investigation): **9** (subset above)
- Live-link-only references: **109** (mirror optional)
- History coverage incomplete: **35**

## A. Must collect manually (download failed or blocked)

| Document | Version | Issuer | Source URL | Why automated fetch failed |
|---|---|---|---|---|
| HKEX-APP-C2 | 2023-12-31 snapshot | HKEX | https://en-rules.hkex.com.hk/node/3841/revisions/31171/view | Official English version URL; certificate chain failed validation so no copy kept |
| EU-ESRS | Delegated Regulation 2023/2772 original OJ | European Commission | https://eur-lex.europa.eu/legal-content/EN/TXT/PDF/?uri=CELEX:32023R2772 | Official EUR-Lex HTML/PDF endpoints returned HTTP 202 with zero-byte body in collector environment |
| EU-ESRS | Consolidated version 2025-01-01 | European Commission | https://eur-lex.europa.eu/legal-content/EN/TXT/PDF/?uri=CELEX:02023R2772-20250101 | Official EUR-Lex legal text page remains accessible in browser/index; server fetch was empty |
| EU-ESRS | Delegated Regulation 2025/1416 stop-the-clock amendment | European Commission | https://eur-lex.europa.eu/legal-content/EN/TXT/PDF/?uri=OJ:L_202501416 | Official amendment indexed; download request returned HTTP 202 with zero bytes |
| JP-MOE-GF | Green Bond and Sustainability-Linked Bond Guidelines 2020 | Japan MOE | https://www.env.go.jp/content/000042340.pdf | Official ministry file returned HTTP 403 from this collection host. |
| JP-MOE-GF | Green Bond and Sustainability-Linked Bond Guidelines 2022 (Japanese) | Japan MOE | https://www.env.go.jp/content/000062348.pdf | Official ministry file returned HTTP 403 from this collection host. |
| JP-MOE-GF | Green Bond and Sustainability-Linked Bond/Loan Guidelines 2024 | Japan MOE | https://www.env.go.jp/content/000128193.pdf | Official ministry file returned HTTP 403 from this collection host. |
| OJK_PO51_2017_en | 2017 | OJK | https://www.ojk.go.id/en/kanal/perbankan/regulasi/peraturan-ojk/Documents/Pages/POJK-51-POJK.03-2017-Sustainable-Finance-for-Financial-Services-Institutions,-Issuers,-and-Publicly-Listed-Companies/Sustainable%20Finance%20POJK%2051%20-%202017.pdf | curl响应不是PDF；未保留错误页。 |
| SEBI_BRSR_2021_direct | 2021 | SEBI | https://www.sebi.gov.in/sebi_data/attachdocs/jul-2021/1626421316961.pdf | curl返回HTML而非PDF；未保留错误页。 |
| NFRD | 2014/95/EU | European Parliament and Council | https://eur-lex.europa.eu/eli/dir/2014/95/oj | EUR-Lex PDF returned empty after curl attempts |
| CSRD | 2022/2464 | European Parliament and Council | https://eur-lex.europa.eu/eli/dir/2022/2464/oj | EUR-Lex PDF returned empty |
| ESRS | EU 2023/2772 | European Commission | https://eur-lex.europa.eu/eli/reg_del/2023/2772/oj | EUR-Lex PDF returned empty |
| ESRS-amendment | EU 2025/1416 | European Commission | https://eur-lex.europa.eu/eli/reg_del/2025/1416/oj | EUR-Lex PDF returned empty |
| EU-Taxonomy | EU 2020/852 | European Parliament and Council | https://eur-lex.europa.eu/eli/reg/2020/852/oj | EUR-Lex PDF returned empty |
| Climate-Delegated | EU 2021/2139 | European Commission | https://eur-lex.europa.eu/eli/reg_del/2021/2139/oj | EUR-Lex PDF returned empty |
| Complementary-Delegated | EU 2023/2485 | European Commission | https://eur-lex.europa.eu/eli/reg_del/2023/2485/oj | EUR-Lex PDF returned empty |
| Taxonomy-Disclosure | EU 2021/2178 | European Commission | https://eur-lex.europa.eu/eli/reg_del/2021/2178/oj | EUR-Lex PDF returned empty |
| SFDR | EU 2019/2088 | European Parliament and Council | https://eur-lex.europa.eu/eli/reg/2019/2088/oj | EUR-Lex PDF returned empty |
| US_SEC_Climate_Rule | 2024 | SEC | https://www.sec.gov/files/rules/final/2024/33-11275.pdf | Final rule; stayed pending litigation; local mirror absent at merge time (2026-12-15) |
| US_SEC_Human_Capital | 2020 | SEC | https://www.sec.gov/files/rules/final/2020/33-10825.pdf | Modernization of Regulation S-K; local mirror absent at merge time (2026-12-15) |
| US_SEC_Cybersecurity | 2023 | SEC | https://www.sec.gov/files/rules/final/2023/33-11216.pdf | Incident and risk management disclosures; local mirror absent at merge time (2026-12-15) |
| US_SEC_Climate_Rule | 2024 | SEC | https://www.sec.gov/files/rules/final/2024/33-11275.pdf | SEC returned anti-bot HTML (HTTP 403) |
| US_SEC_Human_Capital | 2020 | SEC | https://www.sec.gov/files/rules/final/2020/33-10825.pdf | SEC returned anti-bot HTML (HTTP 403) |
| US_SEC_Cybersecurity | 2023 | SEC | https://www.sec.gov/files/rules/final/2023/33-11216.pdf | SEC returned anti-bot HTML (HTTP 403) |
| CA_OSFI_B15_PDF | 2023 | OSFI | https://www.osfi-bsif.gc.ca/sites/default/files/documents/b15-eng.pdf | OSFI site returned HTML wrapper instead of PDF |
| ZA-JSE-SDG-2022 | June 2022 | Johannesburg Stock Exchange | https://www.jse.co.za/sites/default/files/media/documents/JSE%20Sustainability%20Disclosure%20Guidance_1.pdf | JSE server returned HTML/anti-bot; official link retained |
| NG-NSE-SDG-2018 | 2018 | Nigerian Stock Exchange/SEC | http://www.nse.com.ng/Listings-site/corporate-disclosure-site/Documents/Circular%20on%20Sustainability%20Disclosure%20Guidelines.pdf | HTTP endpoint returned HTML error; official URL |
| PCAF-Global-Standard-2022 | 2022 | PCAF | https://carbonaccountingfinancials.com/standard | Official host returned HTTP 403/access challenge; no PDF saved |
| SBTi-Net-Zero-Standard-v1 | 2021 | SBTi | https://sciencebasedtargets.org/resources/files/Net-Zero-Standard.pdf | Official host returned HTTP 403/access challenge; no PDF saved |

## B. Not found — investigate whether the document exists

| Document | Version | Issuer | Source URL | Notes |
|---|---|---|---|---|
| UK-Taxonomy | framework | UK Government | https://www.gov.uk/government/consultations/green-taxonomy | No final statutory taxonomy located |
| Netherlands-ESG | framework | Dutch Government | https://www.government.nl/topics/sustainable-finance | No standalone national framework beyond EU |
| Sweden-ESG | framework | Swedish Government | https://www.government.se/government-policy/financial-market-policy/ | No standalone national framework found |
| Finland-ESG | framework | Finnish Government | https://valtioneuvosto.fi/en/information-on-sustainable-development | No standalone national ESG reporting framework located |
| Russia-ESG | framework | Bank of Russia | https://cbr.ru/eng/ | No accessible current official ESG framework download |
| Ukraine-ESG | framework | NSSMC Ukraine | https://www.nssmc.gov.ua/en/ | No standalone framework located |
| US_OR_ESG | 2023 | Oregon Legislature | https://olis.oregonlegislature.gov/liz/2023R1/Measures/Overview/SB%20543 | No standalone ESG reporting law verified |
| US_NJ_ESG | 2023 | New Jersey Legislature | https://legiscan.com/NJ/bill/S2814/2022 | No standalone ESG framework verified |
| BR_CVM_244 | 2026 | CVM | https://conteudo.cvm.gov.br/legislacao/resolucoes.html | Future 244/2026 not yet verifiable |

## C. Live-link-only references (mirror optional)

| Document | Version | Issuer | Source URL |
|---|---|---|---|
| HKEX-APP-C2 | 2025 climate amendments/current text | HKEX | https://en-rules.hkex.com.hk/rulebook/appendix-c2-environmental-social-and-governance-reporting-code?rbid=4476&element_id=1892 |
| US-SEC-CLIMATE | Final rule 2024-03 | SEC | https://www.sec.gov/rules-regulations/2024/03/s7-10-22 |
| JP-MOE-GF | Green bond and sustainability-linked guidelines | Japan MOE | https://www.env.go.jp/press/press_05339.html |
| JP-MOE-GF | Green Bond Guidelines 2017 | Japan MOE | https://greenfinanceportal.env.go.jp/en/bond/guideline/guideline.html |
| JP-MOE-GF | Green Bond and Sustainability-Linked Bond/Loan Guidelines 2026 | Japan MOE | https://www.env.go.jp/press/press_05339.html |
| China_MOF_standards | current | 财政部 | https://kjs.mof.gov.cn/ |
| China_exchange_ESG | 2024-current | 沪深交易所 | https://www.sse.com.cn/lawandrules/sselawsrules/stocks/main/ |
| China_green_catalog | 2021 | 中国人民银行等 | https://www.pbc.gov.cn/ |
| Japan_TSE_climate | current | 日本交易所集团 | https://www.jpx.co.jp/english/equities/listing/cg/index.html |
| Japan_JBRC_guidance | current | JBRC/JICPA | https://www.jicpa.or.jp/english/ |
| Japan_METI_green_guidelines | current | 经产省 | https://www.meti.go.jp/english/ |
| Korea_KESG | current | 韩国工业通商资源部 | https://www.motie.go.kr/eng/ |
| Korea_KRX_ESG | current | KRX | https://global.krx.co.kr/contents/GLB/06/0602/0602010000/GLB0602010000.jsp |
| Korea_Ktaxonomy | current | 韩国环境部 | https://eng.me.go.kr/eng/web/main.do |
| SG_MAS | current | MAS | https://www.mas.gov.sg/regulation/sustainability-reporting |
| SG_SGX_Rule_711 | 2021-current | SGX | https://rulebook.sgx.com/rulebook/711a |
| MY_Bursa_ESG | current | Bursa Malaysia | https://www.bursamalaysia.com/regulation/sustainability |
| TH_SET_ESG | current | Stock Exchange of Thailand | https://www.set.or.th/en/sustainable/ |
| IDX_sustainability | 2021-current | IDX | https://www.idx.co.id/en/listed-companies/sustainability-report/ |
| PH_SEC_ESG | current | Philippines SEC | https://www.sec.gov.ph/mc-2020/ |
| VN_Circular_96 | 2020 | 越南财政部 | https://vanban.chinhphu.vn/ |
| India_BRSR_2024_2025-26 | 2024-2025/26 | SEBI | https://www.sebi.gov.in/legal/circulars.html |
| AU_ASIC_sustainability | 2024-current | ASIC | https://asic.gov.au/regulatory-resources/sustainability-reporting/ |
| AU_ASX_CG | 4th edition | ASX | https://www.asx.com.au/about/regulation/asx-corporate-governance-council |
| NZ_XRB_climate | current | XRB | https://www.xrb.govt.nz/standards/climate-related-disclosures/ |
| BD_BSEC_ESG | current | BSEC | https://sec.gov.bd/ |
| PK_SECP_ESG | current | SECP | https://www.secp.gov.pk/ |
| LK_CSE_ESG | current | Colombo Stock Exchange | https://www.cse.lk/ |
| UK-FCA-SDR | 2023 policy statement | FCA | https://www.fca.org.uk/publications/policy-statements/ps23-16 |
| UK-SRS | 2025 UK Sustainability Reporting Standards | UK Department for Business and Trade | https://www.gov.uk/government/publications/uk-sustainability-reporting-standards |
| Switzerland-SECO-climate | 2013-2024 | SECO | https://www.seco.admin.ch/seco/en/home/Standortfoerderung/KMU-Politik/Nachhaltigkeit.html |
| Switzerland-SIX-ESG | 2021 | SIX Swiss Exchange | https://www.six-group.com/en/products-services/the-swiss-stock-exchange/market-data/indices/esg.html |
| Swiss-Taxonomy | 2024 | Swiss Federal Council | https://www.sif.admin.ch/sif/en/home/finanzmarktpolitik/sustainable-finance.html |
| Norway-climate-disclosure | 2013-2022 | Finanstilsynet | https://www.finanstilsynet.no/en/supervision/sustainability/ |
| France-Transition-law | 2015 | French Parliament | https://www.legifrance.gouv.fr/loda/id/JORFTEXT000031044385 |
| France-AGEC | 2020 | French Parliament | https://www.legifrance.gouv.fr/loda/id/JORFTEXT000041553759 |
| Germany-FCSG | 2021 | German Bundestag | https://www.bundestag.de/dokumente/textarchiv/2021/kw25-de-lieferkettengesetz-846662 |
| Spain-ESG | framework | Spanish Government | https://www.cnmv.es/portal/Finanzas-Sostenibles |
| Italy-ESG | framework | Italian Ministry Economy | https://www.dt.mef.gov.it/en/attivita_istituzionali/finanza_sostenibile/ |
| Denmark-ESG | framework | Danish FSA | https://www.finanstilsynet.dk/Regler-og-praksis/baeredygtig-finansiering |
| Ireland-ESG | framework | Irish Government | https://www.gov.ie/en/campaigns/1f4d5-sustainable-finance/ |
| Poland-ESG | framework | Polish Ministry Finance | https://www.gov.pl/web/finanse/zrownowazone-finansowanie |
| Portugal-ESG | framework | Portuguese CMVM | https://www.cmvm.pt/en/areas/sustainable-finance |
| Belgium-ESG | framework | Belgian FSMA | https://www.fsma.be/en/sustainable-finance |
| Turkey-ESG | framework | KGK Turkey | https://www.kgk.gov.tr/Portalv2Eng/ |
| US_CA_SB253 | 2023 | California Legislature | https://leginfo.legislature.ca.gov/faces/billTextClient.xhtml?bill_id=202320240SB253 |
| US_CA_SB261 | 2023 | California Legislature | https://leginfo.legislature.ca.gov/faces/billTextClient.xhtml?bill_id=202320240SB261 |
| US_CA_CARB_SB253 | 2024 | CARB | https://ww2.arb.ca.gov/our-work/programs/climate-corporate-data-accountability-act |
| US_CA_CAL_ESG_Taxonomy | current | California | https://www.treasurer.ca.gov/greenbonds |
| US_NY_LL95 | 2019 | NYC | https://www.nyc.gov/site/capitalplanning/ll97/ll95.page |
| US_WA_ESG | 2024 | Washington Legislature | https://app.leg.wa.gov/billsummary?BillNumber=1181&Year=2023 |
| US_IL_ESG | 2021 | Illinois Legislature | https://www.ilga.gov/legislation/BillStatus.asp?DocNum=3910&GAID=16&DocTypeID=HB&SessionID=110 |
| CA_CSA_NI51_522 | 2019 | Canadian Securities Administrators | https://www.osc.ca/en/securities-law/instruments-rules-policies/5/51-522-disclosure-climate-related-risks |
| CA_OSFI_B15 | 2023 | OSFI | https://www.osfi-bsif.gc.ca/en/guidance/guidance-library/climate-risk-management |
| CA_FED_NET_ZERO_ACT | 2016 | Parliament of Canada | https://laws-lois.justice.gc.ca/eng/acts/C-19.3/ |
| CA_SUSTAINABLE_FINANCE | 2023 | Government of Canada | https://www.canada.ca/en/department-finance/programs/financial-sector-policy/sustainable-finance.html |
| BR_CVM_193 | 2023 | CVM | https://conteudo.cvm.gov.br/legislacao/resolucoes/resolucao193.html |
| BR_B3_ESG | current | B3 | https://www.b3.com.br/en_us/products-and-services/solutions-for-issuers/esg/ |
| BR_GREEN_TAXONOMY | 2023 | Ministry of Finance Brazil | https://www.gov.br/fazenda/pt-br/assuntos/sustentabilidade/taxonomia-sustentavel-brasileira |
| MX_ESG | current | CNBV | https://www.gob.mx/cnbv/acciones-y-programas/finanzas-sustentables |
| CL_CMF_461 | 2021 | CMF Chile | https://www.cmfchile.cl/portal/principal/613/w3-article-49823.html |
| CO_ESG | current | Superintendencia Financiera de Colombia | https://www.superfinanciera.gov.co/publicaciones/10111503/finanzas-verdes-y-cambio-climatico/ |
| AR_ESG | current | CNV Argentina | https://www.argentina.gob.ar/cnv/finanzas-sostenibles |
| PE_ESG | current | SMV Peru | https://www.smv.gob.pe/Frm_SIL_Detalle.aspx?CNORMA=RSMV0000200000001 |
| UY_ESG | current | BCU Uruguay | https://www.bcu.gub.uy/Servicios-Financieros-SSF/Paginas/Regulacion-y-Control.aspx |
| ZA-Companies-Act-s51 | Companies Act 2008 s51 | Republic of South Africa | https://www.gov.za/documents/companies-act |
| NG-NGX-ESG | latest | NGX | https://ngxgroup.com/exchange/regulation/ |
| EG-FRA-ESG | latest | Financial Regulatory Authority Egypt | https://fra.gov.eg/ |
| MA-CMAS-ESG | latest | Moroccan Capital Market Authority | https://www.ammc.ma/ |
| TN-CMF-ESG | latest | Conseil du Marché Financier Tunisia | https://www.cmf.tn/ |
| GH-GSE-ESG | latest | Ghana Stock Exchange | https://gse.com.gh/ |
| CI-BRVM-ESG | latest | BRVM | https://www.brvm.org/ |
| SN-BVMT-ESG | latest | Bourse Régionale des Valeurs Mobilières | https://www.brvm.org/ |
| AE-SCA-ESG-2021 | 2021 and updates | UAE Securities and Commodities Authority | https://www.sca.gov.ae/ |
| SA-CMA-ESG | latest | Capital Market Authority Saudi Arabia | https://cma.org.sa/RulesRegulations/Regulations/Pages/default.aspx |
| SA-SRB-Taxonomy | consultation/latest | Saudi Responsible Business/SRB | https://www.srb.gov.sa/ |
| QA-QSE-ESG | latest | Qatar Stock Exchange | https://www.qe.com.qa/ |
| BH-BHB-ESG | latest | Bahrain Bourse | https://bahrainbourse.com/ |
| KW-BK-ESG | latest | Boursa Kuwait | https://www.boursakuwait.com.kw/ |
| OM-MS-ESG | latest | Muscat Stock Exchange | https://www.msx.om/ |
| IL-TASE-ESG-2023 | 2023 onward | Tel Aviv Stock Exchange | https://www.tase.co.il/en/market_data/rules_and_regulations |
| IFRS-S1-2023 | 2023 | ISSB/IFRS Foundation | https://www.ifrs.org/issued-standards/ifrs-sustainability-standards-navigator/ |
| IFRS-S2-2023 | 2023 | ISSB/IFRS Foundation | https://www.ifrs.org/issued-standards/ifrs-sustainability-standards-navigator/ |
| ISSB-Adoption-Status-2023 | 2023 | ISSB/IFRS Foundation | https://www.ifrs.org/sustainability/ |
| SASB-IFRS-Integration-Announcement | 2022 | ISSB/IFRS Foundation | https://www.ifrs.org/news-and-events/news/2022/08/issb-completes-consolidation-of-value-reporting-foundation/ |
| SASB-Industry-Standards-History | 2018-2023 | SASB/ISSB | https://sasb.ifrs.org/standards/download/ |
| TCFD-Transfer-Announcement-2023 | 2023 | FSB/ISSB | https://www.fsb.org/2023/07/fsb-to-phased-out-tcfd/ |
| TCFD-Scenario-Analysis-Guidance | 2017 | TCFD | https://assets.bbhub.io/company/sites/60/2020/09/2020-TCFD_Guidance-Scenario-Analysis-Full.pdf |
| CDSB-Framework-2019 | 2019 | CDSB | https://www.cdsb.net/sites/default/files/cdsb_framework_2019_v1.2.pdf |
| CDSB-ISSB-Merger-2022 | 2022 | CDSB/ISSB | https://www.cdsb.net/news/2022/issb-consolidation |
| TNFD-Beta-Materials | 2022-2023 | TNFD | https://tnfd.global/publications/ |
| GHG-Product-Standard | 2011 | GHG Protocol | https://ghgprotocol.org/product-standard |
| GHG-Value-Chain-Guidance | 2014 | GHG Protocol | https://ghgprotocol.org/value-chain-calculation-guidance-2 |
| ICMA-GBP-2014 | 2014 | ICMA | https://www.icmagroup.org/sustainable-finance/ |
| ICMA-GBP-2017 | 2017 | ICMA | https://www.icmagroup.org/sustainable-finance/ |
| ICMA-GBP-2021 | 2021 | ICMA | https://www.icmagroup.org/assets/documents/Sustainable-finance/2021-updates/Green-Bond-Principles-June-2021-140621.pdf |
| ICMA-SLBP-2017 | 2017 | ICMA | https://www.icmagroup.org/sustainable-finance/ |
| ICMA-SLBP-2020 | 2020 | ICMA | https://www.icmagroup.org/sustainable-finance/ |
| ICMA-SLBP-2023 | 2023 | ICMA | https://www.icmagroup.org/sustainable-finance/ |
| ICMA-SLLP | 2020 | ICMA | https://www.icmagroup.org/sustainable-finance/ |
| ICMA-GSS-2023 | 2023 | ICMA | https://www.icmagroup.org/sustainable-finance/ |
| PCAF-Handbook-History | 2020-2023 | PCAF | https://carbonaccountingfinancials.com/publications |
| SBTi-Net-Zero-Updates | 2022-2024 | SBTi | https://sciencebasedtargets.org/net-zero |
| SBTi-FLAG-Guidance | 2022 | SBTi | https://sciencebasedtargets.org/resources/files/SBTiFLAGGuidance.pdf |
| NGFS-Phase-I | 2020 | NGFS | https://www.ngfs.net/en/ngfs-climate-scenarios-central-banks-and-supervisors |
| NGFS-Phase-II | 2021 | NGFS | https://www.ngfs.net/en/ngfs-climate-scenarios-central-banks-and-supervisors |
| NGFS-Phase-III | 2022 | NGFS | https://www.ngfs.net/en/ngfs-climate-scenarios-central-banks-and-supervisors |
| NGFS-Phase-IV | 2023 | NGFS | https://www.ngfs.net/en/ngfs-climate-scenarios-central-banks-and-supervisors |
| GRI-Industry-Series | 2022-2025 | GRI/GSSB | https://www.globalreporting.org/standards/sector-program/ |

## D. History coverage incomplete (seed registry entries)

| Document | Issuer | Notes |
|---|---|---|
| EU-ESRS-2023 | European Commission | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| GLOBAL-GRI-305 | Global Reporting Initiative | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| GLOBAL-IFRS-S1S2 | IFRS Foundation / ISSB | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| US-SEC-CLIMATE-2024 | U.S. Securities and Exchange Commission | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| US-CAL-SB253 | California Air Resources Board | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| UK-FCA-SDR | Financial Conduct Authority | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| AU-ASIC-SR | Australian Securities and Investments Commission | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| CA-OSFI-B303 | Office of the Superintendent of Financial Institutions | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| CN-MOF-BASIC | Ministry of Finance | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| HKEX-ESG-ISSB | HKEX | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| IN-SEBI-BRSR | Securities and Exchange Board of India | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| SG-MAS-SGX | Monetary Authority of Singapore / SGX | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| BR-CVM-193 | CVM | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| BR-CVM-244 | CVM | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| ZA-GFT | National Treasury South Africa | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| IND-SEBI-BRSR-CIRC-2023 | Securities and Exchange Board of India | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| IND-SEBI-BRSR-FORMAT-2021 | Securities and Exchange Board of India | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| IND-SEBI-BRSR-MEMO-2021 | Securities and Exchange Board of India | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| IND-SEBI-BRSR-REC-2024 | Securities and Exchange Board of India | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| GLOBAL-GHG-CORP | GHG Protocol Initiative | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| GLOBAL-GRI-1 | Global Reporting Initiative | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| HK-HKEX-ESG-CODE-C2 | Hong Kong Exchanges and Clearing Limited | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| HK-HKEX-CLIMATE-IG-2024 | HKEX | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| HK-HKEX-CLIMATE-IG-2024-ZH | HKEX | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| HK-HKEX-CLIMATE-CONSULT-2024 | HKEX | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| HK-HKEX-GUIDANCE-ISSB-2024 | HKEX | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| HK-HKEX-FAQ-2026-EN | HKEX | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| HK-HKEX-FAQ-2026-ZH | HKEX | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| HK-FSTB-ROADMAP-2024 | Financial Services and the Treasury Bureau | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| HK-FSTB-ROADMAP-2024-ZH | Financial Services and the Treasury Bureau | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| HK-HKICPA-HKFRS-S1S2 | HKICPA | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| HK-HKICPA-UPDATE-319 | HKICPA | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| HK-EEB-EMSD-BLDG-GHG-2026 | Environment and Ecology Bureau / Electrical and Mechanical Services Department | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| HK-HKICPA-GUIDANCE-PART1-2025 | HKICPA | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
| HK-HKICPA-GUIDANCE-PART2-2025 | HKICPA | This is the source already catalogued in registry.csv; previous editions were not exhaustively obtained in this pass. See official source for version history. |
