IF EXISTS
(
    SELECT 1
    FROM sys.objects
    WHERE LOWER(name) = LOWER('lgt_sp_payableoutstanding_bd_grid')
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE dbo.lgt_sp_payableoutstanding_bd_grid;
END
GO
-- lgt_sp_payableoutstanding_bd_grid '2026-04-01','2026-11-20',100009
CREATE PROCEDURE dbo.lgt_sp_payableoutstanding_bd_grid
(
    @sFromDate VARCHAR(10) = '',
    @sToDate VARCHAR(10) = '',
    @iBillingPartyRowId INT = 0
)
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE @nRefTypeBilling  BIGINT = 268435682;
    DECLARE @nRefTypeAdjusted BIGINT = 268435683;

    -------------------------------------------------------
    -- Stage 0 - Validate input parameters
    -------------------------------------------------------
    DECLARE @dFromDate DATE = NULL;
    DECLARE @dToDate DATE = NULL;

    IF ISNULL(LTRIM(RTRIM(@sFromDate)), '') <> ''
    BEGIN
        SET @dFromDate = TRY_CONVERT(DATE, @sFromDate, 23);

        IF @dFromDate IS NULL
        BEGIN
            THROW 50001, 'Invalid From Date. Use yyyy-MM-dd format.', 1;
        END;
    END;

    IF ISNULL(LTRIM(RTRIM(@sToDate)), '') <> ''
    BEGIN
        SET @dToDate = TRY_CONVERT(DATE, @sToDate, 23);

        IF @dToDate IS NULL
        BEGIN
            THROW 50002, 'Invalid To Date. Use yyyy-MM-dd format.', 1;
        END;
    END;

    IF @dFromDate IS NOT NULL
       AND @dToDate IS NOT NULL
       AND @dFromDate > @dToDate
    BEGIN
        THROW 50003, 'From Date cannot be greater than To Date.', 1;
    END;

    IF ISNULL(@iBillingPartyRowId, 0) < 0
    BEGIN
        THROW 50004, 'Invalid Billing Party selection.', 1;
    END;

    PRINT CONCAT(
        CONVERT(VARCHAR(19), GETDATE(), 120),
        ' Debug 00 Payable Outstanding report started'
    );

    -------------------------------------------------------
    -- Stage 01 - Get main LHS reference records
    -------------------------------------------------------
    ;WITH MainReference AS
    (
        SELECT
            R.row_id AS MainReferenceRowId,
            R.referenceid,
            R.amount AS MainAmount,
            R.referencedate,
            R.party2Buscust,
            R._f_row_id AS LhsRowId
        FROM dbo.TBL_REFERENCE AS R
        WHERE
            R._f_obj_id = 46
			AND R.ref_type2app_elm = @nRefTypeBilling
            AND ISNULL(R.parent_ref2Reference, 0) = 0
            AND
            (
                @dFromDate IS NULL
                OR R.referencedate >= @dFromDate
            )
            AND
            (
                @dToDate IS NULL
                OR R.referencedate < DATEADD(DAY, 1, @dToDate)
            )
            AND
            (
                ISNULL(@iBillingPartyRowId, 0) = 0
                OR R.party2Buscust = @iBillingPartyRowId
            )
    ),

    -------------------------------------------------------
    -- Stage 02 - Get child reference entries
    -------------------------------------------------------
    ReferenceEntries AS
    (
        SELECT
            M.MainReferenceRowId,
            M.referenceid,
            M.MainAmount,
            M.referencedate AS MainReferenceDate,
            M.LhsRowId,

            R.row_id AS ReferenceRowId,
            R.referencedate AS EntryDate,
            R.amount AS EntryAmount,
            R.ref_vch_no2voucherdetail,
            R.parent_ref2Reference,
            R._f_obj_id,
            R._f_row_id,
            R.Ref_FromDocument
        FROM MainReference AS M
        INNER JOIN dbo.TBL_REFERENCE AS R
            ON R.row_id = M.MainReferenceRowId
            OR R.parent_ref2Reference = M.MainReferenceRowId
			OR (    R.ref_type2app_elm = @nRefTypeAdjusted      -- NEW: orphan adjustments
                AND R._f_obj_id        = 46
                AND R._f_row_id        = M.LhsRowId
                AND R.referenceid      = M.referenceid )
    ),

    -------------------------------------------------------
    -- Stage 03 - Resolve voucher and vehicle details
    -------------------------------------------------------
    ReportRows AS
    (
        SELECT
            E.MainReferenceRowId,
            E.referenceid,
            E.MainAmount,
            E.MainReferenceDate,
            E.LhsRowId,
            E.ReferenceRowId,
            E.EntryDate,
            E.EntryAmount,

            VM.doc_num AS BillNo,
            Vehicle.rto_no AS VehicleNo,

            CASE
                WHEN E.ReferenceRowId = E.MainReferenceRowId
                    THEN CAST(0 AS DECIMAL(19, 2))
                ELSE CAST(
                    ISNULL(E.EntryAmount, 0)
                    AS DECIMAL(19, 2)
                )
            END AS Adjusted,

            AdvanceMode.PayMode

        FROM ReferenceEntries AS E

        LEFT JOIN dbo.TBL_VOUCHER_DETAIL AS VD
            ON VD.row_id = E.ref_vch_no2voucherdetail

        LEFT JOIN dbo.TBL_VMASTER AS VM
            ON VM.row_id = VD.voucherdetail2vmaster

        LEFT JOIN dbo.TBL_LHS_HEAD AS LHS
            ON LHS.row_id = E.LhsRowId

        LEFT JOIN dbo.TBL_VEHICLE_MASTER AS Vehicle
            ON Vehicle.row_id = LHS.veh_no2vehicle_master

        OUTER APPLY
        (
            SELECT TOP (1)
                ALE.name AS PayMode
            FROM tbl_lhs_advance AS A
            INNER JOIN TBL_APP_LIST_ELM AS ALE
                ON ALE.row_id = A.pay_mode2app_list_elm
            WHERE
                A.lhs_advance2lhs_head = E.LhsRowId
                AND A.amount = E.EntryAmount
            ORDER BY A.row_id
        ) AS AdvanceMode
    ),

    -------------------------------------------------------
    -- Stage 04 - Calculate outstanding and serial number
    -------------------------------------------------------
    FinalReport AS
    (
        SELECT
            ROW_NUMBER() OVER
            (
                PARTITION BY RR.MainReferenceRowId
                ORDER BY
                    CASE
                        WHEN RR.ReferenceRowId = RR.MainReferenceRowId
                            THEN 0
                        ELSE 1
                    END,
                    RR.EntryDate,
                    RR.ReferenceRowId
            ) AS RowSequence,

            -- CHANGE 1: number of lines per Ref. No. (last line = closing balance)
            COUNT(*) OVER
            (
                PARTITION BY RR.MainReferenceRowId
            ) AS LineCount,

            RR.MainReferenceRowId,
            RR.referenceid,
            RR.MainReferenceDate,
            RR.BillNo,
            RR.VehicleNo,
            RR.MainAmount,
            RR.Adjusted,
            RR.PayMode,
            RR.ReferenceRowId,

            RR.MainAmount
            - SUM(RR.Adjusted) OVER
              (
                  PARTITION BY RR.MainReferenceRowId
                  ORDER BY
                      CASE
                          WHEN RR.ReferenceRowId = RR.MainReferenceRowId
                              THEN 0
                          ELSE 1
                      END,
                      RR.EntryDate,
                      RR.ReferenceRowId
                  ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
              ) AS Outstanding,

            ROW_NUMBER() OVER
            (
                PARTITION BY RR.LhsRowId
                ORDER BY
                    CASE
                        WHEN RR.ReferenceRowId = RR.MainReferenceRowId
                            THEN 0
                        ELSE 1
                    END,
                    RR.EntryDate,
                    RR.ReferenceRowId
            ) AS LhsRowSequence

        FROM ReportRows AS RR
    ),

    -------------------------------------------------------
    -- Stage 05 - Detail lines + Total line
    -- CHANGE 2: new CTE (note the comma after FinalReport above)
    -------------------------------------------------------
    OutputRows AS
    (
        -- detail lines (same columns and logic as before)
        SELECT
            0 AS SortGrp,
            FR.MainReferenceDate AS SortDate,
            FR.MainReferenceRowId AS SortRef,
            FR.RowSequence AS SortSeq,

            RIGHT(
                '0000' + CONVERT(VARCHAR(20),
                    ROW_NUMBER() OVER
                    (
                        ORDER BY
                            FR.MainReferenceDate,
                            FR.MainReferenceRowId,
                            FR.RowSequence
                    )
                ),
                4
            ) AS Srl,

            FR.MainReferenceDate AS [Date],
            ISNULL(FR.BillNo, '') AS [Bill No],

            CASE
                WHEN FR.LhsRowSequence = 1
                    THEN ISNULL(FR.VehicleNo, '')
                ELSE ''
            END AS Vehicle,

            'LORRY HIRE ACCOUNT' AS Particulars,
            FR.referenceid AS [Ref No.],

            CAST(
                CASE
                    WHEN FR.RowSequence = 1
                        THEN ISNULL(FR.MainAmount, 0)
                    ELSE 0
                END
                AS DECIMAL(19, 2)
            ) AS Billing,

            CAST(ISNULL(FR.Adjusted, 0) AS DECIMAL(19, 2))
                AS Adjusted,

            CAST(FR.Outstanding AS DECIMAL(19, 2))
                AS Outstanding,

            FR.PayMode AS [Mode of Pay]

        FROM FinalReport AS FR

        UNION ALL

        -- total line (always the last row)
        SELECT
            1, NULL, NULL, NULL,
            '',            -- Srl
            NULL,          -- Date
            '',            -- Bill No
            '',            -- Vehicle
            '',            -- Particulars
            'Total :',     -- Ref No.
            CAST(ISNULL(SUM(CASE WHEN FR.RowSequence = 1
                                 THEN FR.MainAmount ELSE 0 END), 0) AS DECIMAL(19, 2)),
            CAST(ISNULL(SUM(FR.Adjusted), 0) AS DECIMAL(19, 2)),
            -- closing balance of each Ref. No. = Outstanding on its last line
            CAST(ISNULL(SUM(CASE WHEN FR.RowSequence = FR.LineCount
                                 THEN FR.Outstanding ELSE 0 END), 0) AS DECIMAL(19, 2)),
            NULL           -- Mode of Pay
        FROM FinalReport AS FR
    )

    -------------------------------------------------------
    -- Stage 06 - Return data in UI column order
    -- CHANGE 3: final SELECT now reads from OutputRows
    -------------------------------------------------------
    SELECT
        Srl,
        [Date],
        [Bill No],
        Vehicle,
        Particulars,
        [Ref No.],
        Billing,
        Adjusted,
        Outstanding,
        [Mode of Pay]
    FROM OutputRows
    ORDER BY
        SortGrp,
        SortDate,
        SortRef,
        SortSeq;

    PRINT CONCAT(
        CONVERT(VARCHAR(19), GETDATE(), 120),
        ' Debug 01 Payable Outstanding report execution completed'
    );
END;
GO