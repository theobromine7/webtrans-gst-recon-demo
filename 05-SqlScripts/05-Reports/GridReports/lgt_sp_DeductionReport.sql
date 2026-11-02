SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/*
    Deduction report
    ----------------
    BILL    : one row per finalized credit invoice.
    RECEIPT : one row per finalized receipt and selected TBL_REFERENCE bill.

    New charge-head-wise rows are preferred.  The old header/detail deduction
    fields remain as a fallback so historical/manual records continue to show.
*/
CREATE OR ALTER PROCEDURE dbo.lgt_sp_DeductionReport
    @FromDate   date,
    @ToDate     date,
    @ReportMode varchar(10) = 'BILL',
    @BranchRowId int = -1
AS
BEGIN
    SET NOCOUNT ON;

    SET @ReportMode = UPPER(LTRIM(RTRIM(ISNULL(@ReportMode, ''))));

    IF @FromDate IS NULL OR @ToDate IS NULL
        THROW 51001, 'From Date and To Date are required.', 1;

    IF @FromDate > @ToDate
        THROW 51002, 'From Date cannot be later than To Date.', 1;

    IF @ReportMode NOT IN ('BILL', 'RECEIPT')
        THROW 51003, 'Report Mode must be BILL or RECEIPT.', 1;

    IF @ReportMode = 'BILL'
    BEGIN
        ;WITH DeductionByHead AS
        (
            SELECT d.chal_deduction2chal_head AS BillRowId,
                   d.deduction2chrg_head AS ChargeHeadRowId,
                   SUM(CONVERT(decimal(19, 2), ISNULL(d.deduction_amount, 0))) AS DeductionAmount
            FROM dbo.TBL_CHALLEN_DEDUCTION_SALES d
            GROUP BY d.chal_deduction2chal_head, d.deduction2chrg_head
        ),
        DeductionSummary AS
        (
            SELECT d.BillRowId,
                   SUM(d.DeductionAmount) AS DeductionAmount,
                   STRING_AGG(CONVERT(varchar(max),
                       CONCAT(ISNULL(NULLIF(LTRIM(RTRIM(ch.title)), ''), 'Unspecified charge head'),
                              ' (', CONVERT(varchar(40), CONVERT(decimal(19, 2), d.DeductionAmount)), ')')), ', ')
                       AS ChargeHeadBreakup
            FROM DeductionByHead d
            LEFT JOIN dbo.TBL_CHRG_HEAD ch ON ch.row_id = d.ChargeHeadRowId
            GROUP BY d.BillRowId
        ),
        DeductionRemarks AS
        (
            SELECT x.BillRowId,
                   STRING_AGG(CONVERT(varchar(max), x.remark), '; ') AS Remarks
            FROM
            (
                SELECT DISTINCT d.chal_deduction2chal_head AS BillRowId,
                       LTRIM(RTRIM(d.remark)) AS remark
                FROM dbo.TBL_CHALLEN_DEDUCTION_SALES d
                WHERE NULLIF(LTRIM(RTRIM(d.remark)), '') IS NOT NULL
            ) x
            GROUP BY x.BillRowId
        )
        SELECT CONCAT('BILL-', h.row_id) AS RowKey,
               'BILL' AS ReportMode,
               h.row_id AS BillRowId,
               h.challen_id AS BillNo,
               CONVERT(date, h.create_dt) AS BillDate,
               CAST(NULL AS int) AS ReceiptRowId,
               CAST(NULL AS varchar(50)) AS ReceiptNo,
               CAST(NULL AS date) AS ReceiptDate,
               ISNULL(NULLIF(v.SeriesId, ''), v.DocumentNo) AS VoucherNo,
               CONVERT(date, v.VoucherDate) AS VoucherDate,
               ISNULL(p.cust_name, '') AS BillingParty,
               CONVERT(decimal(19, 2), ISNULL(h.grand_Total, 0)) AS TotalAmount,
               CONVERT(decimal(19, 2), ISNULL(h.grand_Total, 0)) AS BillAmount,
               CAST(NULL AS decimal(19, 2)) AS TotalReceivedAmount,
               CONVERT(decimal(19, 2),
                   CASE WHEN ds.BillRowId IS NOT NULL THEN ISNULL(ds.DeductionAmount, 0)
                        ELSE ISNULL(h.discount, 0) END) AS DeductionAmount,
               CASE WHEN ds.BillRowId IS NOT NULL THEN ds.ChargeHeadBreakup
                    WHEN ISNULL(h.discount, 0) <> 0 THEN 'Legacy manual deduction'
                    ELSE '' END AS ChargeHeadBreakup,
               ISNULL(dr.Remarks, '') AS Remarks
        FROM dbo.TBL_CHALLEN_HEAD_SALES h
        LEFT JOIN dbo.TBL_BUS_CUST p ON p.row_id = h.chal_for2bus_cust
        LEFT JOIN DeductionSummary ds ON ds.BillRowId = h.row_id
        LEFT JOIN DeductionRemarks dr ON dr.BillRowId = h.row_id
        OUTER APPLY
        (
            SELECT TOP (1) vm.series_id AS SeriesId,
                   vm.doc_num AS DocumentNo,
                   vm.vch_date AS VoucherDate
            FROM dbo.TBL_REFERENCE r
            LEFT JOIN dbo.TBL_VOUCHER_DETAIL vd ON vd.row_id = r.ref_vch_no2voucherdetail
            LEFT JOIN dbo.TBL_VMASTER vm ON vm.row_id = COALESCE(vd.voucherdetail2vmaster, r.ref_vch_no2vmaster)
            WHERE r._f_row_id = h.row_id
            ORDER BY CASE WHEN vm.row_id IS NULL THEN 1 ELSE 0 END, r.row_id
        ) v
        WHERE ISNULL(h.isFinal, 0) = 1
          AND h.create_dt >= @FromDate
          AND h.create_dt < DATEADD(day, 1, @ToDate)
          AND (@BranchRowId <= 0 OR h.chal_createdby2branch = @BranchRowId)
          AND (CASE WHEN ds.BillRowId IS NOT NULL THEN ISNULL(ds.DeductionAmount, 0)
                    ELSE ISNULL(h.discount, 0) END) > 0
        ORDER BY h.create_dt, h.challen_id;

        RETURN;
    END;

    ;WITH ReceiptDetail AS
    (
        SELECT d.recdet2rec_head AS ReceiptRowId,
               d.recdet2chalen_head AS BillReferenceRowId,
               SUM(CONVERT(decimal(19, 2), ISNULL(d.amount, 0))) AS BillAmount,
               SUM(CONVERT(decimal(19, 2), ISNULL(d.recd_amt, 0))) AS TotalReceivedAmount,
               SUM(CONVERT(decimal(19, 2), ISNULL(d.deduction, 0))) AS LegacyDeductionAmount
        FROM dbo.TBL_RECEIPT_DET d
        GROUP BY d.recdet2rec_head, d.recdet2chalen_head
    ),
    LegacyRemarks AS
    (
        SELECT x.ReceiptRowId,
               x.BillReferenceRowId,
               STRING_AGG(CONVERT(varchar(max), x.ReasonText), '; ') AS Remarks
        FROM
        (
            SELECT DISTINCT d.recdet2rec_head AS ReceiptRowId,
                   d.recdet2chalen_head AS BillReferenceRowId,
                   LTRIM(RTRIM(rm.reason)) AS ReasonText
            FROM dbo.TBL_RECEIPT_DET d
            INNER JOIN dbo.TBL_REASON_MASTER rm ON rm.row_id = d.deduction_reason
            WHERE NULLIF(LTRIM(RTRIM(rm.reason)), '') IS NOT NULL
        ) x
        GROUP BY x.ReceiptRowId, x.BillReferenceRowId
    ),
    DeductionByHead AS
    (
        SELECT d.receipt_deduction2receipt_head AS ReceiptRowId,
               d.receipt_deduction2bill_reference AS BillReferenceRowId,
               d.receipt_deduction2chrg_head AS ChargeHeadRowId,
               SUM(CONVERT(decimal(19, 2), ISNULL(d.amount, 0))) AS DeductionAmount
        FROM dbo.TBL_RECEIPT_DEDUCTION d
        GROUP BY d.receipt_deduction2receipt_head,
                 d.receipt_deduction2bill_reference,
                 d.receipt_deduction2chrg_head
    ),
    DeductionSummary AS
    (
        SELECT d.ReceiptRowId,
               d.BillReferenceRowId,
               SUM(d.DeductionAmount) AS DeductionAmount,
               STRING_AGG(CONVERT(varchar(max),
                   CONCAT(ISNULL(NULLIF(LTRIM(RTRIM(ch.title)), ''), 'Unspecified charge head'),
                          ' (', CONVERT(varchar(40), CONVERT(decimal(19, 2), d.DeductionAmount)), ')')), ', ')
                   AS ChargeHeadBreakup
        FROM DeductionByHead d
        LEFT JOIN dbo.TBL_CHRG_HEAD ch ON ch.row_id = d.ChargeHeadRowId
        GROUP BY d.ReceiptRowId, d.BillReferenceRowId
    ),
    DeductionRemarks AS
    (
        SELECT x.ReceiptRowId,
               x.BillReferenceRowId,
               STRING_AGG(CONVERT(varchar(max), x.remarks), '; ') AS Remarks
        FROM
        (
            SELECT DISTINCT d.receipt_deduction2receipt_head AS ReceiptRowId,
                   d.receipt_deduction2bill_reference AS BillReferenceRowId,
                   LTRIM(RTRIM(d.remarks)) AS remarks
            FROM dbo.TBL_RECEIPT_DEDUCTION d
            WHERE NULLIF(LTRIM(RTRIM(d.remarks)), '') IS NOT NULL
        ) x
        GROUP BY x.ReceiptRowId, x.BillReferenceRowId
    )
    SELECT CONCAT('RECEIPT-', h.row_id, '-', rd.BillReferenceRowId) AS RowKey,
           'RECEIPT' AS ReportMode,
           r._f_row_id AS BillRowId,
           r.referenceid AS BillNo,
           CONVERT(date, r.referencedate) AS BillDate,
           h.row_id AS ReceiptRowId,
           h.bill_number AS ReceiptNo,
           CONVERT(date, h.billdate) AS ReceiptDate,
           ISNULL(NULLIF(rv.SeriesId, ''), rv.DocumentNo) AS VoucherNo,
           CONVERT(date, rv.VoucherDate) AS VoucherDate,
           ISNULL(bp.cust_name, ISNULL(rp.cust_name, '')) AS BillingParty,
           CONVERT(decimal(19, 2), ISNULL(r.amount, rd.BillAmount)) AS TotalAmount,
           CONVERT(decimal(19, 2), ISNULL(r.amount, rd.BillAmount)) AS BillAmount,
           CONVERT(decimal(19, 2), ISNULL(rd.TotalReceivedAmount, 0)) AS TotalReceivedAmount,
           CONVERT(decimal(19, 2),
               CASE WHEN ds.ReceiptRowId IS NOT NULL THEN ISNULL(ds.DeductionAmount, 0)
                    ELSE ISNULL(rd.LegacyDeductionAmount, 0) END) AS DeductionAmount,
           CASE WHEN ds.ReceiptRowId IS NOT NULL THEN ds.ChargeHeadBreakup
                WHEN ISNULL(rd.LegacyDeductionAmount, 0) <> 0 THEN 'Legacy manual deduction'
                ELSE '' END AS ChargeHeadBreakup,
           CASE WHEN ds.ReceiptRowId IS NOT NULL THEN ISNULL(dr.Remarks, '')
                ELSE ISNULL(lr.Remarks, '') END AS Remarks
    FROM dbo.tbl_receipts_head h
    INNER JOIN ReceiptDetail rd ON rd.ReceiptRowId = h.row_id
    INNER JOIN dbo.TBL_REFERENCE r ON r.row_id = rd.BillReferenceRowId
    LEFT JOIN dbo.TBL_BUS_CUST bp ON bp.row_id = r.party2Buscust
    LEFT JOIN dbo.TBL_BUS_CUST rp ON rp.row_id = h.bill_for2bus_cust
    LEFT JOIN DeductionSummary ds
           ON ds.ReceiptRowId = h.row_id
          AND ds.BillReferenceRowId = rd.BillReferenceRowId
    LEFT JOIN DeductionRemarks dr
           ON dr.ReceiptRowId = h.row_id
          AND dr.BillReferenceRowId = rd.BillReferenceRowId
    LEFT JOIN LegacyRemarks lr
           ON lr.ReceiptRowId = h.row_id
          AND lr.BillReferenceRowId = rd.BillReferenceRowId
    OUTER APPLY
    (
        SELECT TOP (1) vm.series_id AS SeriesId,
               vm.doc_num AS DocumentNo,
               vm.vch_date AS VoucherDate
        FROM dbo.TBL_VMASTER vm
        WHERE vm._f_row_id = h.row_id
          AND vm._f_obj_id = 131
        ORDER BY vm.row_id DESC
    ) rv
    WHERE ISNULL(h.isFinal, 0) = 1
      AND h.billdate >= @FromDate
      AND h.billdate < DATEADD(day, 1, @ToDate)
      AND (@BranchRowId <= 0 OR h.bill_recfor2branch = @BranchRowId)
      AND (CASE WHEN ds.ReceiptRowId IS NOT NULL THEN ISNULL(ds.DeductionAmount, 0)
                ELSE ISNULL(rd.LegacyDeductionAmount, 0) END) > 0
      AND (h.status IS NULL OR h.status <> dbo.rwf_fn_getAppListElmRowId('RECEIPT_STATUS', 'CANCEL'))
    ORDER BY h.billdate, h.bill_number, r.referenceid;
END;
GO
