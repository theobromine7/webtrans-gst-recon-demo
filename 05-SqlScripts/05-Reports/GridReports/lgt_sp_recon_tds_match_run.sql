/* ============================================================================
   lgt_sp_recon_tds_match_run
   Set-based TDS receivable controls.  Preserves MANUAL decisions.

   @sMatchScope:
     BOOK_VS_STATEMENT -> receipt TDS aggregated by deductor+quarter vs the
                          imported 26AS/AIS/16A/template statement lines.
     RECEIPT_VS_LEDGER -> receipt TDS total vs the TDS Receivable ledger total
                          for the quarter (a data-quality control).
   ========================================================================== */
CREATE OR ALTER PROCEDURE lgt_sp_recon_tds_match_run
(
    @nCompanyRowId   INT,
    @sTaxYear        VARCHAR(7),
    @sQuarter        VARCHAR(7),
    @sMatchScope     VARCHAR(30) = 'BOOK_VS_STATEMENT',
    @nLoginUserRowId INT = -1
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @sScope VARCHAR(30) = UPPER(LTRIM(RTRIM(ISNULL(@sMatchScope, 'BOOK_VS_STATEMENT'))));
    DECLARE @sTy VARCHAR(7) = NULLIF(LTRIM(RTRIM(ISNULL(@sTaxYear, ''))), '');
    DECLARE @sQ  VARCHAR(7) = NULLIF(LTRIM(RTRIM(ISNULL(@sQuarter, ''))), '');

    IF @nCompanyRowId IS NULL OR @nCompanyRowId <= 0
    BEGIN
        RAISERROR('A valid company is required.', 16, 1);
        RETURN;
    END

    DECLARE @nAbsTolerance DECIMAL(18,2) = 1.00;
    SELECT TOP (1) @nAbsTolerance = ISNULL(amount_tolerance_abs, 1.00)
    FROM TBL_RECON_SETTING
    WHERE company2bus_acc = @nCompanyRowId
      AND recon_type = 'TDS'
      AND active = 1
    ORDER BY row_id;

    BEGIN TRANSACTION;

    /* Clear this scope's automatic rows (manual decisions survive). */
    DELETE FROM TBL_RECON_TDS_MATCH
    WHERE company2bus_acc = @nCompanyRowId
      AND match_scope = @sScope
      AND (@sTy IS NULL OR tax_year = @sTy OR tax_year IS NULL)
      AND (@sQ  IS NULL OR quarter  = @sQ  OR quarter  IS NULL)
      AND ISNULL(match_type, '') <> 'MANUAL';

    IF @sScope = 'BOOK_VS_STATEMENT'
    BEGIN
        ;WITH BookKey AS
        (
            SELECT
                COALESCE(NULLIF(counterparty_tan, ''),
                         NULLIF(counterparty_pan, ''),
                         UPPER(ISNULL(counterparty_name, ''))) AS deductor_key,
                MAX(counterparty_name) AS deductor_name,
                MAX(counterparty_tan)  AS deductor_tan,
                MAX(counterparty_pan)  AS deductor_pan,
                tax_year,
                quarter,
                SUM(ISNULL(tds_amount, 0))   AS book_tds,
                SUM(ISNULL(gross_amount, 0)) AS book_gross,
                COUNT(*)                     AS book_doc_count
            FROM TBL_RECON_TDS_BOOK
            WHERE company2bus_acc = @nCompanyRowId
              AND book_source = 'RECEIPT'
              AND (@sTy IS NULL OR tax_year = @sTy)
              AND (@sQ  IS NULL OR quarter  = @sQ)
            GROUP BY
                COALESCE(NULLIF(counterparty_tan, ''),
                         NULLIF(counterparty_pan, ''),
                         UPPER(ISNULL(counterparty_name, ''))),
                tax_year, quarter
        ),
        EntryKey AS
        (
            SELECT
                COALESCE(NULLIF(deductor_tan, ''),
                         NULLIF(deductor_pan, ''),
                         UPPER(ISNULL(deductor_name, ''))) AS deductor_key,
                MAX(deductor_name) AS deductor_name,
                MAX(deductor_tan)  AS deductor_tan,
                MAX(deductor_pan)  AS deductor_pan,
                tax_year,
                quarter,
                SUM(ISNULL(tds_amount, 0))   AS entry_tds,
                SUM(ISNULL(gross_amount, 0)) AS entry_gross,
                COUNT(*)                     AS entry_doc_count
            FROM TBL_RECON_TDS_ENTRY
            WHERE company2bus_acc = @nCompanyRowId
              AND (@sTy IS NULL OR tax_year = @sTy)
              AND (@sQ  IS NULL OR quarter  = @sQ)
            GROUP BY
                COALESCE(NULLIF(deductor_tan, ''),
                         NULLIF(deductor_pan, ''),
                         UPPER(ISNULL(deductor_name, ''))),
                tax_year, quarter
        ),
        Combined AS
        (
            SELECT
                COALESCE(b.deductor_key, e.deductor_key) AS deductor_key,
                COALESCE(b.tax_year, e.tax_year)         AS tax_year,
                COALESCE(b.quarter, e.quarter)           AS quarter,
                COALESCE(b.deductor_name, e.deductor_name) AS deductor_name,
                COALESCE(b.deductor_tan, e.deductor_tan) AS deductor_tan,
                COALESCE(b.deductor_pan, e.deductor_pan) AS deductor_pan,
                ISNULL(b.book_tds, 0)      AS book_tds,
                ISNULL(b.book_gross, 0)    AS book_gross,
                ISNULL(b.book_doc_count, 0) AS book_doc_count,
                ISNULL(e.entry_tds, 0)     AS entry_tds,
                ISNULL(e.entry_gross, 0)   AS entry_gross,
                ISNULL(e.entry_doc_count, 0) AS entry_doc_count
            FROM BookKey b
            FULL OUTER JOIN EntryKey e
              ON e.deductor_key = b.deductor_key
             AND e.tax_year = b.tax_year
             AND e.quarter = b.quarter
        )
        INSERT INTO TBL_RECON_TDS_MATCH
        (
            row_id, company2bus_acc, match_scope, tax_year, quarter, return_period,
            section_code, book_row_id, tds_entry_row_id,
            counterparty_name, counterparty_tan, counterparty_pan,
            book_gross, book_tds, statement_gross, statement_tds,
            difference_gross, difference_tds,
            match_status, match_type, match_score, reason_code, action_status,
            book_doc_count, entry_doc_count, create_date, create_user
        )
        SELECT
            NEXT VALUE FOR seq_RECON_TDS_MATCH,
            @nCompanyRowId,
            'BOOK_VS_STATEMENT',
            c.tax_year,
            c.quarter,
            CASE WHEN c.quarter IS NOT NULL AND LEN(c.quarter) = 7
                 THEN CONCAT(LEFT(c.quarter, 4), '-', RIGHT(c.quarter, 1)) END,
            NULL,
            NULL,
            NULL,
            c.deductor_name,
            c.deductor_tan,
            c.deductor_pan,
            c.book_gross,
            c.book_tds,
            c.entry_gross,
            c.entry_tds,
            c.entry_gross - c.book_gross,
            c.entry_tds - c.book_tds,
            CASE
                WHEN c.book_doc_count = 0 THEN 'MISSING_IN_BOOKS'
                WHEN c.entry_doc_count = 0 THEN 'MISSING_IN_STATEMENT'
                WHEN ABS(c.entry_tds - c.book_tds) <= @nAbsTolerance THEN 'MATCHED'
                WHEN c.entry_tds < c.book_tds THEN 'TDS_SHORT_CREDITED'
                ELSE 'TDS_EXCESS_CREDITED'
            END,
            'AUTO_AGGREGATE',
            90,
            CASE
                WHEN c.book_doc_count = 0 THEN 'TDS_CREDIT_MISSING'
                WHEN c.entry_doc_count = 0 THEN 'TDS_CREDIT_NOT_IN_BOOKS'
                WHEN ABS(c.entry_tds - c.book_tds) <= @nAbsTolerance THEN NULL
                WHEN c.entry_tds < c.book_tds THEN 'TDS_SHORT'
                ELSE 'TDS_EXCESS'
            END,
            'OPEN',
            c.book_doc_count,
            c.entry_doc_count,
            SYSUTCDATETIME(),
            NULLIF(@nLoginUserRowId, -1)
        FROM Combined c
        WHERE NOT EXISTS
        (
            SELECT 1 FROM TBL_RECON_TDS_MATCH m
            WHERE m.company2bus_acc = @nCompanyRowId
              AND m.match_scope = 'BOOK_VS_STATEMENT'
              AND m.match_type = 'MANUAL'
              AND ISNULL(m.counterparty_tan, '') = ISNULL(c.deductor_tan, '')
              AND ISNULL(m.counterparty_pan, '') = ISNULL(c.deductor_pan, '')
              AND ISNULL(m.quarter, '') = ISNULL(c.quarter, '')
        );
    END

    IF @sScope = 'RECEIPT_VS_LEDGER'
    BEGIN
        ;WITH Totals AS
        (
            SELECT
                tax_year,
                quarter,
                SUM(CASE WHEN book_source = 'RECEIPT' THEN ISNULL(tds_amount, 0) ELSE 0 END) AS receipt_tds,
                SUM(CASE WHEN book_source = 'LEDGER'  THEN ISNULL(tds_amount, 0) ELSE 0 END) AS ledger_tds
            FROM TBL_RECON_TDS_BOOK
            WHERE company2bus_acc = @nCompanyRowId
              AND (@sTy IS NULL OR tax_year = @sTy)
              AND (@sQ  IS NULL OR quarter  = @sQ)
            GROUP BY tax_year, quarter
        )
        INSERT INTO TBL_RECON_TDS_MATCH
        (
            row_id, company2bus_acc, match_scope, tax_year, quarter, return_period,
            section_code, book_row_id, tds_entry_row_id,
            counterparty_name, counterparty_tan, counterparty_pan,
            book_gross, book_tds, statement_gross, statement_tds,
            difference_gross, difference_tds,
            match_status, match_type, match_score, reason_code, action_status,
            book_doc_count, entry_doc_count, create_date, create_user
        )
        SELECT
            NEXT VALUE FOR seq_RECON_TDS_MATCH,
            @nCompanyRowId,
            'RECEIPT_VS_LEDGER',
            t.tax_year,
            t.quarter,
            CASE WHEN t.quarter IS NOT NULL AND LEN(t.quarter) = 7
                 THEN CONCAT(LEFT(t.quarter, 4), '-', RIGHT(t.quarter, 1)) END,
            NULL, NULL, NULL,
            'Receipt TDS vs TDS Receivable ledger',
            NULL, NULL,
            NULL,
            t.receipt_tds,
            NULL,
            t.ledger_tds,
            NULL,
            t.ledger_tds - t.receipt_tds,
            CASE WHEN ABS(t.ledger_tds - t.receipt_tds) <= @nAbsTolerance
                 THEN 'MATCHED' ELSE 'RECEIPT_LEDGER_GAP' END,
            'AUTO_AGGREGATE',
            90,
            CASE WHEN ABS(t.ledger_tds - t.receipt_tds) <= @nAbsTolerance
                 THEN NULL ELSE 'RECEIPT_LEDGER_GAP' END,
            'OPEN',
            NULL, NULL,
            SYSUTCDATETIME(),
            NULLIF(@nLoginUserRowId, -1)
        FROM Totals t
        WHERE NOT EXISTS
        (
            SELECT 1 FROM TBL_RECON_TDS_MATCH m
            WHERE m.company2bus_acc = @nCompanyRowId
              AND m.match_scope = 'RECEIPT_VS_LEDGER'
              AND m.match_type = 'MANUAL'
              AND ISNULL(m.quarter, '') = ISNULL(t.quarter, '')
        );
    END

    COMMIT TRANSACTION;

    SELECT
        COUNT(*) AS MatchRows,
        SUM(CASE WHEN match_status = 'MATCHED' THEN 1 ELSE 0 END) AS MatchedRows,
        SUM(CASE WHEN match_status IN ('MISSING_IN_BOOKS', 'MISSING_IN_STATEMENT',
                                       'TDS_SHORT_CREDITED', 'TDS_EXCESS_CREDITED',
                                       'RECEIPT_LEDGER_GAP')
                 THEN 1 ELSE 0 END) AS DifferenceRows,
        ISNULL(SUM(book_tds), 0) AS BookTds,
        ISNULL(SUM(statement_tds), 0) AS StatementTds
    FROM TBL_RECON_TDS_MATCH
    WHERE company2bus_acc = @nCompanyRowId
      AND match_scope = @sScope
      AND (@sTy IS NULL OR tax_year = @sTy OR tax_year IS NULL)
      AND (@sQ  IS NULL OR quarter  = @sQ  OR quarter  IS NULL);
END
GO
