# Data provenance

_Kept in step with `documentation/project_log.md`._

## Rent vs buy project sources (from 2026-12-18)

<!-- RAW FILE RECORD: WRITTEN BY scripts/00_download_raw_data.R (START) -->
### Raw file record (written by `scripts/00_download_raw_data.R`)

Checked 2026-12-19 06:54 UTC. Rows = data rows (header line not counted; Shiller: monthly rows of the Data sheet). No publisher offers a data-dictionary file to download; definitions are on the landing pages and quoted in `documentation/codebook.md`.

| File in data/raw | Publisher | Landing page | Download address | Bytes | SHA-256 | Rows | Columns | This run |
|---|---|---|---|---|---|---|---|---|
| Metro_zhvi_uc_sfrcondo_tier_0.33_0.67_sm_sa_month.csv | Zillow Research | https://www.zillow.com/research/data/ | https://files.zillowstatic.com/research/public_csvs/zhvi/Metro_zhvi_uc_sfrcondo_tier_0.33_0.67_sm_sa_month.csv | 4,490,615 | ca37a4df9d503f1e84b6ddbbfbaa5a416b759d8f9e58607a029df8b581fdf4b8 | 895 | 326 | already present, checksum matches the record: not downloaded |
| Metro_zori_uc_sfrcondomfr_sm_month.csv | Zillow Research | https://www.zillow.com/research/data/ | https://files.zillowstatic.com/research/public_csvs/zori/Metro_zori_uc_sfrcondomfr_sm_month.csv | 1,093,949 | 20f90f3208765d9dde09a1710dfb2ba5bb885c2fa60c0422cdeedee83f110b60 | 719 | 148 | already present, checksum matches the record: not downloaded |
| fred_MORTGAGE30US.csv | Freddie Mac (Primary Mortgage Market Survey), via FRED, Federal Reserve Bank of St. Louis | https://fred.stlouisfed.org/series/MORTGAGE30US | https://fred.stlouisfed.org/graph/fredgraph.csv?id=MORTGAGE30US | 47,123 | 765aa0c382ada4a3380f09f05ad29e98986a184686471d06969180382152367e | 2,908 | 2 | already present, checksum matches the record: not downloaded |
| shiller_ie_data.xls | Robert J. Shiller, Yale University | http://www.econ.yale.edu/~shiller/data.htm | manual download from the landing page (see below) | 1,666,560 | fff204626299078fb5ddfa31272739579de493f8e8a68efdf2ebcdc33578f447 | 1,872 | 20 | already present, checksum matches the record: not downloaded |

**Manual steps for `shiller_ie_data.xls`:** open http://www.econ.yale.edu/~shiller/data.htm in a browser (it may forward to shillerdata.com), click the link to the U.S. Stock Markets 1871-Present and CAPE Ratio spreadsheet (`ie_data.xls`), and save it unchanged as `data/raw/shiller_ie_data.xls`. The student did this by hand on 2026-12-19; Stooq and Yahoo refused scripted downloads of the S&P 500.
<!-- RAW FILE RECORD (END) -->


All downloaded by `scripts/01_build_rent_buy_dataset.R` on 2026-12-18 (cloud test run); download dates and sizes are logged in `documentation/rent_buy_download_log.csv`. License and citation wording for Zillow and Freddie Mac is **still to be quoted from their pages** (Part 4 to do); it is not filled in here from memory.

**License check, 2026-12-19:**
- **FRED / Freddie Mac (MORTGAGE30US):** the series page reads "Copyright, 2016, Freddie Mac. Reprinted with permission." and "Data in this graph are copyrighted. Please review the copyright information in the series notes before sharing." Suggested citation: Freddie Mac, 30-Year Fixed Rate Mortgage Average in the United States [MORTGAGE30US], retrieved from FRED, Federal Reserve Bank of St. Louis, https://fred.stlouisfed.org/series/MORTGAGE30US.
- **Zillow (ZHVI, ZORI):** https://www.zillow.com/research/data/ states no license or terms of use. Zillow's general Terms of Use page could not be opened from the cloud workspace, so it is not quoted here: still to do.
- **Shiller (ie_data.xls):** the file's Disclaimer sheet says the data "were developed by Robert J. Shiller using various public sources" and gives no license.
- **Reposting:** none of these raw files is on GitHub (`.gitignore` keeps `data/raw/` out); the build script re-downloads the Zillow and FRED files.

| Source | Publisher | Address | Version / coverage | File in data/raw | SHA-256 (2026-12-18) |
|---|---|---|---|---|---|
| Zillow Home Value Index (ZHVI), county, all homes, middle tier, smoothed, seasonally adjusted | Zillow Research | https://www.zillow.com/research/data/ ; file https://files.zillowstatic.com/research/public_csvs/zhvi/County_zhvi_uc_sfrcondo_tier_0.33_0.67_sm_sa_month.csv | 3,107 counties, monthly 2000-03 to 2026-11 | County_zhvi_uc_sfrcondo_tier_0.33_0.67_sm_sa_month.csv (13,660,196 bytes) | 9cfdcfab...44f50a |
| Zillow Observed Rent Index (ZORI), county, all homes plus multifamily, smoothed | Zillow Research | https://www.zillow.com/research/data/ ; file https://files.zillowstatic.com/research/public_csvs/zori/County_zori_uc_sfrcondomfr_sm_month.csv | 1,311 counties, monthly 2015-01 to 2026-11 | County_zori_uc_sfrcondomfr_sm_month.csv (1,985,224 bytes) | 18935448...8d6a74 |
| 30-Year Fixed Rate Mortgage Average in the United States (MORTGAGE30US) | Freddie Mac Primary Mortgage Market Survey, hosted by FRED, Federal Reserve Bank of St. Louis | https://fred.stlouisfed.org/series/MORTGAGE30US ; file https://fred.stlouisfed.org/graph/fredgraph.csv?id=MORTGAGE30US | weekly, 1971-04-02 to 2026-12-17 (2,908 weeks) | fred_MORTGAGE30US.csv (47,123 bytes) | 765aa0c3...52367e |
| American Community Survey 5-year estimates 2020-2024, table-based summary file: B25064, B25077, B19013, B25103, B01003, B25003 | US Census Bureau | https://www2.census.gov/programs-surveys/acs/summary_file/2024/table-based-SF/data/5YRData/ | 3,222 counties (50 states, DC, Puerto Rico); 2025 5-year not yet posted on 2026-12-18 | acsdt5y2024-b25064.dat, -b25077.dat, -b19013.dat, -b25103.dat, -b01003.dat, -b25003.dat | full list below |
| Zillow Home Value Index (ZHVI), metro (MSA), all homes, middle tier, smoothed, seasonally adjusted | Zillow Research | https://www.zillow.com/research/data/ ; file https://files.zillowstatic.com/research/public_csvs/zhvi/Metro_zhvi_uc_sfrcondo_tier_0.33_0.67_sm_sa_month.csv | 894 metros + US row, monthly 2000-03 to 2026-11 | Metro_zhvi_uc_sfrcondo_tier_0.33_0.67_sm_sa_month.csv | ca37a4df...fdf4b8 |
| Zillow Observed Rent Index (ZORI), metro (MSA), all homes plus multifamily, smoothed | Zillow Research | https://www.zillow.com/research/data/ ; file https://files.zillowstatic.com/research/public_csvs/zori/Metro_zori_uc_sfrcondomfr_sm_month.csv | 718 metros + US row, monthly 2015-01 to 2026-11 | Metro_zori_uc_sfrcondomfr_sm_month.csv | 20f90f32...110b60 |
| S&P 500 index (SP500) | S&P Dow Jones Indices, hosted by FRED | https://fred.stlouisfed.org/series/SP500 | **not used**: refused from the cloud workspace and FRED carries only about 10 years | - | - |
| S&P 500: "U.S. Stock Markets 1871-Present and CAPE Ratio" (ie_data.xls), monthly | Robert J. Shiller, Yale University (academic data; not a government source). Used because Stooq refused both script and browser ("Access denied") and Yahoo's download is paid | http://www.econ.yale.edu/~shiller/data.htm | 1871-01 to 2026-12 (Dec 2026 partial); file last saved 2026-12-04; column P = monthly average of daily closes; downloaded by hand by the student 2026-12-19 | shiller_ie_data.xls (1,666,560 bytes) | fff20462...78f447 |
| ACS 2024 5-year geography file (place names) | US Census Bureau | https://www2.census.gov/programs-surveys/acs/summary_file/2024/table-based-SF/documentation/Geos20245YR.txt | all ACS geographies | Geos20245YR.txt (90,707,242 bytes) | b87a1d1a...aea344 |

Full SHA-256 checksums (2026-12-18):
```
9cfdcfabc33f7d1ae6398a6936ba3a88ba4016a763f754740de17e2f5644f50a  County_zhvi_uc_sfrcondo_tier_0.33_0.67_sm_sa_month.csv
1893544850d44ddff8090ea9433740e634a842eda3f899e07e6a83048c8d6a74  County_zori_uc_sfrcondomfr_sm_month.csv
765aa0c382ada4a3380f09f05ad29e98986a184686471d06969180382152367e  fred_MORTGAGE30US.csv
b36e6dc1fcef36b8b307d31b37517b64c80d8b9c70d48c9b1894242860f42eb0  acsdt5y2024-b25064.dat
89eb2153764a2330b23959d8bbc29b3a8f3016f087b990f2a8ea0d5096d9a816  acsdt5y2024-b25077.dat
b25a176b0e6c339b6f3a2a0d3d8446bf06f5f080b4395993ec9a8313efb1c229  acsdt5y2024-b19013.dat
ba3a7cd0955d1d94d8e34632ba9e5e41780a97d4820fa7c534d23da7dfe2e1c8  acsdt5y2024-b25103.dat
38d1a992bb058d184009b10b9b34987279aee575e4323165cfb5706c69b6ca90  acsdt5y2024-b01003.dat
68e963e1ed60fcf6b0658579cefc6498b7a9eb780b9f3e87fd1b9775c4d4ac6c  acsdt5y2024-b25003.dat
b87a1d1a4db9f826d0d133d20cbf7d011932f9ec2cfa74eacf8c9cf387aea344  Geos20245YR.txt
ca37a4df9d503f1e84b6ddbbfbaa5a416b759d8f9e58607a029df8b581fdf4b8  Metro_zhvi_uc_sfrcondo_tier_0.33_0.67_sm_sa_month.csv
20f90f3208765d9dde09a1710dfb2ba5bb885c2fa60c0422cdeedee83f110b60  Metro_zori_uc_sfrcondomfr_sm_month.csv
fff204626299078fb5ddfa31272739579de493f8e8a68efdf2ebcdc33578f447  shiller_ie_data.xls
```
Since 2026-12-18 `scripts/01_collect_and_join.R` also writes the checksums of the metro panel's raw files to `output/tables/raw_file_checksums.csv` on every run.

Zillow and FRED files are updated over time, so a later download can have a different checksum; the row counts and checkpoint numbers are the main check.

---

## Bank squeeze project sources (earlier topic, kept for the record)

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
