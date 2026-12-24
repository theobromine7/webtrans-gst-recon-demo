/* ============================================================================
   lgt_sp_recon_tds_book_extract
   Adapter: book-side TDS receivable -> TBL_RECON_TDS_BOOK

   Works on both schema generations (the source tables exist in both):
     @sBookSource = 'RECEIPT' -> TBL_BILL_RECEIPTS + TBL_BILL_CHALLANS_DET
     @sBookSource = 'LEDGER'  -> TBL_VMASTER + TBL_VOUCHER_DETAIL + TBL_LEDGERS
                                  (TDS Receivable ledger lines)

   The receipt TDS is the primary Phase-1 source.  The ledger is kept
   separately so the receipt-vs-ledger control can highlight the gap.
   ========================================================================== */
CREATE OR ALTER PROCEDURE lgt_sp_recon_tds_book_extract
(
    @nCompanyRowId   INT,
    @sFromDate       VARCHAR(10),
    @sToDate         VARCHAR(10),
    @sBookSource     VARCHAR(20) = 'ALL',
    @nLoginUserRowId INT = -1
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @dFrom DATE = TRY_CONVERT(DATE, @sFromDate);
    DECLARE @dTo   DATE = TRY_CONVERT(DATE, @sToDate);
    DECLARE @sSource VARCHAR(20) = UPPER(LTRIM(RTRIM(ISNULL(@sBookSource, 'ALL'))));

    IF @nCompanyRowId IS NULL OR @nCompanyRowId <= 0
    BEGIN
        RAISERROR('A valid company is required.', 16, 1);
        RETURN;
    END
    IF @dFrom IS NULL OR @dTo IS NULL OR @dFrom > @dTo
    BEGIN
        RAISERROR('A valid From/To date range is required.', 16, 1);
        RETURN;
    END

    DECLARE @dToExclusive DATE = DATEADD(DAY, 1, @dTo);
    DECLARE @sVariant VARCHAR(10) =
        CASE WHEN OBJECT_ID('TBL_CHALLEN_HEAD_SALES', 'U') IS NOT NULL
               OR OBJECT_ID('TBL_CHALLEN_DETAILS_SALES', 'U') IS NOT NULL THEN 'MIGRATED'
             WHEN OBJECT_ID('TBL_VMASTER', 'U') IS NOT NULL THEN 'LEGACY'
             ELSE 'UNKNOWN' END;

    BEGIN TRANSACTION;

    /* ---- Receipt TDS ---------------------------------------------------- */
    IF @sSource IN ('ALL', 'RECEIPT')
    BEGIN
        DELETE b
        FROM TBL_RECON_TDS_BOOK b
        WHERE b.company2bus_acc = @nCompanyRowId
          AND b.book_source = 'RECEIPT'
          AND b.doc_date >= @dFrom
          AND b.doc_date < @dToExclusive;

        ;WITH Rec AS
        (
            SELECT
                r.row_id                    AS receipt_row_id,
                r.bill_number               AS doc_no,
                CONVERT(DATE, r.billdate)   AS doc_date,
                r.bill_for2bus_cust         AS cust_id,
                SUM(ISNULL(d.tds, 0))       AS tds_amount,
                SUM(ISNULL(d.amount, 0))    AS gross_amount,
                COUNT(*)                    AS line_count
            FROM TBL_BILL_RECEIPTS r
            JOIN TBL_BILL_CHALLANS_DET d ON d.bill_chal_det2bill_receipt = r.row_id
            WHERE r.billdate >= @dFrom
              AND r.billdate < @dToExclusive
            GROUP BY r.row_id, r.bill_number, CONVERT(DATE, r.billdate), r.bill_for2bus_cust
            HAVING SUM(ISNULL(d.tds, 0)) <> 0
        )
        INSERT INTO TBL_RECON_TDS_BOOK
        (
            row_id, company2bus_acc, schema_variant, book_source, source_table, source_row_id,
            doc_no, doc_date, fy, tax_year, quarter, period,
            counterparty_name, counterparty_tan, counterparty_pan, section_code,
            gross_amount, tds_amount, tds_rate, match_key, raw_ref, create_date, create_user
        )
        SELECT
            NEXT VALUE FOR seq_RECON_TDS_BOOK,
            @nCompanyRowId,
            @sVariant,
            'RECEIPT',
            'TBL_BILL_RECEIPTS',
            r.receipt_row_id,
            r.doc_no,
            r.doc_date,
            dbo.fn_recon_tax_year(r.doc_date),
            dbo.fn_recon_tax_year(r.doc_date),
            dbo.fn_recon_quarter(r.doc_date),
            FORMAT(r.doc_date, 'yyyy-MM'),
            ISNULL(NULLIF(bc.cust_name, ''), ''),
            NULLIF(UPPER(LTRIM(RTRIM(ISNULL(bc.tan, '')))), ''),
            NULLIF(UPPER(LTRIM(RTRIM(ISNULL(bc.pan, '')))), ''),
            NULL,
            r.gross_amount,
            r.tds_amount,
            CASE WHEN r.gross_amount <> 0 THEN CONVERT(DECIMAL(9,4), r.tds_amount * 100.0 / r.gross_amount) END,
            CONCAT(
                ISNULL(NULLIF(UPPER(LTRIM(RTRIM(bc.tan))), ''), ISNULL(NULLIF(UPPER(LTRIM(RTRIM(bc.pan))), ''), UPPER(ISNULL(bc.cust_name, '')))),
                '|', dbo.fn_recon_quarter(r.doc_date)
            ),
            CONCAT('Receipt ', ISNULL(r.doc_no, ''), ' / ', r.line_count, ' TDS line(s)'),
            SYSUTCDATETIME(),
            NULLIF(@nLoginUserRowId, -1)
        FROM Rec r
        LEFT JOIN TBL_BUS_CUST bc ON bc.row_id = r.cust_id;
    END

    /* ---- Ledger TDS ----------------------------------------------------- */
    IF @sSource IN ('ALL', 'LEDGER') AND OBJECT_ID('TBL_LEDGERS', 'U') IS NOT NULL
    BEGIN
        DELETE b
        FROM TBL_RECON_TDS_BOOK b
        WHERE b.company2bus_acc = @nCompanyRowId
          AND b.book_source = 'LEDGER'
          AND b.doc_date >= @dFrom
          AND b.doc_date < @dToExclusive;

        ;WITH Led AS
        (
            SELECT
                v.row_id                    AS vch_row_id,
                v.doc_num                   AS doc_no,
                CONVERT(DATE, v.vch_date)   AS doc_date,
                MAX(l.sub_name)             AS ledger_name,
                SUM(ISNULL(d.amount, 0))    AS tds_amount,
                COUNT(*)                    AS line_count
            FROM TBL_VOUCHER_DETAIL d
            JOIN TBL_LEDGERS l ON l.row_id = d.voucherdetail2ledgers
            JOIN TBL_VMASTER  v ON v.row_id = d.voucherdetail2vmaster
            WHERE v.vch_date >= @dFrom
              AND v.vch_date < @dToExclusive
              AND l.sub_name LIKE 'TDS Receivable%'
            GROUP BY v.row_id, v.doc_num, CONVERT(DATE, v.vch_date)
        )
        INSERT INTO TBL_RECON_TDS_BOOK
        (
            row_id, company2bus_acc, schema_variant, book_source, source_table, source_row_id,
            doc_no, doc_date, fy, tax_year, quarter, period,
            counterparty_name, counterparty_tan, counterparty_pan, section_code,
            gross_amount, tds_amount, tds_rate, match_key, raw_ref, create_date, create_user
        )
        SELECT
            NEXT VALUE FOR seq_RECON_TDS_BOOK,
            @nCompanyRowId,
            @sVariant,
            'LEDGER',
            'TBL_VMASTER',
            l.vch_row_id,
            l.doc_no,
            l.doc_date,
            dbo.fn_recon_tax_year(l.doc_date),
            dbo.fn_recon_tax_year(l.doc_date),
            dbo.fn_recon_quarter(l.doc_date),
            FORMAT(l.doc_date, 'yyyy-MM'),
            l.ledger_name,
            NULL,
            NULL,
            NULL,
            NULL,
            l.tds_amount,
            NULL,
            CONCAT('LEDGER|', dbo.fn_recon_quarter(l.doc_date)),
            CONCAT('Ledger voucher ', ISNULL(l.doc_no, ''), ' / ', l.line_count, ' line(s)'),
            SYSUTCDATETIME(),
            NULLIF(@nLoginUserRowId, -1)
        FROM Led l;
    END

    COMMIT TRANSACTION;

    SELECT
        book_source                 AS BookSource,
        COUNT(*)                    AS BookRows,
        ISNULL(SUM(tds_amount), 0)  AS TdsAmount,
        ISNULL(SUM(gross_amount), 0) AS GrossAmount
    FROM TBL_RECON_TDS_BOOK
    WHERE company2bus_acc = @nCompanyRowId
      AND doc_date >= @dFrom
      AND doc_date < @dToExclusive
    GROUP BY book_source;
END
GO
