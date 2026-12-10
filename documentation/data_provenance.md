# Data provenance

_Kept in step with `documentation/project_log.md`._

### Source 1: FDIC BankFind Suite, financials (Call Report data)

| Field | Record |
|---|---|
| Source and publisher | FDIC BankFind Suite API, "financials" dataset. Published by the Federal Deposit Insurance Corporation (FDIC). |
| Address | API docs: https://api.fdic.gov/banks/docs/ · Endpoint: https://api.fdic.gov/banks/financials · Field definitions: https://api.fdic.gov/banks/docs/risview_properties.yaml · Same data on the web: https://banks.data.fdic.gov/bankfind-suite/financialreporting · data.gov listing: https://catalog.data.gov/dataset/fdic-bankfind-suite-api |
| Date downloaded | 2026-12-02 (first build), 2026-12-10 (R script on the Mac; official copy). One request per quarter |
| Version | Quarters 2015-03-31 through 2026-09-30 (47 quarters); 2026 Q3 was the latest posted on 2026-12-02 |
| License and citation | **License: US public domain.** The FDIC's own metadata record for this dataset in the federal data catalog, https://catalog.data.gov/harvest_record/c604380a-d891-4f35-bd36-694d40ab1877/raw (opened and checked live 2026-12-10), reads: "title": "FDIC BankFind Suite API"; "publisher": "Federal Deposit Insurance Corporation"; "accessLevel": "public"; "license": "https://www.usa.gov/publicdomain/label/1.0/"; "landingPage": "https://api.fdic.gov/banks/docs/"; "modified": "2025-10-15". (The friendlier page catalog.data.gov/dataset/fdic-bankfind-suite-api, quoted earlier, now shows "Page not found".) The FDIC Website Policies page (https://www.fdic.gov/about/website-policies) has a general disclaimer but no license or citation rule; the API documentation (https://api.fdic.gov/banks/docs/) says, under "Overview", the API gives access to "FDIC's publicly available bank data", and under "API Keys" that users "are currently not required to register". **Citation:** FDIC states no preferred form, so we use: Federal Deposit Insurance Corporation, *BankFind Suite API: Financials* (Call Report data), 2015 Q1-2026 Q3, https://api.fdic.gov/banks/docs/, downloaded 2026-12-10. Student to confirm. |
| How obtained | Scripted: `build_bank_dataset.R` calls the API with filter `REPDTE:<quarter>`, 37 fields, limit 10,000, JSON. No key or sign-in. The script stops if rows received do not equal FDIC's stated total for that quarter. |
| File facts | Official copy (made by the R script on the student's Mac, 2026-12-10): `data/raw/fdic_financials_2015q1_2026q3.csv`, 69,058,898 bytes, 244,615 rows + header, 37 columns, SHA-256 `89884bf72c7f0640c77d2e4b3f48c527495decddc170628c5fb15933e62eb07a`. The first build (2026-12-02, Python mirror in the cloud) was 69,301,002 bytes, SHA-256 `6f60e5ef...b7457`: every value is the same, only the number formatting in the text file differs. Note: re-downloading later can change the checksum if the FDIC revises past reports, so the row counts and checkpoint numbers are the main check. |
| What it covers | One row = one FDIC-insured institution in one quarter. All institutions that filed a Call Report, 2015 Q1 to 2026 Q3. 6,600 distinct banks (6,496 in 2015 Q1, 4,284 in 2026 Q3). Data are collected by law through the quarterly Call Reports (FFIEC 031/041/051). |
| Known limits | Dollar amounts in $ thousands. Uninsured deposits (DEPUNA) reported only by banks with $1B+ assets. 799 rows (foreign-bank branches OI, noninsured NC) miss several items. Loans are at book value; no market value or loan interest rates; no jumbo split. Income items are year-to-date. |
| Check against publisher | All-bank unrealized securities loss at 2022 Q4 = -$619.0B; FDIC Quarterly Banking Profile reported about $620B. |

### Source 2: FDIC failed bank list (descriptive use only)

| Field | Record |
|---|---|
| Source | FDIC Bank Failures and Assistance Data, via https://api.fdic.gov/banks/failures ; data.gov: https://catalog.data.gov/dataset/bank-failures-and-assistance-data |
| Date | Queried 2026-12-03: 42 failures since January 2015 |
| Status | **Not yet saved as a raw file in the project folder.** Needs a download script and file facts before it is used. |

### Planned sources (not yet pulled)
- FRED (St. Louis Fed) interest rates, e.g. 10-year Treasury, fed funds.
- HMDA (CFPB/FFIEC) for jumbo share, if the jumbo subcategory stays.
