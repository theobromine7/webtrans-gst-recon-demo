/* ============================================================================
   lgt_sp_recon_gst_book_extract
   Adapter: MIGRATED schema (*_SALES tables) -> TBL_RECON_BOOK_DOC
   Idempotent for a company / date window.
   ========================================================================== */
CREATE OR ALTER PROCEDURE lgt_sp_recon_gst_book_extract
(
    @nCompanyRowId     INT,
    @sFromDate         VARCHAR(10),
    @sToDate           VARCHAR(10),
    @nLoginUserRowId   INT = -1,
    @sOurGstin         VARCHAR(20) = ''
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @dFrom DATE = TRY_CONVERT(DATE, @sFromDate);
    DECLARE @dTo   DATE = TRY_CONVERT(DATE, @sToDate);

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
    DECLARE @sGstin VARCHAR(20) = NULLIF(LTRIM(RTRIM(ISNULL(@sOurGstin, ''))), '');

    IF @sGstin IS NULL
        SELECT TOP (1) @sGstin = NULLIF(LTRIM(RTRIM(gstin)), '')
        FROM TBL_BUS_ACC
        WHERE row_id = @nCompanyRowId;

    IF @sGstin IS NULL SET @sGstin = '';

    BEGIN TRANSACTION;

    /* Replace only the adapter's own output for this period. */
    DELETE FROM TBL_RECON_BOOK_DOC
    WHERE company2bus_acc = @nCompanyRowId
      AND schema_variant = 'MIGRATED'
      AND book_source = 'SALES'
      AND doc_date >= @dFrom
      AND doc_date < @dToExclusive;

    ;WITH Base AS
    (
        SELECT
            h.row_id,
            h.challen_id,
            h.create_dt,
            CASE
                WHEN UPPER(ISNULL(h.chal_sale_sub_type, '')) IN ('CN', 'CRN', 'CREDIT') THEN 'CRN'
                WHEN UPPER(ISNULL(h.chal_sale_sub_type, '')) IN ('DN', 'DBN', 'DEBIT')  THEN 'DBN'
                ELSE 'INV'
            END AS doc_type,
            ISNULL(NULLIF(LTRIM(RTRIM(h.partygstno)), ''), NULLIF(LTRIM(RTRIM(c.billing_party_gst_no)), '')) AS counterparty_gstin,
            ISNULL(c.cust_name, '') AS counterparty_name,
            ISNULL(c.pan, '') AS counterparty_pan,
            ISNULL(c.tan, '') AS counterparty_tan,
            CONVERT(VARCHAR(10), st.state_code) AS place_of_supply,
            COUNT(d.row_id) AS line_count,
            SUM(ISNULL(d.CGST, 0)) AS cgst,
            SUM(ISNULL(d.SGST, 0)) AS sgst,
            SUM(ISNULL(d.IGST, 0)) AS igst,
            SUM(ISNULL(d.UGST, 0)) AS cess,
            SUM(ISNULL(d.grand_Total, 0)) AS line_total,
            MAX(CASE WHEN ISNULL(d.Rate, 0) > 0 THEN d.Rate ELSE 0 END) AS gst_rate,
            MAX(ISNULL(h.IRNNo, '')) AS irn
        FROM TBL_CHALLEN_HEAD_SALES h
        LEFT JOIN TBL_BUS_CUST c
               ON c.row_id = h.chal_for2bus_cust
        LEFT JOIN TBL_STATE st
               ON st.row_id = h.part2state
        LEFT JOIN TBL_CHALLEN_DETAILS_SALES d
               ON d.chal_for2chal_head = h.row_id
        WHERE h.create_dt >= @dFrom
          AND h.create_dt < @dToExclusive
        GROUP BY
            h.row_id, h.challen_id, h.create_dt, h.chal_sale_sub_type,
            h.partygstno, h.total_amount, h.IRNNo,
            c.billing_party_gst_no, c.cust_name, c.pan, c.tan,
            st.state_code
    ),
    Prepared AS
    (
        SELECT
            b.*,
            CASE
                WHEN b.line_count = 0 THEN ISNULL(h.total_amount, 0)
                ELSE b.line_total
            END AS invoice_value,
            CASE
                WHEN b.line_count = 0 THEN ISNULL(h.total_amount, 0) - (b.cgst + b.sgst + b.igst + b.cess)
                ELSE b.line_total - (b.cgst + b.sgst + b.igst + b.cess)
            END AS taxable_value,
            /* Same normalisation as Gstr1Parser.NormalizeDocNo: uppercase, strip
               whitespace, then drop leading zeros only for purely numeric numbers. */
            CASE
                WHEN n.v <> '' AND n.v NOT LIKE '%[^0-9]%' THEN
                    CASE
                        WHEN PATINDEX('%[^0]%', n.v + 'X') > LEN(n.v) THEN '0'
                        ELSE SUBSTRING(n.v, PATINDEX('%[^0]%', n.v + 'X'), LEN(n.v))
                    END
                ELSE n.v
            END AS doc_no_norm
        FROM Base b
        JOIN TBL_CHALLEN_HEAD_SALES h ON h.row_id = b.row_id
        CROSS APPLY
        (
            SELECT UPPER(REPLACE(LTRIM(RTRIM(ISNULL(b.challen_id, ''))), ' ', '')) AS v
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
        /* Use the source sales row id so a refresh reinserts the same row id
           and manual match decisions stay attached. */
        p.row_id,
        @nCompanyRowId,
        NULL,
        @sGstin,
        'MIGRATED',
        'SALES',
        'TBL_CHALLEN_HEAD_SALES',
        p.row_id,
        p.doc_type,
        p.doc_no_norm,
        ISNULL(p.challen_id, ''),
        CONVERT(DATE, p.create_dt),
        CASE
            WHEN MONTH(p.create_dt) >= 4
                THEN CAST(YEAR(p.create_dt) AS VARCHAR(4)) + '-' + RIGHT(CAST(YEAR(p.create_dt) + 1 AS VARCHAR(4)), 2)
            ELSE CAST(YEAR(p.create_dt) - 1 AS VARCHAR(4)) + '-' + RIGHT(CAST(YEAR(p.create_dt) AS VARCHAR(4)), 2)
        END,
        FORMAT(p.create_dt, 'yyyy-MM'),
        p.counterparty_name,
        p.counterparty_gstin,
        p.counterparty_pan,
        p.counterparty_tan,
        p.taxable_value,
        p.igst,
        p.cgst,
        p.sgst,
        p.cess,
        p.invoice_value,
        ISNULL(h.TDS, 0),
        CAST(ISNULL(h.cgstPEr, 0) + ISNULL(h.SgstPEr, 0) + ISNULL(h.IgstPEr, 0) AS DECIMAL(18,4)),
        NULL,
        p.place_of_supply,
        0,
        NULLIF(LTRIM(RTRIM(p.irn)), ''),
        CONCAT(
            @sGstin, '|',
            ISNULL(p.counterparty_gstin, ''), '|',
            p.doc_no_norm, '|',
            CONVERT(VARCHAR(10), p.create_dt, 23), '|',
            p.doc_type
        ),
        CONCAT('TBL_CHALLEN_HEAD_SALES:', p.row_id),
        SYSUTCDATETIME(),
        NULLIF(@nLoginUserRowId, -1)
    FROM Prepared p
    JOIN TBL_CHALLEN_HEAD_SALES h ON h.row_id = p.row_id;

    COMMIT TRANSACTION;

    SELECT
        COUNT(*)                      AS BookRows,
        ISNULL(SUM(taxable_value), 0) AS TaxableValue,
        ISNULL(SUM(igst), 0)          AS Igst,
        ISNULL(SUM(cgst), 0)          AS Cgst,
        ISNULL(SUM(sgst), 0)          AS Sgst,
        ISNULL(SUM(cess), 0)          AS Cess
    FROM TBL_RECON_BOOK_DOC
    WHERE company2bus_acc = @nCompanyRowId
      AND schema_variant = 'MIGRATED'
      AND book_source = 'SALES'
      AND doc_date >= @dFrom
      AND doc_date < @dToExclusive;
END
GO
