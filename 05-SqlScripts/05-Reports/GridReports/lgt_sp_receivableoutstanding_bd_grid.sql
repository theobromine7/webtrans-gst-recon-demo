IF EXISTS
(
    SELECT 1 FROM sys.objects
    WHERE LOWER(name) = LOWER('lgt_sp_receivableoutstanding_bd_grid') AND type = 'P'
)
BEGIN
    DROP PROCEDURE dbo.lgt_sp_receivableoutstanding_bd_grid;
END
GO
-- lgt_sp_receivableoutstanding_bd_grid '2026-04-01','2026-11-20',269150849
CREATE PROCEDURE dbo.lgt_sp_receivableoutstanding_bd_grid
(
    @sFromDate varchar(10) = '',
    @sToDate varchar(10) = '',
    @iBillingPartyRowId INT = 0
)
AS
BEGIN
    SET NOCOUNT ON;

    -------------------------------------------------------
    -- Constants
    -------------------------------------------------------
    DECLARE @nRefTypeBilling  BIGINT = 268435682;
    DECLARE @nRefTypeAdjusted BIGINT = 268435683;
    DECLARE @sSalesAccount    varchar(100) = 'SALES A/C';
	DECLARE @bZeroIfNoAdjusted BIT = 1;

    -------------------------------------------------------
    -- Stage 0 - Validate Input parameters
    -------------------------------------------------------
    DECLARE @dFromDate DATE = NULL;
    DECLARE @dToDate DATE = NULL;

    IF ISNULL(LTRIM(RTRIM(@sFromDate)), '') <> ''
    BEGIN
        SET @dFromDate = TRY_CONVERT(DATE, @sFromDate, 23);
        IF @dFromDate IS NULL
            THROW 50001, 'Invalid From Date. Use yyyy-MM-dd format.', 1;
    END;

    IF ISNULL(LTRIM(RTRIM(@sToDate)), '') <> ''
    BEGIN
        SET @dToDate = TRY_CONVERT(DATE, @sToDate, 23);
        IF @dToDate IS NULL
            THROW 50002, 'Invalid To Date. Use yyyy-MM-dd format.', 1;
    END;

    IF @dFromDate IS NOT NULL AND @dToDate IS NOT NULL AND @dFromDate > @dToDate
        THROW 50003, 'From Date cannot be greater than To Date.', 1;

    IF ISNULL(@iBillingPartyRowId, 0) < 0
        THROW 50004, 'Invalid Billing Party Selection.', 1;

    PRINT CONCAT(CONVERT(varchar(19), GETDATE(), 120),
        ' Debug 00 Receivable Outstanding report started');

    -------------------------------------------------------
    -- Stage 01 - One header per Ref. No. (tbl_challen_head_sales)
    -------------------------------------------------------
    ;WITH MainReference AS
    (
        SELECT
            CH.row_id               AS MainReferenceRowId,
            CH.challen_id           AS referenceid,
            CH.row_id               AS ChallanRowId,
            CH.create_dt            AS MainReferenceDate,
            CH.receiptmode2AppElm   AS ReceiptModeRowId
        FROM dbo.tbl_challen_head_sales AS CH
        WHERE
                ISNULL(CH.challen_id, '') <> ''
            AND (@dFromDate IS NULL OR CH.create_dt >= @dFromDate)
            AND (@dToDate   IS NULL OR CH.create_dt <  DATEADD(DAY, 1, @dToDate))
            AND (ISNULL(@iBillingPartyRowId, 0) = 0 OR CH.chal_for2bus_cust = @iBillingPartyRowId)
    ),

    -------------------------------------------------------
    -- Stage 02 - All Billing + Adjusted entries of that Ref. No.
    -------------------------------------------------------
    ReferenceEntries AS
    (
        SELECT
            M.MainReferenceRowId,
            M.referenceid,
            M.MainReferenceDate,
            M.ChallanRowId,
            M.ReceiptModeRowId,
            R.row_id            AS ReferenceRowId,
            R.referencedate     AS EntryDate,
            R.amount            AS EntryAmount,
            R.ref_type2app_elm  AS RefType,
            R.ref_vch_no2voucherdetail,
            R.ref_vch_no2vmaster
        FROM MainReference AS M
        INNER JOIN dbo.TBL_REFERENCE AS R
            ON  R.referenceid = M.referenceid
            AND R.ref_type2app_elm IN (@nRefTypeBilling, @nRefTypeAdjusted)
            AND ISNULL(R._f_obj_id, 0) <> 46 
			AND ISNULL(R.Ref_FromDocument, '') <> 'LHS'
    ),

    -------------------------------------------------------
    -- Stage 03 - Billing / Adjusted split, bill no, particulars, pay mode
    -------------------------------------------------------
    ReportRows AS
    (
        SELECT
            E.MainReferenceRowId,
            E.referenceid,
            E.MainReferenceDate,
            E.ChallanRowId,
            E.ReferenceRowId,
            E.EntryDate,
            E.RefType,
            VM.doc_num AS BillNo,

            -- 82 (Billing)  -> SALES A/C
            -- otherwise (83) -> Ledger name from tbl_ledgers
            CASE WHEN E.RefType = @nRefTypeBilling
                 THEN @sSalesAccount
                 ELSE ISNULL(LTRIM(RTRIM(LG.sub_name)), '')
            END AS Particulars,

            CAST(CASE WHEN E.RefType = @nRefTypeBilling
                      THEN ISNULL(E.EntryAmount, 0) ELSE 0 END AS DECIMAL(19,2)) AS BillingAmt,
            CAST(CASE WHEN E.RefType = @nRefTypeAdjusted
                      THEN ISNULL(E.EntryAmount, 0) ELSE 0 END AS DECIMAL(19,2)) AS AdjustedAmt,

            CASE WHEN E.RefType = @nRefTypeAdjusted THEN ALE.name ELSE NULL END AS PayMode
        FROM ReferenceEntries AS E
        LEFT JOIN dbo.TBL_VOUCHER_DETAIL AS VD  ON VD.row_id  = E.ref_vch_no2voucherdetail
        LEFT JOIN dbo.TBL_VMASTER        AS VM  ON VM.row_id  = COALESCE(VD.voucherdetail2vmaster, E.ref_vch_no2vmaster)
        LEFT JOIN dbo.tbl_ledgers        AS LG  ON LG.row_id  = VD.voucherdetail2ledgers
        LEFT JOIN dbo.TBL_APP_LIST_ELM   AS ALE ON ALE.row_id = E.ReceiptModeRowId
    ),

    -------------------------------------------------------
    -- Stage 04 - Line order and running outstanding per Ref. No.
    -------------------------------------------------------
        FinalReport AS
    (
        SELECT
            X.*,

            -- NEW: Outstanding is forced to 0.00 only when the Ref. No. has no adjusted entry
            CASE WHEN @bZeroIfNoAdjusted = 1 AND X.HasAdjusted = 0
                 THEN CAST(0 AS DECIMAL(19,2))
                 ELSE X.RunningOutstanding
            END AS Outstanding
        FROM
        (
            SELECT
                RR.*,

                -- number of lines per Ref. No. (last line = closing balance)
                COUNT(*) OVER (PARTITION BY RR.MainReferenceRowId) AS LineCount,

                -- NEW: 1 if the Ref. No. has at least one adjusted entry
                MAX(CASE WHEN RR.RefType = @nRefTypeAdjusted THEN 1 ELSE 0 END)
                    OVER (PARTITION BY RR.MainReferenceRowId) AS HasAdjusted,

                ROW_NUMBER() OVER
                (
                    PARTITION BY RR.MainReferenceRowId
                    ORDER BY CASE WHEN RR.RefType = @nRefTypeBilling THEN 0 ELSE 1 END,
                             RR.EntryDate, RR.ReferenceRowId
                ) AS RowSequence,

                SUM(RR.BillingAmt - RR.AdjustedAmt) OVER
                (
                    PARTITION BY RR.MainReferenceRowId
                    ORDER BY CASE WHEN RR.RefType = @nRefTypeBilling THEN 0 ELSE 1 END,
                             RR.EntryDate, RR.ReferenceRowId
                    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
                ) AS RunningOutstanding
            FROM ReportRows AS RR
        ) AS X
    ),

    -------------------------------------------------------
    -- Stage 05 - Detail lines + Total line
    -- CHANGE 2: new CTE (note the comma after FinalReport above)
    -------------------------------------------------------
    OutputRows AS
    (
        -- detail lines (same columns and logic as before)
        SELECT
            0                                        AS SortGrp,
            FR.MainReferenceDate                     AS SortDate,
            FR.MainReferenceRowId                    AS SortRef,
            FR.RowSequence                           AS SortSeq,
            RIGHT('0000' + CONVERT(varchar(20),
                DENSE_RANK() OVER (ORDER BY FR.MainReferenceDate, FR.MainReferenceRowId)), 4) AS [Srl No],
            FR.EntryDate                             AS [Date],
            ISNULL(FR.BillNo, '')                    AS [Bill No],
            FR.Particulars                           AS Particulars,
            FR.referenceid                           AS [Ref. No.],
            FR.BillingAmt                            AS Billing,
            FR.AdjustedAmt                           AS Adjusted,
            CAST(FR.Outstanding AS DECIMAL(19,2))    AS Outstanding,
            FR.PayMode                               AS [Mode of Pay]
        FROM FinalReport AS FR

        UNION ALL

        -- total line (always the last row)
        SELECT
            1, NULL, NULL, NULL,
            '',            -- Srl No
            NULL,          -- Date
            '',            -- Bill No
            '',            -- Particulars
            'Total :',     -- Ref. No.
            CAST(ISNULL(SUM(FR.BillingAmt), 0) AS DECIMAL(19,2)),
            CAST(ISNULL(SUM(FR.AdjustedAmt), 0) AS DECIMAL(19,2)),
            -- closing balance of each Ref. No. = Outstanding on its last line
            CAST(ISNULL(SUM(CASE WHEN FR.RowSequence = FR.LineCount
                                 THEN FR.Outstanding ELSE 0 END), 0) AS DECIMAL(19,2)),
            NULL           -- Mode of Pay
        FROM FinalReport AS FR
    )

    -------------------------------------------------------
    -- Stage 06 - Output (One Srl per Ref. No.)
    -- CHANGE 3: final SELECT now reads from OutputRows
    -------------------------------------------------------
    SELECT
        [Srl No],
        [Date],
        [Bill No],
        Particulars,
        [Ref. No.],
        Billing,
        Adjusted,
        Outstanding,
        [Mode of Pay]
    FROM OutputRows
    ORDER BY SortGrp, SortDate, SortRef, SortSeq;

    PRINT CONCAT(CONVERT(varchar(19), GETDATE(), 120),
        ' Debug 01 Receivable Outstanding report execution completed');
END;
GO