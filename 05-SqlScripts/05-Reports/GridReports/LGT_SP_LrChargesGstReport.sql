/* ---------------------------------------------------------------------------
   SP_LrChargesGstReport
   Test:
     EXEC SP_LrChargesGstReport '', '', '', '01/01/2026', '31/12/2026'
     EXEC SP_LrChargesGstReport '268437244,268437245', '268440001', '', '01/01/2026', '31/12/2026'

   !! Columns marked  -- VERIFY  are assumed names, I could not see the TBL_LR_HEAD
   !! structure. Change them in the "base" CTE only; nothing else needs editing.
--------------------------------------------------------------------------- */
CREATE OR ALTER PROC [dbo].[LGT_SP_LrChargesGstReport]
    @frombranchId varchar(max) = '',     -- comma separated branch row ids, '' = all
    @consignorId  varchar(max) = '',     -- comma separated consignor row ids, '' = all
    @consigneeId  varchar(max) = '',     -- comma separated consignee row ids, '' = all
    @FromDate     datetime,
    @ToDate       datetime,
    @nLoginBranch int = null,
    @nLoginUser   int = null
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        lr.lr_id                                   AS LR_No,
        lr.creation_dt                             AS LR_Date,
        fb.branch_name                             AS From_Branch,
        tc.city_name                               AS To_City,        -- VERIFY (city table / column)
        cnr.cust_name                              AS Consignor,
        cne.cust_name                              AS Consignee,
        ISNULL(lr.lr_total_qty, 0)                   AS Qty,            -- VERIFY
        ISNULL(lr.lr_total_weight, 0)                AS Weight,         -- VERIFY
        ISNULL(ch.Freight, 0)                      AS Freight,
        ISNULL(ch.CGST, 0)                         AS CGST,
        ISNULL(ch.SGST, 0)                         AS SGST,
        ISNULL(ch.IGST, 0)                         AS IGST,
        ISNULL(ch.UGST, 0)                         AS UGST,
        ISNULL(ch.Grand_Total, 0)                  AS Grand_Total
    FROM TBL_LR_HEAD lr WITH (NOLOCK)
    INNER JOIN tbl_branch fb WITH (NOLOCK)
            ON fb.row_id = lr.lr_frm2branch
    LEFT  JOIN TBL_BUS_CUST cnr WITH (NOLOCK)
            ON cnr.row_id = lr.lr_cor2bc_cust                  -- VERIFY
    LEFT  JOIN TBL_BUS_CUST cne WITH (NOLOCK)
            ON cne.row_id = lr.lr_con2bc_cust                  -- VERIFY
    LEFT  JOIN TBL_CITY tc WITH (NOLOCK)
            ON tc.row_id = lr.lr_tocity                             -- VERIFY
    LEFT  JOIN TBL_APP_LIST_ELM ape WITH (NOLOCK)
            ON ape.row_id = lr.lr_ops_status2app_elm
    OUTER APPLY
    (
        /* One pass over the LR's charges. lr_chrg_hd2chrg_hd = TBL_CHRG_HEAD.row_id */
        SELECT
            SUM(CASE WHEN h.chrg_code NOT IN ('@CGS','@SGS','@IGS','@UGS')
                     THEN ISNULL(c.amount,0) ELSE 0 END)  AS Freight,
            SUM(CASE WHEN h.chrg_code = '@CGS' THEN ISNULL(c.amount,0) ELSE 0 END) AS CGST,
            SUM(CASE WHEN h.chrg_code = '@SGS' THEN ISNULL(c.amount,0) ELSE 0 END) AS SGST,
            SUM(CASE WHEN h.chrg_code = '@IGS' THEN ISNULL(c.amount,0) ELSE 0 END) AS IGST,
            SUM(CASE WHEN h.chrg_code = '@UGS' THEN ISNULL(c.amount,0) ELSE 0 END) AS UGST,
            SUM(ISNULL(c.amount,0))                                               AS Grand_Total
        FROM TBL_LR_CHARGES c WITH (NOLOCK)
        INNER JOIN TBL_CHRG_HEAD h WITH (NOLOCK)
                ON h.row_id = c.lr_chrg_hd2chrg_hd
        INNER JOIN TBL_APP_LIST_ELM ap WITH (NOLOCK)
                ON ap.row_id = c.lr_chrg_bp2app_elm
        WHERE c.lr_chrg_item2lr_head = lr.row_id
          AND ap.elm_ref = 'BOOKING_BP'
    ) ch
    WHERE CONVERT(date, lr.creation_dt) BETWEEN @FromDate AND @ToDate
      AND ISNULL(lr.IsNonGST, 0) = 0
      AND ISNULL(ape.elm_ref, '') <> 'CANCELLED'
      AND ( ISNULL(@frombranchId,'') = ''
            OR ',' + REPLACE(@frombranchId,' ','') + ','
               LIKE '%,' + CAST(lr.lr_frm2branch AS varchar(20)) + ',%' )
      AND ( ISNULL(@consignorId,'') = ''
            OR ',' + REPLACE(@consignorId,' ','') + ','
               LIKE '%,' + CAST(lr.lr_cor2bc_cust AS varchar(20)) + ',%' )      -- VERIFY
      AND ( ISNULL(@consigneeId,'') = ''
            OR ',' + REPLACE(@consigneeId,' ','') + ','
               LIKE '%,' + CAST(lr.lr_con2bc_cust AS varchar(20)) + ',%' )      -- VERIFY
    ORDER BY lr.creation_dt, lr.lr_id;
END