/* ============================================================================
   lgt_sp_recon_gst_match_run_2b
   BOOK_VS_GSTR2B match.

   Two passes:
     1. Document match on our GSTIN + supplier GSTIN + normalised invoice no
        + doc type. Date is compared with a tolerance, not part of the key.
     2. If TBL_RECON_SETTING.allow_aggregate_match = 1, the remaining book and
        portal documents are grouped by supplier GSTIN for the period and
        compared as supplier-period totals. This is required for legacy books
        where the invoice number is missing or free text.

   Manual decisions are preserved, exactly like the GSTR-1 match procedure.
   ========================================================================== */
CREATE OR ALTER PROCEDURE lgt_sp_recon_gst_match_run_2b
(
    @nCompanyRowId   INT,
    @sReturnPeriod   VARCHAR(7),
    @sOurGstin       VARCHAR(20) = '',
    @sMatchScope     VARCHAR(30) = 'BOOK_VS_GSTR2B',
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
    IF @sMatchScope <> 'BOOK_VS_GSTR2B'
    BEGIN
        RAISERROR('This procedure supports BOOK_VS_GSTR2B only.', 16, 1);
        RETURN;
    END

    DECLARE @nAbsTolerance DECIMAL(18,2) = 1.00;
    DECLARE @nPctTolerance DECIMAL(9,4) = 0.5000;
    DECLARE @nDateTolerance INT = 0;
    DECLARE @bAggregate BIT = 0;

    SELECT TOP (1)
        @nAbsTolerance  = ISNULL(amount_tolerance_abs, 1.00),
        @nPctTolerance  = ISNULL(amount_tolerance_percent, 0.5000),
        @nDateTolerance = ISNULL(date_tolerance_days, 0),
        @bAggregate     = ISNULL(allow_aggregate_match, 0)
    FROM TBL_RECON_SETTING
    WHERE company2bus_acc = @nCompanyRowId
      AND recon_type = 'GST'
      AND active = 1
    ORDER BY row_id;

    BEGIN TRANSACTION;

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

    /* ------------------------------------------------------------------
       Stage the book purchase side.
       ------------------------------------------------------------------ */
    IF OBJECT_ID('tempdb..#Book') IS NOT NULL DROP TABLE #Book;
    SELECT
        b.row_id,
        b.gstin,
        b.counterparty_gstin,
        b.doc_no,
        b.doc_type,
        b.doc_date,
        ISNULL(b.taxable_value, 0) AS taxable_value,
        ISNULL(b.igst, 0) + ISNULL(b.cgst, 0) + ISNULL(b.sgst, 0) + ISNULL(b.cess, 0) AS tax,
        b.counterparty_name,
        CASE
            WHEN ISNULL(b.doc_no, '') <> '' AND ISNULL(b.counterparty_gstin, '') <> ''
            THEN ROW_NUMBER() OVER
                 (
                     PARTITION BY b.gstin, b.counterparty_gstin, b.doc_no, b.doc_type
                     ORDER BY b.row_id
                 )
            ELSE NULL
        END AS key_rn
    INTO #Book
    FROM TBL_RECON_BOOK_DOC b
    WHERE b.company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR b.gstin = @sOurGstin)
      AND b.book_source = 'PURCHASE'
      AND b.period = @sReturnPeriod;

    /* ------------------------------------------------------------------
       Stage the GSTR-2B side.
       ------------------------------------------------------------------ */
    IF OBJECT_ID('tempdb..#Portal') IS NOT NULL DROP TABLE #Portal;
    SELECT
        d.row_id,
        d.our_gstin,
        d.counterparty_gstin,
        d.doc_no,
        d.doc_type,
        d.doc_date,
        ISNULL(d.taxable_value, 0) AS taxable_value,
        ISNULL(d.igst, 0) + ISNULL(d.cgst, 0) + ISNULL(d.sgst, 0) + ISNULL(d.cess, 0) AS tax,
        d.counterparty_name,
        d.section,
        CASE
            WHEN ISNULL(d.doc_no, '') <> '' AND ISNULL(d.counterparty_gstin, '') <> ''
            THEN ROW_NUMBER() OVER
                 (
                     PARTITION BY d.our_gstin, d.counterparty_gstin, d.doc_no, d.doc_type
                     ORDER BY d.row_id
                 )
            ELSE NULL
        END AS key_rn
    INTO #Portal
    FROM TBL_RECON_GST_DOC d
    WHERE d.company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR d.our_gstin = @sOurGstin)
      AND d.return_type = 'GSTR2B'
      AND d.return_period = @sReturnPeriod;

    /* ------------------------------------------------------------------
       1. Document match.
       ------------------------------------------------------------------ */
    INSERT INTO TBL_RECON_GST_MATCH
    (
        row_id, company2bus_acc, our_gstin, match_scope, return_period, book_source,
        book_row_id, gst_doc2recon_gst_doc, section,
        book_value, return_value, book_tax, return_tax,
        difference_value, difference_tax, match_status, match_type, match_score,
        reason_code, action_status, counterparty_gstin, counterparty_name,
        book_doc_count, return_doc_count,
        create_date, create_user
    )
    SELECT
        NEXT VALUE FOR seq_RECON_GST_MATCH,
        @nCompanyRowId,
        @sOurGstin,
        @sMatchScope,
        @sReturnPeriod,
        'PURCHASE',
        b.row_id,
        p.row_id,
        p.section,
        b.taxable_value,
        p.taxable_value,
        b.tax,
        p.tax,
        p.taxable_value - b.taxable_value,
        p.tax - b.tax,
        CASE
            WHEN ABS(p.taxable_value - b.taxable_value)
                 <= @nAbsTolerance + (ABS(p.taxable_value) * @nPctTolerance / 100.0)
             AND ABS(p.tax - b.tax)
                 <= @nAbsTolerance + (ABS(p.tax) * @nPctTolerance / 100.0)
             AND ABS(DATEDIFF(DAY, b.doc_date, p.doc_date)) <= @nDateTolerance
                THEN 'MATCHED'
            ELSE 'MATCHED_WITH_DIFFERENCE'
        END,
        'AUTO_EXACT',
        100,
        CASE
            WHEN ABS(p.taxable_value - b.taxable_value)
                 <= @nAbsTolerance + (ABS(p.taxable_value) * @nPctTolerance / 100.0)
             AND ABS(p.tax - b.tax)
                 <= @nAbsTolerance + (ABS(p.tax) * @nPctTolerance / 100.0)
             AND ABS(DATEDIFF(DAY, b.doc_date, p.doc_date)) <= @nDateTolerance
                THEN NULL
            WHEN ABS(p.taxable_value - b.taxable_value)
                 <= @nAbsTolerance + (ABS(p.taxable_value) * @nPctTolerance / 100.0)
             AND ABS(p.tax - b.tax)
                 <= @nAbsTolerance + (ABS(p.tax) * @nPctTolerance / 100.0)
                THEN 'DATE_DIFFERENCE'
            ELSE 'VALUE_DIFFERENCE'
        END,
        'OPEN',
        b.counterparty_gstin,
        b.counterparty_name,
        1,
        1,
        SYSUTCDATETIME(),
        NULLIF(@nLoginUserRowId, -1)
    FROM #Book b
    JOIN #Portal p
      ON p.our_gstin = b.gstin
     AND p.counterparty_gstin = b.counterparty_gstin
     AND p.doc_no = b.doc_no
     AND p.doc_type = b.doc_type
     AND p.key_rn = 1
    WHERE b.key_rn = 1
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
      );

    /* ------------------------------------------------------------------
       2a. Aggregate fallback.
       ------------------------------------------------------------------ */
    IF @bAggregate = 1
    BEGIN
        IF OBJECT_ID('tempdb..#UnmatchedBook') IS NOT NULL DROP TABLE #UnmatchedBook;
        SELECT b.*
        INTO #UnmatchedBook
        FROM #Book b
        WHERE NOT EXISTS
        (
            SELECT 1 FROM TBL_RECON_GST_MATCH m
            WHERE m.company2bus_acc = @nCompanyRowId
              AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
              AND m.match_scope = @sMatchScope
              AND m.return_period = @sReturnPeriod
              AND m.book_row_id = b.row_id
        );

        IF OBJECT_ID('tempdb..#UnmatchedPortal') IS NOT NULL DROP TABLE #UnmatchedPortal;
        SELECT p.*
        INTO #UnmatchedPortal
        FROM #Portal p
        WHERE NOT EXISTS
        (
            SELECT 1 FROM TBL_RECON_GST_MATCH m
            WHERE m.company2bus_acc = @nCompanyRowId
              AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
              AND m.match_scope = @sMatchScope
              AND m.return_period = @sReturnPeriod
              AND m.gst_doc2recon_gst_doc = p.row_id
        );

        ;WITH BookGroup AS
        (
            SELECT
                gstin,
                counterparty_gstin,
                MAX(counterparty_name) AS counterparty_name,
                COUNT(*) AS doc_count,
                SUM(taxable_value) AS taxable_value,
                SUM(tax) AS tax
            FROM #UnmatchedBook
            WHERE ISNULL(counterparty_gstin, '') <> ''
            GROUP BY gstin, counterparty_gstin
        ),
        PortalGroup AS
        (
            SELECT
                our_gstin AS gstin,
                counterparty_gstin,
                MAX(counterparty_name) AS counterparty_name,
                COUNT(*) AS doc_count,
                SUM(taxable_value) AS taxable_value,
                SUM(tax) AS tax
            FROM #UnmatchedPortal
            WHERE ISNULL(counterparty_gstin, '') <> ''
            GROUP BY our_gstin, counterparty_gstin
        ),
        Grouped AS
        (
            SELECT
                COALESCE(b.gstin, p.gstin) AS gstin,
                COALESCE(b.counterparty_gstin, p.counterparty_gstin) AS counterparty_gstin,
                COALESCE(b.counterparty_name, p.counterparty_name) AS counterparty_name,
                ISNULL(b.doc_count, 0) AS book_count,
                ISNULL(p.doc_count, 0) AS portal_count,
                ISNULL(b.taxable_value, 0) AS book_value,
                ISNULL(p.taxable_value, 0) AS portal_value,
                ISNULL(b.tax, 0) AS book_tax,
                ISNULL(p.tax, 0) AS portal_tax
            FROM BookGroup b
            FULL OUTER JOIN PortalGroup p
              ON p.gstin = b.gstin
             AND p.counterparty_gstin = b.counterparty_gstin
        )
        INSERT INTO TBL_RECON_GST_MATCH
        (
            row_id, company2bus_acc, our_gstin, match_scope, return_period, book_source,
            book_row_id, gst_doc2recon_gst_doc, section,
            book_value, return_value, book_tax, return_tax,
            difference_value, difference_tax, match_status, match_type, match_score,
            reason_code, action_status, counterparty_gstin, counterparty_name,
            book_doc_count, return_doc_count,
            create_date, create_user
        )
        SELECT
            NEXT VALUE FOR seq_RECON_GST_MATCH,
            @nCompanyRowId,
        @sOurGstin,
            @sMatchScope,
            @sReturnPeriod,
            'PURCHASE',
            NULL,
            NULL,
            'AGG',
            g.book_value,
            g.portal_value,
            g.book_tax,
            g.portal_tax,
            g.portal_value - g.book_value,
            g.portal_tax - g.book_tax,
            CASE
                WHEN g.book_count > 0 AND g.portal_count > 0
                 AND ABS(g.portal_value - g.book_value)
                     <= @nAbsTolerance + (ABS(g.portal_value) * @nPctTolerance / 100.0)
                 AND ABS(g.portal_tax - g.book_tax)
                     <= @nAbsTolerance + (ABS(g.portal_tax) * @nPctTolerance / 100.0)
                    THEN 'MATCHED'
                WHEN g.book_count > 0 AND g.portal_count > 0
                    THEN 'MATCHED_WITH_DIFFERENCE'
                WHEN g.book_count > 0
                    THEN 'MISSING_IN_GSTR2B'
                ELSE 'MISSING_IN_BOOKS'
            END,
            'AUTO_AGGREGATE',
            50,
            CASE
                WHEN g.book_count > 0 AND g.portal_count > 0 THEN 'AGGREGATE_SUPPLIER_PERIOD'
                WHEN g.book_count > 0 THEN 'NOT_IN_GSTR2B'
                ELSE 'NOT_IN_BOOKS'
            END,
            'OPEN',
            g.counterparty_gstin,
            g.counterparty_name,
            g.book_count,
            g.portal_count,
            SYSUTCDATETIME(),
            NULLIF(@nLoginUserRowId, -1)
        FROM Grouped g
        WHERE NOT EXISTS
        (
            SELECT 1 FROM TBL_RECON_GST_MATCH m
            WHERE m.company2bus_acc = @nCompanyRowId
              AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
              AND m.match_scope = @sMatchScope
              AND m.return_period = @sReturnPeriod
              AND m.match_type = 'MANUAL'
              AND m.counterparty_gstin = g.counterparty_gstin
        );

        /* Rows without a supplier GSTIN cannot be aggregated safely. */
        INSERT INTO TBL_RECON_GST_MATCH
        (
            row_id, company2bus_acc, our_gstin, match_scope, return_period, book_source,
            book_row_id, gst_doc2recon_gst_doc, section,
            book_value, return_value, book_tax, return_tax,
            difference_value, difference_tax, match_status, match_type, match_score,
            reason_code, action_status, counterparty_gstin, counterparty_name,
            book_doc_count, return_doc_count,
            create_date, create_user
        )
        SELECT
            NEXT VALUE FOR seq_RECON_GST_MATCH,
            @nCompanyRowId,
        @sOurGstin,
            @sMatchScope,
            @sReturnPeriod,
            'PURCHASE',
            b.row_id,
            NULL,
            'B2B',
            b.taxable_value,
            NULL,
            b.tax,
            NULL,
            NULL,
            NULL,
            'MISSING_IN_GSTR2B',
            'AUTO_NONE',
            0,
            'COUNTERPARTY_GSTIN_MISSING',
            'OPEN',
            NULL,
            b.counterparty_name,
            1,
            0,
            SYSUTCDATETIME(),
            NULLIF(@nLoginUserRowId, -1)
        FROM #UnmatchedBook b
        WHERE ISNULL(b.counterparty_gstin, '') = '';

        INSERT INTO TBL_RECON_GST_MATCH
        (
            row_id, company2bus_acc, our_gstin, match_scope, return_period, book_source,
            book_row_id, gst_doc2recon_gst_doc, section,
            book_value, return_value, book_tax, return_tax,
            difference_value, difference_tax, match_status, match_type, match_score,
            reason_code, action_status, counterparty_gstin, counterparty_name,
            book_doc_count, return_doc_count,
            create_date, create_user
        )
        SELECT
            NEXT VALUE FOR seq_RECON_GST_MATCH,
            @nCompanyRowId,
        @sOurGstin,
            @sMatchScope,
            @sReturnPeriod,
            NULL,
            NULL,
            p.row_id,
            p.section,
            NULL,
            p.taxable_value,
            NULL,
            p.tax,
            NULL,
            NULL,
            'MISSING_IN_BOOKS',
            'AUTO_NONE',
            0,
            'COUNTERPARTY_GSTIN_MISSING',
            'OPEN',
            NULL,
            p.counterparty_name,
            0,
            1,
            SYSUTCDATETIME(),
            NULLIF(@nLoginUserRowId, -1)
        FROM #UnmatchedPortal p
        WHERE ISNULL(p.counterparty_gstin, '') = '';
    END
    ELSE
    BEGIN
        /* No aggregate fallback: report every residual document. */
        INSERT INTO TBL_RECON_GST_MATCH
        (
            row_id, company2bus_acc, our_gstin, match_scope, return_period, book_source,
            book_row_id, gst_doc2recon_gst_doc, section,
            book_value, return_value, book_tax, return_tax,
            difference_value, difference_tax, match_status, match_type, match_score,
            reason_code, action_status, counterparty_gstin, counterparty_name,
            book_doc_count, return_doc_count,
            create_date, create_user
        )
        SELECT
            NEXT VALUE FOR seq_RECON_GST_MATCH,
            @nCompanyRowId,
        @sOurGstin,
            @sMatchScope,
            @sReturnPeriod,
            'PURCHASE',
            b.row_id,
            NULL,
            'B2B',
            b.taxable_value,
            NULL,
            b.tax,
            NULL,
            NULL,
            NULL,
            'MISSING_IN_GSTR2B',
            'AUTO_NONE',
            0,
            CASE WHEN ISNULL(b.counterparty_gstin, '') = '' THEN 'COUNTERPARTY_GSTIN_MISSING' ELSE 'NOT_IN_GSTR2B' END,
            'OPEN',
            b.counterparty_gstin,
            b.counterparty_name,
            1,
            0,
            SYSUTCDATETIME(),
            NULLIF(@nLoginUserRowId, -1)
        FROM #Book b
        WHERE NOT EXISTS
        (
            SELECT 1 FROM TBL_RECON_GST_MATCH m
            WHERE m.company2bus_acc = @nCompanyRowId
              AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
              AND m.match_scope = @sMatchScope
              AND m.return_period = @sReturnPeriod
              AND m.book_row_id = b.row_id
        );

        INSERT INTO TBL_RECON_GST_MATCH
        (
            row_id, company2bus_acc, our_gstin, match_scope, return_period, book_source,
            book_row_id, gst_doc2recon_gst_doc, section,
            book_value, return_value, book_tax, return_tax,
            difference_value, difference_tax, match_status, match_type, match_score,
            reason_code, action_status, counterparty_gstin, counterparty_name,
            book_doc_count, return_doc_count,
            create_date, create_user
        )
        SELECT
            NEXT VALUE FOR seq_RECON_GST_MATCH,
            @nCompanyRowId,
        @sOurGstin,
            @sMatchScope,
            @sReturnPeriod,
            NULL,
            NULL,
            p.row_id,
            p.section,
            NULL,
            p.taxable_value,
            NULL,
            p.tax,
            NULL,
            NULL,
            'MISSING_IN_BOOKS',
            'AUTO_NONE',
            0,
            'NOT_IN_BOOKS',
            'OPEN',
            p.counterparty_gstin,
            p.counterparty_name,
            0,
            1,
            SYSUTCDATETIME(),
            NULLIF(@nLoginUserRowId, -1)
        FROM #Portal p
        WHERE NOT EXISTS
        (
            SELECT 1 FROM TBL_RECON_GST_MATCH m
            WHERE m.company2bus_acc = @nCompanyRowId
              AND (@sOurGstin = '' OR m.our_gstin = @sOurGstin)
              AND m.match_scope = @sMatchScope
              AND m.return_period = @sReturnPeriod
              AND m.gst_doc2recon_gst_doc = p.row_id
        );
    END

    COMMIT TRANSACTION;

    SELECT
        COUNT(*) AS MatchRows,
        SUM(CASE WHEN match_status = 'MATCHED' THEN 1 ELSE 0 END) AS MatchedRows,
        SUM(CASE WHEN match_status = 'MATCHED_WITH_DIFFERENCE' THEN 1 ELSE 0 END) AS DifferenceRows,
        SUM(CASE WHEN match_status = 'MISSING_IN_GSTR2B' THEN 1 ELSE 0 END) AS MissingInGstr2B,
        SUM(CASE WHEN match_status = 'MISSING_IN_BOOKS' THEN 1 ELSE 0 END) AS MissingInBooks,
        SUM(CASE WHEN match_type = 'AUTO_AGGREGATE' THEN 1 ELSE 0 END) AS AggregateRows
    FROM TBL_RECON_GST_MATCH
    WHERE company2bus_acc = @nCompanyRowId
      AND (@sOurGstin = '' OR our_gstin = @sOurGstin)
      AND match_scope = @sMatchScope
      AND return_period = @sReturnPeriod;
END
GO
