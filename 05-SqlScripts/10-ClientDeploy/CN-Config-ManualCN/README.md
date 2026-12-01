# CN page: configurable defaults, configurable mandatory fields, manual CN fix (2026-10-24)

## Root causes

**Manual CN number overwritten.** `lgt_sp_postSaveLrEntity` decided "manual or not" with
`JSON_VALUE(@sJsonEntity, '$.LrHead.IsManualCN')` and read the number from `'$.LrHead.LrId'`.
`LrDataAccess.saveEntityGraphByOrm` serializes the entity with Newtonsoft, so the property is `lrHead`
(lower-case l). JSON paths are case-sensitive, so both values were always NULL. The SP then ran
`lgt_sp_GetSeriesNumber_LR` and replaced the typed number with a series number. The `@sIsManualCN`
parameter that .NET already passes was never used. Every row with `iscnManual = 1` (CTS 3, A3 2)
carried a series number. All four databases had the bug.

**Hard-coded defaults.** `cnentry.page.ts` set Billing Type = TBB, GC Type ~ SPECIALLOAD,
Collection / Delivery Type ~ GODOWN, Transport Mode = SURFACE and item Packing = Boxes, Unit = KG
in code, matching by option text. Payable By was forced empty.

**Mandatory rules.** The red `*` came from `[required]="true"` in the HTML and `*` in some labels;
save checked a separate hard-coded list (`validateForm`, `ValidationsForDetails`). Nothing on the
backend. Payment Mode, CC Type, Tariff Type and a second Vehicle Type also carried
`[required]="true"`, but they are inside HTML comments and not rendered.

## Configuration (tbl_app_config_var, STRING, read through rwf_sp_getAppVariables)

Field keys are listed in `08-NG-Ionic-Project/WebTrans-App/src/app/domain/operations/CN/cnentry/cn-field-config.ts`
(`CN_FIELDS`). Header: ToBranch, PayableBy, Consignor, CollectionArea (From Location), Consignee,
DeliveryArea (To Location), Customer (Billing Party), VehicleNo, VehicleType, LrType (GC Type),
CollectionType, DeliveryType, PaymentType (Billing Type), TransportMode, EwayBillNumber.
Item: PartNo, ItemDescription, PackingType, GeneralUnits, ItemQty, ItemActualWeight,
ItemChargedWeight, InvoiceNo, InvoiceAmount.

### CN_default_Val_mob
JSON object: field key -> default, applied to a new CN and to each new item line.
- Dropdown fields: a string matched by option Code, then Text, then RefText (elm_ref); case, spaces,
  `_` and `-` ignored. Code and Text are both filled from the matched option.
- Lookup fields (branch, party, vehicle): `{"Code": "...", "Text": "..."}`.
- Text / number fields: the value.
- A value with no match in that database is skipped (field stays empty) and logged to the console.
- Missing or invalid JSON: no defaults; the page still loads.

```json
{"PaymentType":"TBB","LrType":"SPECIALLOAD","CollectionType":"GODOWN","DeliveryType":"GODOWN",
 "TransportMode":"SURFACE","PackingType":"Boxes","GeneralUnits":"KG"}
```

### CN_mandatory_flds_mob
JSON array of field keys. The same list drives the red `*` (lookups and input labels) and the save
checks (header and item). Missing or invalid JSON: the built-in list (`CN_FALLBACK_MANDATORY`),
which is the page's rule set before this change.

Extra key `ItemDetails` = the CN needs at least one item line ("Please select at least one item.",
red `*` on "Item details"). Remove it for a client that saves CNs without items; the API and
`lgt_sp_postSaveLrEntity` accept a CN with no item lines (tested on CTS, `2600400134`).
`ALL_add_ItemDetails_mandatory.sql` added the key to the four seeded lists (applied 2026-10-24).

Other save rules are fixed in code, not configurable: charged weight >= actual weight (CN and
Short GC), manual CN number not blank and not a duplicate, expected collection date not in the past
(new CN), CN date not in the future (API).

```json
["ItemDetails","ToBranch","PayableBy","Consignor","CollectionArea","Consignee","DeliveryArea","Customer","LrType",
 "CollectionType","DeliveryType","PaymentType","TransportMode","PartNo","ItemDescription",
 "PackingType","GeneralUnits","ItemQty","ItemActualWeight"]
```

## Changes

| Layer | File | Change |
|---|---|---|
| Angular | `cnentry/cn-field-config.ts` (new) | Field registry, parsing, default resolution, empty check |
| Angular | `cnentry/cnentry.page.ts` | Loads both app vars; hard-coded defaults removed; `validateForm` / `ValidationsForDetails` read the config; `isRequired()` / `reqMark()`; save blocks a manual CN with no number |
| Angular | `cnentry/cnentry.page.html` | `[required]="isRequired('Key')"` on lookups, `[label]="'X' + reqMark('Key')"` on inputs (commented-out blocks untouched) |
| .NET | `LogisticsCoreApi/DataServices/Transactions/Lr/LrDataAccess.cs` | Pre-save: a manual CN number that already exists returns "CN No X already exists" (lr_id is UNIQUE on all 4 DBs, the insert used to fail with a raw SQL error). The entity JSON put into the post-save SQL literal now doubles apostrophes. |
| .NET | `LogisticsCoreApi/DataModel/RafaiWFOrm/Transactions/Lr/LrDataModel.cs` | `LrHead.IsFromApp` (`int?`, column `IsFromApp`) added and listed in `update-ignore`. The app always sent `IsFromApp = 1` on a new CN, but the model had no such property, so it was dropped and stored NULL. Insert-only, so editing a CN (which sends null) keeps the value. |
| SQL | `SWAYAMBHUUAT_A3UAT_lr_head_IsFromApp.sql` | Adds `tbl_lr_head.IsFromApp int null` on Swayambhu and A3 (CTS / Onkar already have it). Required before the new API serves those clients, or every CN insert fails. Applied 2026-10-24. |
| Angular | `cnentry.page.ts` / `.html` / `.scss` | Charged weight >= actual weight: numeric compare in the add-item sheet (the old string compare accepted "9" vs "10"); item cards copy actual into charged while charged is empty or equal to the old actual; a lower charged weight is outlined red with "Must be >= weight"; save is blocked naming the item. |
| Angular | `ShortGC/short-gcentry/short-gcentry.page.ts` / `.html` / `.scss` | Same charged-weight rule on Short GC. The main form had no Charged Weight field and the edit path never copied it, so Short GCs saved charged weight NULL (or stale, e.g. 2615702176: 1 vs 2). Added a Charged Weight field under Weight (follows Weight, may be raised), red outline + message when below, save blocked, value now saved on new and edited GCs; older GCs with no charged weight show the weight when opened. |
| SQL | `lgt_sp_postSaveLrEntity` | `@IsManualCN = isnull(@sIsManualCN, 0)`; typed number read from `tbl_lr_head.lr_id` of the saved row; duplicate check (raiserror) when manual. Auto numbering unchanged. |

Exact SP change (manual block):
```sql
-- was: SELECT @IsManualCN = JSON_VALUE(@sJsonEntity, '$.LrHead.IsManualCN'), @ManualLrId = JSON_VALUE(@sJsonEntity, '$.LrHead.LrId');
SELECT @IsManualCN = isnull(@sIsManualCN, 0), @ManualLrId = ltrim(rtrim(lr_id)) FROM tbl_lr_head WHERE row_id = @nNewLrRowId;
...
set @sNewLrId = @ManualLrId;
if exists (select 1 from tbl_lr_head with (nolock) where lr_id = @sNewLrId and row_id <> @nNewLrRowId)
begin
    raiserror('CN No %s already exists. Enter a different CN number.', 16, 1, @sNewLrId);
    return;
end
```

## Scripts in this folder (run with `sqlcmd -I`)

Each `*_lgt_sp_postSaveLrEntity.sql` was generated from that database's own live definition; only the
manual block differs (A3 already had the duplicate check).

Each `*_app_vars.sql` is SET-OR-UPDATE: it inserts the two variables when missing and otherwise
updates them to the values at the top of the script, so re-running always leaves exactly those
values. Edit the two values there to change a client and run it again.

| Client | CN_default_Val_mob | CN_mandatory_flds_mob |
|---|---|---|
| CTS, ONKARTEST | TBB, SPECIALLOAD, GODOWN (collection + delivery), SURFACE, Boxes, KG | ItemDetails + the 18 page fields |
| SWAYAMBHUUAT | same as CTS but Billing Type **To Pay** | same as CTS |
| A3UAT | same, without DeliveryType (A3 has no GODOWN delivery type) | without ToBranch, ItemDetails, DeliveryType (A3 saves CNs with no To Branch, no items, no Delivery Type) |

| DB | app vars | SP | Notes |
|---|---|---|---|
| Webtrans_NG_CTS | applied | applied | Tested in the app (below) |
| WEBTRANS_ONKARTEST | applied | applied | Same defaults as CTS |
| WEBTRANS_SWAYAMBHUUAT | applied | applied | Same defaults as CTS |
| WEBTRANS_A3UAT | applied | applied | No DeliveryType default: A3 has no GODOWN delivery type (it was always blank there) |

Onkar / Swayambhu / A3: scripts ran without errors and `rwf_sp_getAppVariables` returns both values;
the app flow has not been exercised on them yet.

## CTS test results (2026-10-24, local API on CTS, Ionic dev server)

- Defaults from config fill Code and Text (TBB 268435462, SPECIALLOAD 268435541, GODOWN, SURFACE 999539194, Boxes, Kg); Payable By empty.
- Changed config (LOCAL DELIVERY, ItemQty 5, unknown key, Vehicle No + Invoice No mandatory, Consignee optional): page followed it on reload; unconfigured fields empty; unknown key ignored; red marks and save checks both followed (Vehicle No, Invoice No, Item Qty < 1 rejected; Consignee empty accepted).
- Invalid JSON in both vars: page loads, no defaults, built-in mandatory list, console warnings.
- Manual CN `CLD-2410-01`: saved as typed (`iscnManual = 1`); reopened, edited, re-saved, number kept.
- Same manual number again: "CN No CLD-2410-01 already exists. Enter a different CN number."; nothing saved.
- Manual on with blank number: "Please enter the manual CN number."
- Manual off: series number `2600400130`.
- Item description `Kumar's wheat`: saved (`2600400131`).
- IsFromApp: new CN `2600400132` saved with `IsFromApp = 1`; edited and re-saved, still 1.
- Charged weight: typing actual 1 -> 15 -> 150 on the card left charged at 150; charged 100 outlined red and save blocked ("Charged weight cannot be less than the actual weight (Wheat)", no API call); actual changed to 160 with charged 200 kept 200; saved 160 / 200.
- Short GC: Weight 5 -> 50 put 50 in Charged Weight; 40 flagged and save blocked (no API call); saved `2600400133` as 55 / 70; reopened (55 / 70 shown), Weight 80 blocked, Weight 60 saved 60 / 70.
- Not tested: Indent -> CN flow, Short GC page (has the same manual toggle, not changed here), hosted API.
