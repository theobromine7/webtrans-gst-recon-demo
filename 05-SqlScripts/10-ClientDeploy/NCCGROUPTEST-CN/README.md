# NCCGROUPTEST - Ionic CN page (2026-10-27)

WEBTRANS_NCCGROUPTEST is an NG-model database (compatibility 130, LAR linked to LHS/LR, sequences
`seq_lr_head` etc. present). Most of the CN page's database objects were already there (several
redeployed 2026-10-23 / 10-26): all 10 lookup configs and their SPs, the fixed e-way resolve SP, the NG
`lgt_sp_CRUD_OPERATION_CANCEL_DELETE`, `lgt_sp_postSaveLrEntity` with the manual-CN fix and duplicate
check, `tbl_lr_head.IsFromApp`, `s_legacy_session_data` as varchar(max), every CN column CTS has, and
RCPL (268435584) with a role, 21 branches and the CN menu entry.

## Numbering: same as NCC LRs today

All NCC branches book on PREPRINTED stationery (`vw_getseriesdetails`: PREPRINTED / ALFANUM) and every
NCC LR number is typed (`2285132`, `YASH748`, `DLC2550035`, ...). NCC's NG series SP
`lgt_sp_GetSeriesNumber_LR` (`tbl_num_sch_forlr`) has never issued a number (table empty). So the CN
number is typed as well:

- `CN_default_Val_mob` has `"IsManualCN": true`: a new CN opens in manual mode.
- `CN_mandatory_flds_mob` has `"ManualCN"`: the typed number is compulsory, the Is Manual CN toggle is
  locked on, and no auto-numbering happens. A blank number is refused in the app; a number already used
  is refused by the API and by `lgt_sp_postSaveLrEntity` (lr_id is UNIQUE).

Both keys are generic: any client can use them (see `cn-field-config.ts`).

## Scripts for NCC (run with `sqlcmd -I` on WEBTRANS_NCCGROUPTEST; both applied 2026-10-27)

| Order | Script | What |
|---|---|---|
| 1 | `../CN-Config-ManualCN/NCCGROUPTEST_app_vars.sql` | Set-or-update CN defaults (CTS values + `IsManualCN`) and mandatory list (CTS list + `ManualCN`) |
| 2 | `../CN-PartySearch-GST/NCCGROUPTEST_party_search_gst.sql` | Consignor / consignee lookups search by GSTIN too (NCC keeps 1,513 GSTINs in TBL_BUS_CUST_GST_STATUS vs 120 in billing_party_gst_no) |

| 3 | `../CN-IonicAccess/NCCGROUPTEST_cn_page_access.sql` | Page access: CN + Short GC (list + entry) under "Mobile Booking", assigned to RCPL's role (Admin 268435456). NCC's RCPL had only LHS Approval. Other users' roles: web Manage Role screen. Sign in again after running. |

`CN-IonicAccess/` has the same script for every client (CTS, ONKARTEST, SWAYAMBHUUAT, A3UAT, NCCGROUPTEST);
on the first four it changes nothing (pages and grants were already there).

Not needed on NCC (already present): IsFromApp column, cancel SP, post-save manual fix, e-way fix.

## Client defaults (CN_default_Val_mob)

`{"IsManualCN":true,"PaymentType":"TBB","LrType":"SPECIALLOAD","CollectionType":"GODOWN","DeliveryType":"GODOWN","TransportMode":"SURFACE","PackingType":"Boxes","GeneralUnits":"KG"}`
All options exist on NCC (TBB 268435462, SPECIALLOAD 268435541, GODOWN 268435456 / 268435460,
SURFACE 268436083, Boxes 268435560, Kg 268435587).
