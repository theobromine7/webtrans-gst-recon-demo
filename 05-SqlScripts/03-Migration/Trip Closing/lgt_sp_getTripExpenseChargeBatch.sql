SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/*
    Returns the expense rows belonging to the selected Trip + LHS/TS document,
    followed by every charge head configured in TRIPENTRY.

    Existing storage remains unchanged: one row in
    TBL_TRIP_EXPENSE_DETAILS for each saved charge-head amount.
*/
CREATE OR ALTER PROCEDURE dbo.lgt_sp_getTripExpenseChargeBatch
    @nEntityRowId int = -1
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @nTripRowId int = NULL;
    DECLARE @nLhsRowId int = NULL;
    DECLARE @nDocTypeRowId int = NULL;
    DECLARE @nDocRowId int = NULL;

    IF ISNULL(@nEntityRowId, -1) > 0
    BEGIN
        SELECT
            @nTripRowId = trip_id2trip_head,
            @nLhsRowId = lhs_id2lhs_head,
            @nDocTypeRowId = Doc_Type2app_list,
            @nDocRowId = Doc_Id
        FROM dbo.TBL_TRIP_EXPENSE_DETAILS WITH (NOLOCK)
        WHERE row_id = @nEntityRowId;
    END;

    -- Result set 1: existing records in the same Trip + document group.
    SELECT e.row_id
    FROM dbo.TBL_TRIP_EXPENSE_DETAILS e WITH (NOLOCK)
    WHERE @nTripRowId IS NOT NULL
      AND e.trip_id2trip_head = @nTripRowId
      AND
      (
          (@nDocRowId IS NOT NULL
           AND e.Doc_Id = @nDocRowId
           AND ISNULL(e.Doc_Type2app_list, -1) = ISNULL(@nDocTypeRowId, -1))
          OR
          (@nDocRowId IS NULL AND e.lhs_id2lhs_head = @nLhsRowId)
      )
      AND ISNULL(e.IsExcluded, 0) = 0
    ORDER BY e.charge2charge_head, e.row_id;

    -- Result set 2: available expense charge heads.
    SELECT DISTINCT
        ch.row_id AS ChargeHeadRowId,
        ch.title AS ChargeHeadTitle
    FROM dbo.tbl_chrg_tmpl_def t WITH (NOLOCK)
    INNER JOIN dbo.tbl_chrg_tmpl_det d WITH (NOLOCK)
        ON d.chrg_tmpl_det2chrg_tmpl_def = t.row_id
    INNER JOIN dbo.TBL_CHRG_HEAD ch WITH (NOLOCK)
        ON ch.row_id = d.chrg_tmpl_det2chrg_head
    WHERE t.tml_id = 'TRIPENTRY'
    ORDER BY ch.title;
END;
GO
