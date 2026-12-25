/* ============================================================================
   lgt_sp_recon_gst_match_run
   Set-based match for BOOK_VS_GSTR1.  Preserves MANUAL decisions.

   Pass 1: exact match on the stored match_key (GSTIN + counterparty + doc no
           + date + doc type).
   Pass 2: key match on GSTIN + counterparty + doc no + doc type with the
           configured date tolerance.  This prevents a date drift from turning
           an otherwise correct invoice into a missing item.
   B2C / B2CL / B2CS / NIL are aggregate sections. They are included in the
   GSTR-1 vs 3B control but are not invoice-matched against sales books.
   ========================================================================== */
CREATE OR ALTER PROCEDURE lgt_sp_recon_gst_match_run
(
    @nCompanyRowId   INT,
    @sReturnPeriod   VARCHAR(7),
    @sOurGstin       VARCHAR(20) = '',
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
        RAISERROR('MVP supports BOOK_VS_GSTR1 only. Other scopes run through the 2B / 3B control procedures.', 16, 1);
        RETURN;
    END

    DECLARE @nAbsTolerance DECIMAL(18,2) = 1.00;
    DECLARE @nPctTolerance DECIMAL(9,4) = 0.5000;
    DECLARE @nDateTolerance INT = 0;
    SELECT TOP (1)
        @nAbsTolerance  = ISNULL(amount_tolerance_abs, 1.00),
        @nPctTolerance  = ISNULL(amount_tolerance_percent, 0.5000),
        @nDateTolerance = ISNULL(date_tolerance_days, 0)
    FROM TBL_RECON_SETTING
    WHERE company2bus_acc = @nCompanyRowId
      AND recon_type = 'GST'
      AND active = 1
    ORDER BY row_id;

    BEGIN TRANSACTION;

    /* Auto matches are rebuilt. Manual decisions are never touched. */
    DELETE FROM TBL_RECON_GST_MATCH
    WHERE company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR our_gstin = @sOurGstin)
      AND match_scope = @sMatchScope
      AND return_period = @sReturnPeriod
      AND ISNULL(match_type, '') <> 'MANUAL';

    /* Drop decisions whose underlying book/portal document no longer exists. */
    DELETE m
    FROM TBL_RECON_GST_MATCH m
    WHERE m.company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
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

    /* 1. Exact match on the document key, paired by value/tax.
          A customer may reuse a document number (for example a generic
          E0000001 series).  Pairing one portal row per key would let one
          portal document satisfy several book rows and leave the remaining
          portal documents falsely missing. */
    ;WITH Book AS
    (
        SELECT
            b.row_id,
            b.match_key,
            b.taxable_value,
            ISNULL(b.igst, 0) + ISNULL(b.cgst, 0) + ISNULL(b.sgst, 0) + ISNULL(b.cess, 0) AS tax_value
        FROM TBL_RECON_BOOK_DOC b
        WHERE b.company2bus_acc = @nCompanyRowId
          AND (@sOurGstin = '' OR b.gstin = @sOurGstin)
          AND b.book_source = 'SALES'
          AND b.schema_variant IN ('MIGRATED', 'LEGACY')
          AND b.period = @sReturnPeriod
    ),
    Portal AS
    (
        SELECT
            d.row_id,
            d.match_key,
            d.taxable_value,
            ISNULL(d.igst, 0) + ISNULL(d.cgst, 0) + ISNULL(d.sgst, 0) + ISNULL(d.cess, 0) AS tax_value
        FROM TBL_RECON_GST_DOC d
        WHERE d.company2bus_acc = @nCompanyRowId
          AND (@sOurGstin = '' OR d.our_gstin = @sOurGstin)
          AND d.return_type = 'GSTR1'
          AND d.return_period = @sReturnPeriod
    ),
    Candidate AS
    (
        SELECT
            b.row_id AS book_row_id,
            p.row_id AS portal_row_id,
            ROW_NUMBER() OVER
            (
                PARTITION BY b.row_id
                ORDER BY ABS(ISNULL(p.taxable_value, 0) - ISNULL(b.taxable_value, 0)),
                         ABS(p.tax_value - b.tax_value),
                         p.row_id
            ) AS book_rank,
            ROW_NUMBER() OVER
            (
                PARTITION BY p.row_id
                ORDER BY ABS(ISNULL(p.taxable_value, 0) - ISNULL(b.taxable_value, 0)),
                         ABS(p.tax_value - b.tax_value),
                         b.row_id
            ) AS portal_rank
        FROM Book b
        JOIN Portal p
          ON p.match_key = b.match_key
        WHERE ABS(ISNULL(p.taxable_value, 0) - ISNULL(b.taxable_value, 0)) <= @nAbsTolerance
          AND ABS(p.tax_value - b.tax_value) <= @nAbsTolerance
          AND NOT EXISTS
          (
              SELECT 1 FROM TBL_RECON_GST_MATCH m
              WHERE m.company2bus_acc = @nCompanyRowId
                AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
                AND m.match_scope = @sMatchScope
                AND m.return_period = @sReturnPeriod
                AND m.book_row_id = b.row_id
                AND m.match_type = 'MANUAL'
          )
          AND NOT EXISTS
          (
              SELECT 1 FROM TBL_RECON_GST_MATCH m
              WHERE m.company2bus_acc = @nCompanyRowId
                AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
                AND m.match_scope = @sMatchScope
                AND m.return_period = @sReturnPeriod
                AND m.gst_doc2recon_gst_doc = p.row_id
                AND m.match_type = 'MANUAL'
          )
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
        'MATCHED',
        'AUTO_EXACT',
        100,
        NULL,
        'OPEN',
        SYSUTCDATETIME(),
        NULLIF(@nLoginUserRowId, -1)
    FROM Candidate c
    JOIN TBL_RECON_BOOK_DOC b ON b.row_id = c.book_row_id
    JOIN TBL_RECON_GST_DOC p ON p.row_id = c.portal_row_id
    WHERE c.book_rank = 1
      AND c.portal_rank = 1;

    /* 1b. Key match with date tolerance.  The key excludes the date so a small
           date drift does not create a false missing invoice. */
    ;WITH BookCandidate AS
    (
        SELECT
            b.*,
            ROW_NUMBER() OVER
            (
                PARTITION BY b.gstin, b.counterparty_gstin, b.doc_no, b.doc_type
                ORDER BY b.row_id
            ) AS rn
        FROM TBL_RECON_BOOK_DOC b
        WHERE b.company2bus_acc = @nCompanyRowId
          AND (@sOurGstin = '' OR b.gstin = @sOurGstin)
          AND b.book_source = 'SALES'
          AND b.schema_variant IN ('MIGRATED', 'LEGACY')
          AND b.period = @sReturnPeriod
          AND ISNULL(b.doc_no, '') <> ''
          AND ISNULL(b.counterparty_gstin, '') <> ''
          AND NOT EXISTS
          (
              SELECT 1 FROM TBL_RECON_GST_MATCH m
              WHERE m.company2bus_acc = @nCompanyRowId
                AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
                AND m.match_scope = @sMatchScope
                AND m.return_period = @sReturnPeriod
                AND m.book_row_id = b.row_id
          )
    ),
    PortalCandidate AS
    (
        SELECT
            d.*,
            ROW_NUMBER() OVER
            (
                PARTITION BY d.our_gstin, d.counterparty_gstin, d.doc_no, d.doc_type
                ORDER BY d.row_id
            ) AS rn
        FROM TBL_RECON_GST_DOC d
        WHERE d.company2bus_acc = @nCompanyRowId
          AND (@sOurGstin = '' OR d.our_gstin = @sOurGstin)
          AND d.return_type = 'GSTR1'
          AND d.return_period = @sReturnPeriod
          AND ISNULL(d.doc_no, '') <> ''
          AND ISNULL(d.counterparty_gstin, '') <> ''
          AND d.section NOT IN ('B2CS', 'B2CSA', 'B2CL', 'B2CLA', 'NIL')
          AND NOT EXISTS
          (
              SELECT 1 FROM TBL_RECON_GST_MATCH m
              WHERE m.company2bus_acc = @nCompanyRowId
                AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
                AND m.match_scope = @sMatchScope
                AND m.return_period = @sReturnPeriod
                AND m.gst_doc2recon_gst_doc = d.row_id
          )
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
             AND ABS(DATEDIFF(DAY, b.doc_date, p.doc_date)) <= @nDateTolerance
                THEN 'MATCHED'
            ELSE 'MATCHED_WITH_DIFFERENCE'
        END,
        'AUTO_NORMALIZED',
        90,
        CASE
            WHEN ABS(DATEDIFF(DAY, b.doc_date, p.doc_date)) > @nDateTolerance THEN 'DATE_DIFFERENCE'
            WHEN ABS(ISNULL(p.taxable_value, 0) - ISNULL(b.taxable_value, 0)) > @nAbsTolerance
              OR ABS((ISNULL(p.igst, 0) + ISNULL(p.cgst, 0) + ISNULL(p.sgst, 0) + ISNULL(p.cess, 0))
                   - (ISNULL(b.igst, 0) + ISNULL(b.cgst, 0) + ISNULL(b.sgst, 0) + ISNULL(b.cess, 0))) > @nAbsTolerance
                THEN 'VALUE_DIFFERENCE'
            ELSE NULL
        END,
        'OPEN',
        SYSUTCDATETIME(),
        NULLIF(@nLoginUserRowId, -1)
    FROM BookCandidate b
    JOIN PortalCandidate p
      ON p.our_gstin = b.gstin
     AND p.counterparty_gstin = b.counterparty_gstin
     AND p.doc_no = b.doc_no
     AND p.doc_type = b.doc_type
     AND p.rn = b.rn;

    /* 2. Book rows with no portal document. */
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
      AND (@sOurGstin = '' OR b.gstin = @sOurGstin)
      AND b.book_source = 'SALES'
      AND b.schema_variant IN ('MIGRATED', 'LEGACY')
      AND b.period = @sReturnPeriod
      AND NOT EXISTS
      (
          SELECT 1 FROM TBL_RECON_GST_MATCH m
          WHERE m.company2bus_acc = @nCompanyRowId
            AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
            AND m.match_scope = @sMatchScope
            AND m.return_period = @sReturnPeriod
            AND m.book_row_id = b.row_id
      );

    /* 3. Portal documents with no book row.  B2C/B2CL/B2CS/NIL are aggregate
          sections and are not invoice-matched against sales books. */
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
      AND (@sOurGstin = '' OR d.our_gstin = @sOurGstin)
      AND d.return_type = 'GSTR1'
      AND d.return_period = @sReturnPeriod
      AND ISNULL(d.section, '') NOT IN ('B2CS', 'B2CSA', 'B2CL', 'B2CLA', 'NIL')
      AND NOT EXISTS
      (
          SELECT 1 FROM TBL_RECON_GST_MATCH m
          WHERE m.company2bus_acc = @nCompanyRowId
            AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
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
        SUM(CASE WHEN match_status = 'MISSING_IN_BOOKS' THEN 1 ELSE 0 END) AS MissingInBooks,
        (SELECT COUNT(*)
         FROM TBL_RECON_GST_DOC d
         WHERE d.company2bus_acc = @nCompanyRowId
           AND (@sOurGstin = '' OR d.our_gstin = @sOurGstin)
           AND d.return_type = 'GSTR1'
           AND d.return_period = @sReturnPeriod
           AND d.section IN ('B2CS', 'B2CSA', 'B2CL', 'B2CLA', 'NIL')) AS B2cRows
    FROM TBL_RECON_GST_MATCH
    WHERE company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR our_gstin = @sOurGstin)
      AND match_scope = @sMatchScope
      AND return_period = @sReturnPeriod;
END
GO
