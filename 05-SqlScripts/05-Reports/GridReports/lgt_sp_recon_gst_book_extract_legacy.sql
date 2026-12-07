/* ============================================================================
   lgt_sp_recon_gst_book_extract_legacy
   Adapter: LEGACY schema (TBL_VMASTER / TBL_VOUCHER_DETAIL / TBL_LEDGERS)
            -> TBL_RECON_BOOK_DOC

   Used when the database does not have the migrated *_SALES tables (FTCUAT).

   @sBookSource = 'SALES'    -> sales vouchers + sales credit/debit notes
                  'PURCHASE' -> GST-bearing purchase vouchers + purchase
                                credit/debit notes

   Purchase invoice numbers live in TBL_VMASTER.vch_remarks, not in doc_num.
   The SQL adapter copies the remarks into raw_ref; the C# normaliser then
   extracts BILL NO / bill date and rewrites doc_no / doc_date / match_key.
   ========================================================================== */
CREATE OR ALTER PROCEDURE lgt_sp_recon_gst_book_extract_legacy
(
    @nCompanyRowId     INT,
    @sFromDate         VARCHAR(10),
    @sToDate           VARCHAR(10),
    @sBookSource       VARCHAR(20) = 'PURCHASE',
    @nLoginUserRowId   INT = -1,
    @sOurGstin         VARCHAR(20) = ''
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @dFrom DATE = TRY_CONVERT(DATE, @sFromDate);
    DECLARE @dTo   DATE = TRY_CONVERT(DATE, @sToDate);
    DECLARE @sSource VARCHAR(20) = UPPER(LTRIM(RTRIM(ISNULL(@sBookSource, 'PURCHASE'))));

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
    IF @sSource NOT IN ('SALES', 'PURCHASE')
    BEGIN
        RAISERROR('Book source must be SALES or PURCHASE.', 16, 1);
        RETURN;
    END

    DECLARE @dToExclusive DATE = DATEADD(DAY, 1, @dTo);
    DECLARE @sPartyGroup VARCHAR(30) =
        CASE WHEN @sSource = 'SALES' THEN 'Sundry Debtors' ELSE 'Sundry Creditors' END;
    DECLARE @sGstin VARCHAR(20) = NULLIF(LTRIM(RTRIM(ISNULL(@sOurGstin, ''))), '');

    IF @sGstin IS NULL
        SELECT TOP (1) @sGstin = NULLIF(LTRIM(RTRIM(GST_NO)), '')
        FROM TBL_BUS_ACC
        WHERE row_id = @nCompanyRowId;
    IF @sGstin IS NULL SET @sGstin = '';

    BEGIN TRANSACTION;

    /* Replace only this adapter's output for the same voucher window. */
    DELETE b
    FROM TBL_RECON_BOOK_DOC b
    WHERE b.company2bus_acc = @nCompanyRowId
      AND b.schema_variant = 'LEGACY'
      AND b.book_source = @sSource
      AND EXISTS
      (
          SELECT 1
          FROM TBL_VMASTER v
          WHERE v.row_id = b.source_row_id
            AND v.vch_date >= @dFrom
            AND v.vch_date < @dToExclusive
      );

    ;WITH Party AS
    (
        SELECT
            d.voucherdetail2vmaster AS voucher_row_id,
            MAX(l.row_id)           AS party_ledger_id,
            MAX(l.sub_name)         AS party_name,
            SUM(ISNULL(d.amount, 0)) AS party_amount
        FROM TBL_VOUCHER_DETAIL d
        JOIN TBL_LEDGERS l ON l.row_id = d.voucherdetail2ledgers
        WHERE l.groupname = @sPartyGroup
        GROUP BY d.voucherdetail2vmaster
    ),
    Tax AS
    (
        SELECT
            d.voucherdetail2vmaster AS voucher_row_id,
            SUM(CASE WHEN l.sub_name LIKE '%IGST%' THEN ISNULL(d.amount, 0) ELSE 0 END) AS igst,
            SUM(CASE WHEN l.sub_name LIKE '%CGST%' THEN ISNULL(d.amount, 0) ELSE 0 END) AS cgst,
            SUM(CASE WHEN l.sub_name LIKE '%SGST%' OR l.sub_name LIKE '%UTGST%' THEN ISNULL(d.amount, 0) ELSE 0 END) AS sgst,
            SUM(CASE WHEN l.sub_name LIKE '%CESS%' THEN ISNULL(d.amount, 0) ELSE 0 END) AS cess
        FROM TBL_VOUCHER_DETAIL d
        JOIN TBL_LEDGERS l ON l.row_id = d.voucherdetail2ledgers
        WHERE
        (
            (@sSource = 'SALES' AND l.groupname = 'GST')
            OR
            (@sSource = 'PURCHASE' AND l.groupname IN ('GST', 'GST (D&T)')
                AND (l.sub_name LIKE 'INPUT%' OR l.sub_name IN ('CGST', 'SGST', 'IGST', 'UTGST', 'CESS')))
        )
        GROUP BY d.voucherdetail2vmaster
    ),
    Vouchers AS
    (
        SELECT
            v.row_id,
            v.vch_date,
            v.doc_num,
            v.vch_remarks,
            p.party_ledger_id,
            p.party_name,
            ISNULL(p.party_amount, 0) AS party_amount,
            ISNULL(t.igst, 0) AS igst,
            ISNULL(t.cgst, 0) AS cgst,
            ISNULL(t.sgst, 0) AS sgst,
            ISNULL(t.cess, 0) AS cess,
            CASE
                WHEN v.vmaster2vouchertype = 268435458 THEN 'CRN'
                WHEN v.vmaster2vouchertype = 268435459 THEN 'DBN'
                ELSE 'INV'
            END AS doc_type
        FROM TBL_VMASTER v
        JOIN Party p ON p.voucher_row_id = v.row_id
        LEFT JOIN Tax t ON t.voucher_row_id = v.row_id
        WHERE v.vch_date >= @dFrom
          AND v.vch_date < @dToExclusive
          AND
          (
              (@sSource = 'SALES'    AND v.vmaster2vouchertype IN (268435462, 268435458, 268435459))
              OR
              (@sSource = 'PURCHASE' AND v.vmaster2vouchertype IN (268435461, 268435458, 268435459))
          )
          /* GSTR-2B only contains GST-bearing purchases. */
          AND (@sSource = 'SALES' OR EXISTS (SELECT 1 FROM Tax tt WHERE tt.voucher_row_id = v.row_id))
    ),
    Master AS
    (
        SELECT
            bc.bus_cust_ledger2ledgers AS party_ledger_id,
            MAX(bc.cust_name) AS master_name,
            MAX(bc.pan) AS pan,
            MAX(bc.tan) AS tan,
            MAX(
                CASE
                    WHEN UPPER(REPLACE(REPLACE(REPLACE(REPLACE(LTRIM(RTRIM(ISNULL(bc.billing_party_gst_no, ''))), ' ', ''), '-', ''), ':', ''), CHAR(9), ''))
                         LIKE '[0-9][0-9][A-Z][A-Z][A-Z][A-Z][A-Z][0-9][0-9][0-9][0-9][A-Z][0-9A-Z]Z[0-9A-Z]'
                    THEN UPPER(REPLACE(REPLACE(REPLACE(REPLACE(LTRIM(RTRIM(bc.billing_party_gst_no)), ' ', ''), '-', ''), ':', ''), CHAR(9), ''))
                END
            ) AS gstin
        FROM TBL_BUS_CUST bc
        WHERE bc.bus_cust_ledger2ledgers IS NOT NULL
        GROUP BY bc.bus_cust_ledger2ledgers
    ),
    Prepared AS
    (
        SELECT
            v.*,
            m.gstin AS counterparty_gstin,
            ISNULL(NULLIF(m.master_name, ''), v.party_name) AS counterparty_name,
            m.pan AS counterparty_pan,
            m.tan AS counterparty_tan,
            CASE
                WHEN v.party_amount = 0 THEN v.igst + v.cgst + v.sgst + v.cess
                ELSE v.party_amount
            END AS invoice_value,
            CASE
                WHEN v.party_amount = 0 THEN 0
                ELSE v.party_amount - (v.igst + v.cgst + v.sgst + v.cess)
            END AS taxable_value,
            /* Normalise the fallback document number the same way as the
               Gstr1Parser: upper-case, strip spaces, drop leading zeros only
               for a purely numeric reference. */
            CASE
                WHEN n.v <> '' AND n.v NOT LIKE '%[^0-9]%' THEN
                    CASE
                        WHEN PATINDEX('%[^0]%', n.v + 'X') > LEN(n.v) THEN '0'
                        ELSE SUBSTRING(n.v, PATINDEX('%[^0]%', n.v + 'X'), LEN(n.v))
                    END
                ELSE n.v
            END AS doc_no_norm
        FROM Vouchers v
        LEFT JOIN Master m ON m.party_ledger_id = v.party_ledger_id
        CROSS APPLY
        (
            SELECT UPPER(REPLACE(LTRIM(RTRIM(ISNULL(v.doc_num, ''))), ' ', '')) AS v
        ) n
    )
    INSERT INTO TBL_RECON_BOOK_DOC
    (
        row_id, company2bus_acc, dept_row_id, gstin, schema_variant, book_source,
        source_table, source_row_id, doc_type, doc_no, doc_no_raw, doc_date, fy, period,
        counterparty_name, counterparty_gstin, counterparty_pan, counterparty_tan,
        taxable_value, igst, cgst, sgst, cess, invoice_value,
        tds_amount, tds_rate, section_code, place_of_supply, reverse_charge, irn,
        match_key, raw_ref, create_date, create_user
    )
    SELECT
        /* Use the source voucher id so a refresh reinserts the same row id and
           manual match decisions stay attached. TBL_VMASTER.row_id is unique
           and far above the sequence range used by the MIGRATED adapter. */
        p.row_id,
        @nCompanyRowId,
        NULL,
        @sGstin,
        'LEGACY',
        @sSource,
        'TBL_VMASTER',
        p.row_id,
        p.doc_type,
        NULLIF(p.doc_no_norm, ''),
        ISNULL(p.doc_num, ''),
        CONVERT(DATE, p.vch_date),
        CASE
            WHEN MONTH(p.vch_date) >= 4
                THEN CAST(YEAR(p.vch_date) AS VARCHAR(4)) + '-' + RIGHT(CAST(YEAR(p.vch_date) + 1 AS VARCHAR(4)), 2)
            ELSE CAST(YEAR(p.vch_date) - 1 AS VARCHAR(4)) + '-' + RIGHT(CAST(YEAR(p.vch_date) AS VARCHAR(4)), 2)
        END,
        FORMAT(p.vch_date, 'yyyy-MM'),
        p.counterparty_name,
        p.counterparty_gstin,
        NULLIF(p.counterparty_pan, ''),
        NULLIF(p.counterparty_tan, ''),
        p.taxable_value,
        p.igst,
        p.cgst,
        p.sgst,
        p.cess,
        p.invoice_value,
        0,
        NULL,
        NULL,
        LEFT(p.counterparty_gstin, 2),
        0,
        NULL,
        CONCAT(
            @sGstin, '|',
            ISNULL(p.counterparty_gstin, ''), '|',
            ISNULL(p.doc_no_norm, ''), '|',
            CONVERT(VARCHAR(10), p.vch_date, 23), '|',
            p.doc_type
        ),
        p.vch_remarks,
        SYSUTCDATETIME(),
        NULLIF(@nLoginUserRowId, -1)
    FROM Prepared p;

    COMMIT TRANSACTION;

    SELECT
        @sSource AS BookSource,
        COUNT(*) AS BookRows,
        ISNULL(SUM(b.taxable_value), 0) AS TaxableValue,
        ISNULL(SUM(b.igst), 0) AS Igst,
        ISNULL(SUM(b.cgst), 0) AS Cgst,
        ISNULL(SUM(b.sgst), 0) AS Sgst,
        ISNULL(SUM(b.cess), 0) AS Cess
    FROM TBL_RECON_BOOK_DOC b
    WHERE b.company2bus_acc = @nCompanyRowId
      AND b.schema_variant = 'LEGACY'
      AND b.book_source = @sSource
      AND EXISTS
      (
          SELECT 1 FROM TBL_VMASTER v
          WHERE v.row_id = b.source_row_id
            AND v.vch_date >= @dFrom
            AND v.vch_date < @dToExclusive
      );
END
GO
