/* ============================================================================
   lgt_sp_recon_gst_match_run
   Set-based match for BOOK_VS_GSTR1.  Preserves MANUAL decisions.
   ========================================================================== */
CREATE OR ALTER PROCEDURE lgt_sp_recon_gst_match_run
(
    @nCompanyRowId   INT,
    @sReturnPeriod   VARCHAR(7),
    @sMatchScope     VARCHAR(30) = 'BOOK_VS_GSTR1',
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
    IF @sMatchScope <> 'BOOK_VS_GSTR1'
    BEGIN
        RAISERROR('MVP supports BOOK_VS_GSTR1 only. Other scopes run through the 3B control procedure.', 16, 1);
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

    /* Auto matches are rebuilt. Manual decisions are never touched. */
    DELETE FROM TBL_RECON_GST_MATCH
    WHERE company2bus_acc = @nCompanyRowId
      AND match_scope = @sMatchScope
      AND return_period = @sReturnPeriod
      AND ISNULL(match_type, '') <> 'MANUAL';

    /* Drop decisions whose underlying book/portal document no longer exists. */
    DELETE m
    FROM TBL_RECON_GST_MATCH m
    WHERE m.company2bus_acc = @nCompanyRowId
      AND m.match_scope = @sMatchScope
      AND m.return_period = @sReturnPeriod
      AND
      (
          (m.book_row_id IS NOT NULL AND NOT EXISTS
              (SELECT 1 FROM TBL_RECON_BOOK_DOC b WHERE b.row_id = m.book_row_id))
          OR
          (m.gst_doc2recon_gst_doc IS NOT NULL AND NOT EXISTS
              (SELECT 1 FROM TBL_RECON_GST_DOC d WHERE d.row_id = m.gst_doc2recon_gst_doc))
      );

    /* 1. Exact document match on our GSTIN + counterparty GSTIN + doc no + date + doc type. */
    ;WITH Portal AS
    (
        SELECT
            d.*,
            ROW_NUMBER() OVER (PARTITION BY d.match_key ORDER BY d.row_id) AS rn
        FROM TBL_RECON_GST_DOC d
        WHERE d.company2bus_acc = @nCompanyRowId
          AND d.return_type = 'GSTR1'
          AND d.return_period = @sReturnPeriod
    )
    INSERT INTO TBL_RECON_GST_MATCH
    (
        row_id, company2bus_acc, match_scope, return_period, book_source,
        book_row_id, gst_doc2recon_gst_doc, section,
        book_value, return_value, book_tax, return_tax,
        difference_value, difference_tax, match_status, match_type, match_score,
        reason_code, action_status, create_date, create_user
    )
    SELECT
        NEXT VALUE FOR seq_RECON_GST_MATCH,
        @nCompanyRowId,
        @sMatchScope,
        @sReturnPeriod,
        b.book_source,
        b.row_id,
        p.row_id,
        p.section,
        ISNULL(b.taxable_value, 0),
        ISNULL(p.taxable_value, 0),
        ISNULL(b.igst, 0) + ISNULL(b.cgst, 0) + ISNULL(b.sgst, 0) + ISNULL(b.cess, 0),
        ISNULL(p.igst, 0) + ISNULL(p.cgst, 0) + ISNULL(p.sgst, 0) + ISNULL(p.cess, 0),
        ISNULL(p.taxable_value, 0) - ISNULL(b.taxable_value, 0),
        (ISNULL(p.igst, 0) + ISNULL(p.cgst, 0) + ISNULL(p.sgst, 0) + ISNULL(p.cess, 0))
            - (ISNULL(b.igst, 0) + ISNULL(b.cgst, 0) + ISNULL(b.sgst, 0) + ISNULL(b.cess, 0)),
        CASE
            WHEN ABS(ISNULL(p.taxable_value, 0) - ISNULL(b.taxable_value, 0)) <= @nAbsTolerance
             AND ABS((ISNULL(p.igst, 0) + ISNULL(p.cgst, 0) + ISNULL(p.sgst, 0) + ISNULL(p.cess, 0))
                   - (ISNULL(b.igst, 0) + ISNULL(b.cgst, 0) + ISNULL(b.sgst, 0) + ISNULL(b.cess, 0))) <= @nAbsTolerance
                THEN 'MATCHED'
            ELSE 'MATCHED_WITH_DIFFERENCE'
        END,
        'AUTO_EXACT',
        100,
        CASE
            WHEN ABS(ISNULL(p.taxable_value, 0) - ISNULL(b.taxable_value, 0)) <= @nAbsTolerance
             AND ABS((ISNULL(p.igst, 0) + ISNULL(p.cgst, 0) + ISNULL(p.sgst, 0) + ISNULL(p.cess, 0))
                   - (ISNULL(b.igst, 0) + ISNULL(b.cgst, 0) + ISNULL(b.sgst, 0) + ISNULL(b.cess, 0))) <= @nAbsTolerance
                THEN NULL
            ELSE 'VALUE_DIFFERENCE'
        END,
        'OPEN',
        SYSUTCDATETIME(),
        NULLIF(@nLoginUserRowId, -1)
    FROM TBL_RECON_BOOK_DOC b
    JOIN Portal p
      ON p.match_key = b.match_key
     AND p.rn = 1
    WHERE b.company2bus_acc = @nCompanyRowId
      AND b.book_source = 'SALES'
      AND b.schema_variant IN ('MIGRATED', 'LEGACY')
      AND b.period = @sReturnPeriod
      AND NOT EXISTS
      (
          SELECT 1 FROM TBL_RECON_GST_MATCH m
          WHERE m.company2bus_acc = @nCompanyRowId
            AND m.match_scope = @sMatchScope
            AND m.return_period = @sReturnPeriod
            AND m.book_row_id = b.row_id
            AND m.match_type = 'MANUAL'
      )
      AND NOT EXISTS
      (
          SELECT 1 FROM TBL_RECON_GST_MATCH m
          WHERE m.company2bus_acc = @nCompanyRowId
            AND m.match_scope = @sMatchScope
            AND m.return_period = @sReturnPeriod
            AND m.gst_doc2recon_gst_doc = p.row_id
            AND m.match_type = 'MANUAL'
      );

    /* 2. Book rows with no portal document. */
    INSERT INTO TBL_RECON_GST_MATCH
    (
        row_id, company2bus_acc, match_scope, return_period, book_source,
        book_row_id, gst_doc2recon_gst_doc, section,
        book_value, return_value, book_tax, return_tax,
        difference_value, difference_tax, match_status, match_type, match_score,
        reason_code, action_status, create_date, create_user
    )
    SELECT
        NEXT VALUE FOR seq_RECON_GST_MATCH,
        @nCompanyRowId,
        @sMatchScope,
        @sReturnPeriod,
        b.book_source,
        b.row_id,
        NULL,
        'B2B',
        ISNULL(b.taxable_value, 0),
        NULL,
        ISNULL(b.igst, 0) + ISNULL(b.cgst, 0) + ISNULL(b.sgst, 0) + ISNULL(b.cess, 0),
        NULL,
        NULL,
        NULL,
        'MISSING_IN_GSTR1',
        'AUTO_NONE',
        0,
        'NOT_IN_GSTR1',
        'OPEN',
        SYSUTCDATETIME(),
        NULLIF(@nLoginUserRowId, -1)
    FROM TBL_RECON_BOOK_DOC b
    WHERE b.company2bus_acc = @nCompanyRowId
      AND b.book_source = 'SALES'
      AND b.schema_variant IN ('MIGRATED', 'LEGACY')
      AND b.period = @sReturnPeriod
      AND NOT EXISTS
      (
          SELECT 1 FROM TBL_RECON_GST_MATCH m
          WHERE m.company2bus_acc = @nCompanyRowId
            AND m.match_scope = @sMatchScope
            AND m.return_period = @sReturnPeriod
            AND m.book_row_id = b.row_id
      );

    /* 3. Portal documents with no book row (foreign / unrecorded / duplicate). */
    INSERT INTO TBL_RECON_GST_MATCH
    (
        row_id, company2bus_acc, match_scope, return_period, book_source,
        book_row_id, gst_doc2recon_gst_doc, section,
        book_value, return_value, book_tax, return_tax,
        difference_value, difference_tax, match_status, match_type, match_score,
        reason_code, action_status, create_date, create_user
    )
    SELECT
        NEXT VALUE FOR seq_RECON_GST_MATCH,
        @nCompanyRowId,
        @sMatchScope,
        @sReturnPeriod,
        NULL,
        NULL,
        d.row_id,
        d.section,
        NULL,
        ISNULL(d.taxable_value, 0),
        NULL,
        ISNULL(d.igst, 0) + ISNULL(d.cgst, 0) + ISNULL(d.sgst, 0) + ISNULL(d.cess, 0),
        NULL,
        NULL,
        'MISSING_IN_BOOKS',
        'AUTO_NONE',
        0,
        'NOT_IN_BOOKS',
        'OPEN',
        SYSUTCDATETIME(),
        NULLIF(@nLoginUserRowId, -1)
    FROM TBL_RECON_GST_DOC d
    WHERE d.company2bus_acc = @nCompanyRowId
      AND d.return_type = 'GSTR1'
      AND d.return_period = @sReturnPeriod
      AND NOT EXISTS
      (
          SELECT 1 FROM TBL_RECON_GST_MATCH m
          WHERE m.company2bus_acc = @nCompanyRowId
            AND m.match_scope = @sMatchScope
            AND m.return_period = @sReturnPeriod
            AND m.gst_doc2recon_gst_doc = d.row_id
      );

    COMMIT TRANSACTION;

    SELECT
        COUNT(*) AS MatchRows,
        SUM(CASE WHEN match_status = 'MATCHED' THEN 1 ELSE 0 END) AS MatchedRows,
        SUM(CASE WHEN match_status = 'MATCHED_WITH_DIFFERENCE' THEN 1 ELSE 0 END) AS DifferenceRows,
        SUM(CASE WHEN match_status = 'MISSING_IN_GSTR1' THEN 1 ELSE 0 END) AS MissingInGstr1,
        SUM(CASE WHEN match_status = 'MISSING_IN_BOOKS' THEN 1 ELSE 0 END) AS MissingInBooks
    FROM TBL_RECON_GST_MATCH
    WHERE company2bus_acc = @nCompanyRowId
      AND match_scope = @sMatchScope
      AND return_period = @sReturnPeriod;
END
GO
