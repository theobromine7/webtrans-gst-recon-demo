# CN consignor / consignee lookup: search by GST No (2026-10-27)

The CN page's Consignor and Consignee lookups (combo configs `selectparty_consignor` /
`selectparty_consignee`) call `lgt_sp_Select_ConsignorParty` and `lgt_sp_SelectConsigneeParty`.
Both matched the typed text against the party name only.

## Change

- **SQL (both SPs, all 4 DBs):** the search text, without `%` and spaces, is also matched against the
  party's GSTIN when it has at least 4 characters and contains a digit. Plain name searches are
  therefore unchanged. A GSTIN can be in two places, and both are searched:
  - `tbl_bus_cust.billing_party_gst_no`
  - `TBL_BUS_CUST_GST_STATUS.gstcust_no` (state-wise GSTINs, linked by `gst_no2buscust`). The legacy DBs
    keep almost all GSTINs here: Swayambhu 6,982 vs 3 in `billing_party_gst_no`; A3 1,621 vs 530.

  New output column `GstNo`: the GSTIN that matched, else `billing_party_gst_no`, else the party's first
  state GSTIN. `BillingPartyGstNo` is unchanged.
- **Angular:** both lookups show `GstNo` (or `BillingPartyGstNo`) and the area under each party name
  (`partySubtitle` in `cnentry.page.ts`). The sheet's search box reads "Search name or GST No"
  (new optional `searchPlaceholder` input on `app-lookup-field`).

## Scripts (run with `sqlcmd -I`; ALTER, safe to re-run)

Each was generated from that database's live definitions, so client differences are kept: the
Swayambhu / A3 consignee SP keeps its active `party_belongsto_customer` filter, which CTS / Onkar
have commented out.

| DB | Script | Applied |
|---|---|---|
| Webtrans_NG_CTS | `CTS_party_search_gst.sql` | 2026-10-27 |
| WEBTRANS_ONKARTEST | `ONKARTEST_party_search_gst.sql` | 2026-10-27 |
| WEBTRANS_SWAYAMBHUUAT | `SWAYAMBHUUAT_party_search_gst.sql` | 2026-10-27 |
| WEBTRANS_A3UAT | `A3UAT_party_search_gst.sql` | 2026-10-27 |

## Verified (SP level, each DB, the way the app calls them)

- Name search `%sha%` returns the same consignor row count before and after: CTS 507, Onkar 125, Swayambhu 662, A3 138.
- A full GSTIN and an 8-character fragment from `TBL_BUS_CUST_GST_STATUS` find the party in both lookups, with
  `GstNo` set to that GSTIN.
- Several parties can share one GSTIN (Onkar 20, A3 32 for one number); all of them are listed.
- The consignee list still excludes SBP parties (`is_sbp = 1`), by name or by GST; that is existing behaviour.
- Not yet tested in the app UI: the local API was on another client DB at the time.
