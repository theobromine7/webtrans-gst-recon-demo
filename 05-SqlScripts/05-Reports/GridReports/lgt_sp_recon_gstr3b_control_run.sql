/* ============================================================================
   lgt_sp_recon_gstr3b_control_run
   Summary-level control: GSTR-1 aggregate vs filed GSTR-3B rows.
   Never invoice-matched.
   ========================================================================== */
CREATE OR ALTER PROCEDURE lgt_sp_recon_gstr3b_control_run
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
      AND match_scope = 'GSTR1_VS_3B'
      AND return_period = @sReturnPeriod
      AND ISNULL(match_type, '') <> 'MANUAL';

    ;WITH Gstr1 AS
    (
        SELECT
            SUM(CASE
                    WHEN section IN ('B2B', 'B2BA', 'B2CL', 'B2CLA', 'B2CS', 'B2CSA')
                        THEN ISNULL(taxable_value, 0)
                    WHEN section IN ('CDNR', 'CDNRA', 'CDNUR', 'CDNURA') AND doc_type = 'DBN'
                        THEN ISNULL(taxable_value, 0)
                    WHEN section IN ('CDNR', 'CDNRA', 'CDNUR', 'CDNURA') AND doc_type = 'CRN'
                        THEN -ISNULL(taxable_value, 0)
                    ELSE 0
                END) AS osup_taxable,
            SUM(CASE
                    WHEN section IN ('B2B', 'B2BA', 'B2CL', 'B2CLA', 'B2CS', 'B2CSA')
                        THEN ISNULL(igst, 0) + ISNULL(cgst, 0) + ISNULL(sgst, 0) + ISNULL(cess, 0)
                    WHEN section IN ('CDNR', 'CDNRA', 'CDNUR', 'CDNURA') AND doc_type = 'DBN'
                        THEN ISNULL(igst, 0) + ISNULL(cgst, 0) + ISNULL(sgst, 0) + ISNULL(cess, 0)
                    WHEN section IN ('CDNR', 'CDNRA', 'CDNUR', 'CDNURA') AND doc_type = 'CRN'
                        THEN -(ISNULL(igst, 0) + ISNULL(cgst, 0) + ISNULL(sgst, 0) + ISNULL(cess, 0))
                    ELSE 0
                END) AS osup_tax,
            SUM(CASE WHEN section IN ('EXP', 'EXPA') THEN ISNULL(taxable_value, 0) ELSE 0 END) AS exp_taxable,
            SUM(CASE WHEN section IN ('EXP', 'EXPA') THEN ISNULL(igst, 0) + ISNULL(cgst, 0) + ISNULL(sgst, 0) + ISNULL(cess, 0) ELSE 0 END) AS exp_tax,
            SUM(CASE WHEN section IN ('NIL') THEN ISNULL(taxable_value, 0) ELSE 0 END) AS nil_taxable
        FROM TBL_RECON_GST_DOC
        WHERE company2bus_acc = @nCompanyRowId
          AND (@sOurGstin = '' OR our_gstin = @sOurGstin)
          AND return_type = 'GSTR1'
          AND return_period = @sReturnPeriod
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
        'GSTR1_VS_3B',
        @sReturnPeriod,
        'GSTR1',
        NULL,
        NULL,
        s.table_no,
        b.book_value,
        ISNULL(s.taxable_value, 0),
        b.book_tax,
        ISNULL(s.igst, 0) + ISNULL(s.cgst, 0) + ISNULL(s.sgst, 0) + ISNULL(s.cess, 0),
        ISNULL(s.taxable_value, 0) - ISNULL(b.book_value, 0),
        (ISNULL(s.igst, 0) + ISNULL(s.cgst, 0) + ISNULL(s.sgst, 0) + ISNULL(s.cess, 0)) - ISNULL(b.book_tax, 0),
        CASE
            WHEN b.book_value IS NULL THEN 'NOT_COMPARABLE'
            WHEN ABS(ISNULL(s.taxable_value, 0) - b.book_value) <= @nAbsTolerance
             AND ABS((ISNULL(s.igst, 0) + ISNULL(s.cgst, 0) + ISNULL(s.sgst, 0) + ISNULL(s.cess, 0)) - b.book_tax) <= @nAbsTolerance
                THEN 'MATCHED'
            WHEN ISNULL(s.taxable_value, 0) < b.book_value THEN 'UNDER_REPORTED_IN_3B'
            ELSE 'OVER_REPORTED_IN_3B'
        END,
        'AUTO_EXACT',
        CASE WHEN b.book_value IS NULL THEN 0 ELSE 100 END,
        CASE WHEN b.book_value IS NULL THEN 'NO_GSTR1_BASELINE' ELSE NULL END,
        'OPEN',
        SYSUTCDATETIME(),
        NULLIF(@nLoginUserRowId, -1)
    FROM TBL_RECON_GSTR3B_SUMMARY s
    CROSS JOIN Gstr1 g
    CROSS APPLY
    (
        SELECT
            CASE s.table_no
                WHEN '3.1(a)' THEN g.osup_taxable
                WHEN '3.1(b)' THEN g.exp_taxable
                WHEN '3.1(c)' THEN g.nil_taxable
                ELSE NULL
            END AS book_value,
            CASE s.table_no
                WHEN '3.1(a)' THEN g.osup_tax
                WHEN '3.1(b)' THEN g.exp_tax
                ELSE 0
            END AS book_tax
    ) b
    WHERE s.company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR s.our_gstin = @sOurGstin)
      AND s.return_period = @sReturnPeriod;

    COMMIT TRANSACTION;

    SELECT
        COUNT(*) AS ControlRows,
        SUM(CASE WHEN match_status = 'MATCHED' THEN 1 ELSE 0 END) AS MatchedRows,
        SUM(CASE WHEN match_status IN ('UNDER_REPORTED_IN_3B', 'OVER_REPORTED_IN_3B') THEN 1 ELSE 0 END) AS DifferenceRows
    FROM TBL_RECON_GST_MATCH
    WHERE company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR our_gstin = @sOurGstin)
      AND match_scope = 'GSTR1_VS_3B'
      AND return_period = @sReturnPeriod;
END
GO
