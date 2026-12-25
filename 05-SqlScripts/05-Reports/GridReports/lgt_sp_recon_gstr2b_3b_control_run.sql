/* ============================================================================
   lgt_sp_recon_gstr2b_3b_control_run
   Summary-level control: GSTR-2B ITC vs the ITC tables filed in GSTR-3B.

   GSTR-3B is never invoice-matched.  The control compares:
     4A  ITC available      vs GSTR-2B eligible ITC
     4B  ITC reversed       vs GSTR-2B reversed ITC
     4D  Ineligible ITC     vs GSTR-2B blocked/ineligible ITC
   ========================================================================== */
CREATE OR ALTER PROCEDURE lgt_sp_recon_gstr2b_3b_control_run
(
    @nCompanyRowId   INT,
    @sReturnPeriod   VARCHAR(7),
    @sOurGstin       VARCHAR(20) = '',
    @nLoginUserRowId INT = -1
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @nCompanyRowId IS NULL OR @nCompanyRowId <= 0
    BEGIN
        RAISERROR('A valid company is required.', 16, 1);
        RETURN;
    END
    IF ISNULL(@sReturnPeriod, '') = ''
    BEGIN
        RAISERROR('A return period (yyyy-MM) is required.', 16, 1);
        RETURN;
    END

    DECLARE @nAbsTolerance DECIMAL(18,2) = 1.00;
    SELECT TOP (1) @nAbsTolerance = ISNULL(amount_tolerance_abs, 1.00)
    FROM TBL_RECON_SETTING
    WHERE company2bus_acc = @nCompanyRowId
      AND recon_type = 'GST'
      AND active = 1
    ORDER BY row_id;

    BEGIN TRANSACTION;

    DELETE FROM TBL_RECON_GST_MATCH
    WHERE company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR our_gstin = @sOurGstin)
      AND match_scope = 'GSTR2B_VS_3B'
      AND return_period = @sReturnPeriod
      AND ISNULL(match_type, '') <> 'MANUAL';

    ;WITH Itc2B AS
    (
        SELECT
            SUM(CASE WHEN ISNULL(itc_eligibility, '') NOT IN ('INELIGIBLE', 'BLOCKED_17_5', 'REVERSED')
                     THEN ISNULL(igst, 0) + ISNULL(cgst, 0) + ISNULL(sgst, 0) + ISNULL(cess, 0)
                     ELSE 0 END) AS itc_available,
            SUM(CASE WHEN ISNULL(itc_eligibility, '') = 'REVERSED'
                     THEN ISNULL(igst, 0) + ISNULL(cgst, 0) + ISNULL(sgst, 0) + ISNULL(cess, 0)
                     ELSE 0 END) AS itc_reversed,
            SUM(CASE WHEN ISNULL(itc_eligibility, '') IN ('INELIGIBLE', 'BLOCKED_17_5')
                     THEN ISNULL(igst, 0) + ISNULL(cgst, 0) + ISNULL(sgst, 0) + ISNULL(cess, 0)
                     ELSE 0 END) AS itc_ineligible
        FROM TBL_RECON_GST_DOC
        WHERE company2bus_acc = @nCompanyRowId
          AND (@sOurGstin = '' OR our_gstin = @sOurGstin)
          AND return_type = 'GSTR2B'
          AND return_period = @sReturnPeriod
    ),
    Itc3B AS
    (
        SELECT
            SUM(CASE WHEN table_no LIKE '4A%'
                     THEN ISNULL(igst, 0) + ISNULL(cgst, 0) + ISNULL(sgst, 0) + ISNULL(cess, 0)
                     ELSE 0 END) AS itc_available,
            SUM(CASE WHEN table_no LIKE '4B%'
                     THEN ISNULL(igst, 0) + ISNULL(cgst, 0) + ISNULL(sgst, 0) + ISNULL(cess, 0)
                     ELSE 0 END) AS itc_reversed,
            SUM(CASE WHEN table_no LIKE '4D%'
                     THEN ISNULL(igst, 0) + ISNULL(cgst, 0) + ISNULL(sgst, 0) + ISNULL(cess, 0)
                     ELSE 0 END) AS itc_ineligible
        FROM TBL_RECON_GSTR3B_SUMMARY
        WHERE company2bus_acc = @nCompanyRowId
          AND (@sOurGstin = '' OR our_gstin = @sOurGstin)
          AND return_period = @sReturnPeriod
    ),
    ControlRows AS
    (
        SELECT '4A' AS TableNo, 'ITC available' AS Description, 1 AS Seq
        UNION ALL SELECT '4B', 'ITC reversed', 2
        UNION ALL SELECT '4D', 'Ineligible ITC', 3
    ),
    Compared AS
    (
        SELECT
            c.TableNo,
            c.Description,
            CASE c.TableNo WHEN '4A' THEN ISNULL(b.itc_available, 0)
                           WHEN '4B' THEN ISNULL(b.itc_reversed, 0)
                           ELSE ISNULL(b.itc_ineligible, 0) END AS BookItc,
            CASE c.TableNo WHEN '4A' THEN ISNULL(s.itc_available, 0)
                           WHEN '4B' THEN ISNULL(s.itc_reversed, 0)
                           ELSE ISNULL(s.itc_ineligible, 0) END AS ReturnItc
        FROM ControlRows c
        CROSS JOIN Itc2B b
        CROSS JOIN Itc3B s
    )
    INSERT INTO TBL_RECON_GST_MATCH
    (
        row_id, company2bus_acc, our_gstin, match_scope, return_period, book_source,
        book_row_id, gst_doc2recon_gst_doc, section,
        book_value, return_value, book_tax, return_tax,
        difference_value, difference_tax, match_status, match_type, match_score,
        reason_code, action_status, create_date, create_user
    )
    SELECT
        NEXT VALUE FOR seq_RECON_GST_MATCH,
        @nCompanyRowId,
        @sOurGstin,
        'GSTR2B_VS_3B',
        @sReturnPeriod,
        'GSTR2B',
        NULL,
        NULL,
        v.TableNo,
        NULL,
        NULL,
        v.BookItc,
        v.ReturnItc,
        NULL,
        v.ReturnItc - v.BookItc,
        CASE
            WHEN ABS(v.ReturnItc - v.BookItc) <= @nAbsTolerance THEN 'MATCHED'
            WHEN v.TableNo = '4A' AND v.ReturnItc < v.BookItc THEN 'ITC_SHORT_CLAIMED'
            WHEN v.TableNo = '4A' AND v.ReturnItc > v.BookItc THEN 'ITC_EXCESS_CLAIMED'
            WHEN v.TableNo = '4B' THEN 'REVERSAL_MISMATCH'
            ELSE 'INELIGIBLE_CLAIMED'
        END,
        'AUTO_EXACT',
        100,
        CASE
            WHEN ABS(v.ReturnItc - v.BookItc) <= @nAbsTolerance THEN NULL
            WHEN v.TableNo = '4A' AND v.ReturnItc < v.BookItc THEN 'ITC_SHORT_CLAIMED'
            WHEN v.TableNo = '4A' AND v.ReturnItc > v.BookItc THEN 'ITC_EXCESS_CLAIMED'
            WHEN v.TableNo = '4B' THEN 'REVERSAL_MISMATCH'
            ELSE 'INELIGIBLE_CLAIMED'
        END,
        'OPEN',
        SYSUTCDATETIME(),
        NULLIF(@nLoginUserRowId, -1)
    FROM Compared v
    WHERE NOT EXISTS
    (
        SELECT 1 FROM TBL_RECON_GST_MATCH m
        WHERE m.company2bus_acc = @nCompanyRowId
          AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
          AND m.match_scope = 'GSTR2B_VS_3B'
          AND m.return_period = @sReturnPeriod
          AND m.match_type = 'MANUAL'
          AND m.section = v.TableNo
    );

    COMMIT TRANSACTION;

    SELECT
        COUNT(*) AS ControlRows,
        SUM(CASE WHEN match_status = 'MATCHED' THEN 1 ELSE 0 END) AS MatchedRows,
        SUM(CASE WHEN match_status IN ('ITC_SHORT_CLAIMED', 'ITC_EXCESS_CLAIMED', 'REVERSAL_MISMATCH', 'INELIGIBLE_CLAIMED')
                 THEN 1 ELSE 0 END) AS DifferenceRows
    FROM TBL_RECON_GST_MATCH
    WHERE company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR our_gstin = @sOurGstin)
      AND match_scope = 'GSTR2B_VS_3B'
      AND return_period = @sReturnPeriod;
END
GO
