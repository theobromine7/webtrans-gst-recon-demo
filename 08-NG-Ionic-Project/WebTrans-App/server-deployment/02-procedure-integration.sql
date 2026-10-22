-- Integration fragments, NOT a replacement stored procedure or standalone deployment.
-- Actual API/procedure source was not supplied. Paste into existing authorized transaction
-- AFTER existing graph insert/update/delete logic. Retain existing filters and status rules.
-- @GdmHeadRowId and @DrsHeadRowId refer to the existing transaction's saved head identities.

-- GDM entry loading: add this to the EXISTING CN-grouped detail projection:
-- SUM(ISNULL(gdmDetail.Scanned_QTY,0)) AS ScannedQty
-- Retain the existing LrQuantity projection and its grouping/join/active-detail predicates.
-- GDM head projection: gdmHead.Scanned_Total_QTY AS ScannedTotalQty
-- DRS detail projection: tsDetail.Scanned_QTY AS ScannedQty
-- DRS head projection: tsHead.Scanned_Total_QTY AS ScannedTotalQty
-- New head/detail/empty-record mappings initialize the properties to integer zero.

-- IMPORTANT: tbl_gdm_details has one row per LR ITEM, not one row per CN.
-- Convert GdmScreenDetail.ScannedQty to the underlying item rows BEFORE ORM save.
-- Use PackageScanSaveMapping.cs, or equivalent existing converter logic.
-- Never copy the entire CN ScannedQty onto every item row: it inflates the total.
-- On edits, map SUM(item Scanned_QTY) back to the screen CN ScannedQty.

-- Inside the existing GDM save transaction, after physical deletes have completed:
UPDATE h SET Scanned_Total_QTY = COALESCE((
 SELECT SUM(d.Scanned_QTY) FROM dbo.tbl_gdm_details d
 WHERE d.gdm_det2gdm_head=h.row_id
 -- Retain existing active/non-deleted predicate if the backend uses soft deletes.
),0)
FROM dbo.tbl_gdm_head h WHERE h.row_id=@GdmHeadRowId;

-- Inside the existing DRS save transaction, after physical deletes have completed:
UPDATE h SET Scanned_Total_QTY = COALESCE((
 SELECT SUM(d.Scanned_QTY) FROM dbo.TBL_TEMPOSHEET_DET d
 WHERE d.ts_det2ts_head=h.row_id
 -- Retain existing active/non-deleted predicate if the backend uses soft deletes.
),0)
FROM dbo.TBL_TEMPOSHEET_HEAD h WHERE h.row_id=@DrsHeadRowId;

-- Preserve current quantity source/eligibility/permission rules on save.
-- Reject negative counts, counts greater than existing CN quantity, duplicate CN groups,
-- and non-integral package quantities. Compute header totals server-side; distrust client totals.
-- Return refreshed DataEntity including ScannedQty, ScannedTotalQty and LrQuantity.
-- Existing mappings must include fields on BOTH new and edit entry paths and GetLRData.
