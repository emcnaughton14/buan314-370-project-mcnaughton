# Data audit (Part 5, Prompt 5.1)

Made by `scripts/02_audit_data.R` on 2026-12-10. Read-only: nothing was changed or dropped.
File audited: `data/processed/bank_quarter_fdic.csv` (244,615 rows, 54 columns, 6,600 banks). It is the FDIC download plus the columns added by script 01; no rows were removed by script 01.

## Every column

| Column | Type | % missing | Distinct | Min | Median | Mean | Max | Most common (count) |
|---|---|---|---|---|---|---|---|---|
| CERT | numeric | 0 | 6600 | 14 | 16,340 | 21,090 | 91,410 |  |
| REPDTE | character | 0 | 47 |  |  |  |  | 20150331 (6496); 20150630 (6425); 20150930 (6345); 20151231 (6255); 20160331 (6193) |
| NAME | character | 0 | 6314 |  |  |  |  | FIRST STATE BANK (2443); FARMERS STATE BANK (1598); PEOPLES BANK (1343); FARMERS&MERCHANTS BANK (1167); CITIZENS STATE BANK (1109) |
| CITY | character | 0 | 3578 |  |  |  |  | NEW YORK (2389); CHICAGO (1674); WILMINGTON (1228); LOS ANGELES (1117); DALLAS (982) |
| STALP | character | 0.02 | 55 |  |  |  |  | TX (19660); IL (19283); MN (13057); IA (12673); MO (11392) |
| BKCLASS | character | 0 | 8 |  |  |  |  | NM (139347); N (37424); SM (35461); SB (13660); SI (13455) |
| SPECGRP | numeric | 0 | 9 | 1 | 4 | 4.239 | 9 |  |
| ASSET | numeric | 0 | 212003 | 200 | 260,200 | 4,060,000 | 4,175,000,000 |  |
| LNLSGR | numeric | 0 | 196070 | 0 | 162,700 | 2,138,000 | 1,608,000,000 |  |
| LNRERES | numeric | 0 | 133553 | 0 | 40,500 | 502,100 | 336,800,000 |  |
| LNRERSFM | numeric | 0.33 | 126255 | 0 | 34,940 | 429,000 | 318,000,000 |  |
| LNRELOC | numeric | 0 | 50207 | 0 | 1,978 | 65,610 | 73,260,000 |  |
| LNRS5T15 | numeric | 0.33 | 64987 | 0 | 5,082 | 108,800 | 88,360,000 |  |
| LNRSOV15 | numeric | 0.33 | 70043 | 0 | 2,765 | 199,800 | 189,200,000 |  |
| SC | numeric | 0 | 138294 | 0 | 45,260 | 910,000 | 941,800,000 |  |
| SCHA | numeric | 0 | 44300 | 0 | 0 | 311,700 | 683,100,000 |  |
| SCHF | numeric | 0 | 44530 | 0 | 0 | 291,400 | 678,100,000 |  |
| SCAA | numeric | 0 | 132162 | 0 | 39,860 | 609,300 | 560,200,000 |  |
| SCAF | numeric | 0 | 130837 | 0 | 38,930 | 596,700 | 549,000,000 |  |
| SCMTGBK | numeric | 0.33 | 91935 | 0 | 11,360 | 507,800 | 642,400,000 |  |
| DEP | numeric | 0 | 204786 | 0 | 218,100 | 3,195,000 | 2,901,000,000 |  |
| DEPDOM | numeric | 0 | 204751 | 0 | 217,900 | 2,917,000 | 2,285,000,000 |  |
| DEPINS | numeric | 0 | 194831 | -5,264 | 166,000 | 1,703,000 | 1,245,000,000 |  |
| DEPUNA | numeric | 14.91 | 38530 | 0 | 0 | 1,454,000 | 1,437,000,000 |  |
| OTHBOR | numeric | 0 | 46872 | 0 | 2,000 | 202,400 | 283,900,000 |  |
| OTHBFHLB | numeric | 0.33 | 37499 | 0 | 980 | 92,270 | 77,160,000 |  |
| FREPP | numeric | 0 | 29948 | 0 | 0 | 64,280 | 259,300,000 |  |
| EDEP | numeric | 0.33 | 27155 | -195,000 | 693 | 19,240 | 53,100,000 |  |
| EINTEXP | numeric | 0.33 | 29112 | -159,000 | 791 | 24,940 | 74,800,000 |  |
| INTEXPY | numeric | 0 | 240599 | -0.4176 | 0.5826 | 0.837 | 17.29 |  |
| INTINCY | numeric | 0 | 243397 | -0.296 | 4.328 | 4.457 | 1,125 |  |
| NIMY | numeric | 0 | 243392 | -1.691 | 3.562 | 3.619 | 1,125 |  |
| EQ | numeric | 0.33 | 111661 | -141,700 | 27,620 | 419,800 | 341,600,000 |  |
| RBC1AAJ | numeric | 0 | 243720 | -6.197 | 10.53 | 12.66 | 4,473 |  |
| RBCRWAJ | numeric | 0 | 196410 | -11.14 | 14.77 | 22.87 | 74,280 |  |
| ROA | numeric | 0 | 243635 | -61.46 | 0.9908 | 1.271 | 562.3 |  |
| NETINC | numeric | 0.33 | 36244 | -2,607,000 | 1,362 | 27,650 | 52,500,000 |  |
| report_date | Date | 0 | 47 |  |  |  |  | 2015-03-31 (6496); 2015-06-30 (6425); 2015-09-30 (6345); 2015-12-31 (6255); 2016-03-31 (6193) |
| year | numeric | 0 | 12 | 2,015 | 2,020 | 2,020 | 2,026 |  |
| quarter | numeric | 0 | 4 | 1 | 2 | 2.462 | 4 |  |
| size_group | character | 0 | 4 |  |  |  |  | 1 Under $1B (202069); 2 $1B-$10B (35654); 3 $10B-$100B (5452); 4 Over $100B (1440) |
| unrealized_htm | numeric | 0 | 17829 | -131,600,000 | 0 | -20,350 | 11,850,000 |  |
| unrealized_afs | numeric | 0 | 42219 | -24,560,000 | -42 | -12,660 | 9,464,000 |  |
| unrealized_total | numeric | 0 | 45246 | -135,400,000 | -78 | -33,010 | 19,440,000 |  |
| unrealized_pct_equity | numeric | 0.33 | 231372 | -479,900 | -0.3699 | -10.36 | 336,400 |  |
| mortgage_pct_assets | numeric | 0 | 236724 | 0 | 15.62 | 18.83 | 97.93 |  |
| long_mortgage_pct_assets | numeric | 0.33 | 226197 | 0 | 3.693 | 8.34 | 88.69 |  |
| deposits_pct_assets | numeric | 0 | 242023 | 0 | 85.49 | 82.66 | 107.7 |  |
| borrowing_pct_assets | numeric | 0 | 159159 | 0 | 1.667 | 3.787 | 94.15 |  |
| insured_pct_domestic_deposits | numeric | 1.04 | 240387 | -64.37 | 79.66 | 77.09 | 769.5 |  |
| uninsured_reported | logical | 0 | 2 |  |  |  |  | FALSE (202216); TRUE (42399) |
| nim_4q_ahead | numeric | 10.59 | 217634 | -1.691 | 3.561 | 3.623 | 1,125 |  |
| roa_4q_ahead | numeric | 10.59 | 217831 | -55.83 | 1.008 | 1.301 | 562.3 |  |
| loss_next4q | numeric | 10.59 | 2 | 0 | 0 | 0.04517 | 1 |  |

## Problems found (counts)

The limits used (for example NIM above 20%) are flags for looking at rows, not decisions.

| ID | Problem | Rows | % of rows |
|---|---|---|---|
| P01 | Duplicated identifier (same CERT and REPDTE twice) |       0 | 0 |
| P02 | State code (STALP) missing |      47 | 0.02 |
| P03 | Equity capital (EQ) zero or negative, so ratios divided by EQ make no sense |     223 | 0.09 |
| P04 | Equity capital (EQ) missing (mostly foreign-bank branches OI and noninsured NC) |     799 | 0.33 |
| P05 | Unrealized securities gain/loss bigger than 100% of equity (either direction) |   3,605 | 1.47 |
| P06 | Net interest margin (NIMY) above 20% or below 0% |     299 | 0.12 |
| P07 | Cost of funds (INTEXPY) below 0% |      29 | 0.01 |
| P08 | Return on assets (ROA) above 20% or below -20% |   1,192 | 0.49 |
| P09 | Leverage ratio (RBC1AAJ) above 100% or below 0% |     415 | 0.17 |
| P10 | Insured share of domestic deposits above 100% or below 0% |     899 | 0.37 |
| P11 | Deposits bigger than total assets (deposits_pct_assets above 100%) |      80 | 0.03 |
| P12 | Long-term mortgages bigger than all home mortgages (long_mortgage_pct_assets > mortgage_pct_assets) |      14 | 0.01 |
| P13 | Uninsured deposits (DEPUNA) shown as 0 or blank by a bank under $1B (not required to report, so 0 is not a real zero) | 201,558 | 82.4 |
| P14 | Quarter outside the stated period 2015 Q1 to 2026 Q3 |       0 | 0 |
| P15 | Quarter before the study period chosen on 2026-12-09 (2019 Q1 onward); kept in the file, not a data error |  95,503 | 39.04 |

## Three example rows per problem

**P01**: no rows.

**P02** State code (STALP) missing (47 rows)

| CERT | REPDTE | NAME | CITY | STALP | BKCLASS |
|---|---|---|---|---|---|
| 25927 | 20150331 | BANCO DE LA NACION ARGENTINA | BUENOS AIRES | NA | NC |
| 25927 | 20150630 | BANCO DE LA NACION ARGENTINA | BUENOS AIRES | NA | NC |
| 25927 | 20150930 | BANCO DE LA NACION ARGENTINA | BUENOS AIRES | NA | NC |

**P03** Equity capital (EQ) zero or negative, so ratios divided by EQ make no sense (223 rows)

| CERT | REPDTE | NAME | ASSET | EQ | unrealized_pct_equity |
|---|---|---|---|---|---|
| 41 | 20220930 | PHENIX-GIRARD BANK | 263663 | -7566 | 603.9783 |
| 41 | 20221231 | PHENIX-GIRARD BANK | 265342 | -8395 | 550.6373 |
| 41 | 20230331 | PHENIX-GIRARD BANK | 266950 | -2095 | 2054.0334 |

**P04** Equity capital (EQ) missing (mostly foreign-bank branches OI and noninsured NC) (799 rows)

| CERT | REPDTE | NAME | BKCLASS | ASSET | EQ |
|---|---|---|---|---|---|
| 25927 | 20150331 | BANCO DE LA NACION ARGENTINA | NC | 303985 | NA |
| 25927 | 20150630 | BANCO DE LA NACION ARGENTINA | NC | 376910 | NA |
| 25927 | 20150930 | BANCO DE LA NACION ARGENTINA | NC | 230927 | NA |

**P05** Unrealized securities gain/loss bigger than 100% of equity (either direction) (3605 rows)

| CERT | REPDTE | NAME | ASSET | EQ | unrealized_total | unrealized_pct_equity |
|---|---|---|---|---|---|---|
| 35 | 20220930 | AUBURNBANK | 1041913 | 57559 | -60992 | -105.9643 |
| 35 | 20230930 | AUBURNBANK | 1030185 | 59750 | -65448 | -109.5364 |
| 41 | 20220630 | PHENIX-GIRARD BANK | 268241 | 1740 | -35674 | -2050.2299 |

**P06** Net interest margin (NIMY) above 20% or below 0% (299 rows)

| CERT | REPDTE | NAME | ASSET | NIMY | INTINCY | INTEXPY |
|---|---|---|---|---|---|---|
| 8283 | 20200331 | LEAD BANK | 411407 | 24.8514168 | 25.450368 | 0.5989507 |
| 8283 | 20200630 | LEAD BANK | 456021 | 20.7355411 | 21.232389 | 0.4968480 |
| 8681 | 20260331 | LAMONT BANK OF ST JOHN | 53579 | -0.4353456 | 1.215965 | 1.6513107 |

**P07** Cost of funds (INTEXPY) below 0% (29 rows)

| CERT | REPDTE | NAME | ASSET | INTEXPY | EINTEXP |
|---|---|---|---|---|---|
| 14 | 20210331 | STATE STREET BANK&TRUST CO | 313281000 | -0.02822102 | -18000 |
| 14 | 20210630 | STATE STREET BANK&TRUST CO | 322958000 | -0.03036083 | -39000 |
| 14 | 20210930 | STATE STREET BANK&TRUST CO | 319439000 | -0.03063082 | -59000 |

**P08** Return on assets (ROA) above 20% or below -20% (1192 rows)

| CERT | REPDTE | NAME | ASSET | ROA | NETINC |
|---|---|---|---|---|---|
| 1250 | 20180331 | GUNNISON VALLEY BANK | 69721 | -34.25899 | -6244 |
| 1596 | 20150331 | COMERICA B&T NA | 50042 | 20.86151 | 2657 |
| 1596 | 20150630 | COMERICA B&T NA | 52864 | 24.52651 | 6326 |

**P09** Leverage ratio (RBC1AAJ) above 100% or below 0% (415 rows)

| CERT | REPDTE | NAME | ASSET | EQ | RBC1AAJ |
|---|---|---|---|---|---|
| 1596 | 20180331 | COMERICA B&T NA | 62559 | 59788 | 101.0344 |
| 1596 | 20180630 | COMERICA B&T NA | 67708 | 66288 | 100.8972 |
| 1596 | 20180930 | COMERICA B&T NA | 71979 | 71232 | 100.6258 |

**P10** Insured share of domestic deposits above 100% or below 0% (899 rows)

| CERT | REPDTE | NAME | DEPINS | DEPDOM | insured_pct_domestic_deposits |
|---|---|---|---|---|---|
| 1612 | 20180930 | SHERWOOD COMMUNITY BANK | 43332 | 42478 | 102.0105 |
| 1986 | 20160930 | COMMERCIAL STATE BANK | 42252 | 41542 | 101.7091 |
| 1986 | 20190630 | COMMERCIAL STATE BANK | 41579 | 41111 | 101.1384 |

**P11** Deposits bigger than total assets (deposits_pct_assets above 100%) (80 rows)

| CERT | REPDTE | NAME | ASSET | DEP | deposits_pct_assets |
|---|---|---|---|---|---|
| 41 | 20221231 | PHENIX-GIRARD BANK | 265342 | 266874 | 100.5774 |
| 41 | 20230930 | PHENIX-GIRARD BANK | 256781 | 258985 | 100.8583 |
| 2157 | 20220630 | FIRST STB OF RANDOLPH COUNTY | 88933 | 89578 | 100.7253 |

**P12** Long-term mortgages bigger than all home mortgages (long_mortgage_pct_assets > mortgage_pct_assets) (14 rows)

| CERT | REPDTE | NAME | LNRERES | LNRS5T15 | LNRSOV15 |
|---|---|---|---|---|---|
| 1165 | 20250331 | FIRST BANK OF OKARCHE | 4662 | 972 | 3691 |
| 1165 | 20250930 | FIRST BANK OF OKARCHE | 4394 | 1160 | 3235 |
| 6156 | 20180331 | FARMERS STATE BANK | 438 | 179 | 260 |

**P13** Uninsured deposits (DEPUNA) shown as 0 or blank by a bank under $1B (not required to report, so 0 is not a real zero) (201558 rows)

| CERT | REPDTE | NAME | ASSET | DEPUNA | uninsured_reported |
|---|---|---|---|---|---|
| 35 | 20150331 | AUBURNBANK | 791058 | 0 | FALSE |
| 35 | 20150630 | AUBURNBANK | 807062 | 0 | FALSE |
| 35 | 20150930 | AUBURNBANK | 818818 | 0 | FALSE |

**P14**: no rows.

**P15** Quarter before the study period chosen on 2026-12-09 (2019 Q1 onward); kept in the file, not a data error (95503 rows)

| CERT | REPDTE | NAME |
|---|---|---|
| 14 | 20150331 | STATE STREET BANK&TRUST CO |
| 14 | 20150630 | STATE STREET BANK&TRUST CO |
| 14 | 20150930 | STATE STREET BANK&TRUST CO |

## Types and documentation

- `REPDTE` (quarter-end date) is stored as text `YYYYMMDD`; `report_date` holds the same date as a real date.
- `CERT` is a bank ID number. It is stored as a number but is a label, not an amount.
- `SPECGRP` is an FDIC category code (1 to 9) stored as a number. Its meanings are in the FDIC field definitions (risview_properties.yaml); not yet written into our codebook.
- `size_group` uses the old four tiers. The three tiers chosen on 2026-12-09 (under $1B, $1B-$10B, over $10B) are not built yet.
- Columns built by script 01 (`unrealized_*`, `*_pct_*`, `uninsured_reported`, `nim_4q_ahead`, `roa_4q_ahead`, `loss_next4q`, `size_group`, `report_date`, `year`, `quarter`) are not FDIC fields; they are defined in documentation/bank_data_dictionary.md.
