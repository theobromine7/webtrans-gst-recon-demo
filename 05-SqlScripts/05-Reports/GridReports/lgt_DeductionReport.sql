/* ============================================================================================
   Stored Procedure: lgt_DeductionReport
   Description   : Generates the deduction report based on receipt details, challans, and vouchers.
   ============================================================================================ */

IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_DeductionReport') AND type = 'P')
BEGIN
    DROP PROCEDURE dbo.lgt_DeductionReport;
END
GO

CREATE PROCEDURE dbo.lgt_DeductionReport
    @FromDate DATETIME,
    @ToDate   DATETIME
AS
BEGIN
    SET NOCOUNT ON;

    -- Date validation
    IF @FromDate IS NULL OR @ToDate IS NULL
    BEGIN
        RAISERROR('From Date and To Date are required.', 16, 1);
        RETURN;
    END;

    IF @FromDate > @ToDate
    BEGIN
        RAISERROR('From Date cannot be later than To Date.', 16, 1);
        RETURN;
    END;

    SELECT
        ISNULL(detail.row_id, 0) AS ReceiptDetailRowId,
        ISNULL(CONVERT(VARCHAR(100), challan.challen_id), '') AS BillNo,
        ISNULL(CONVERT(VARCHAR(100), receipt.bill_number), '') AS ReceiptNo,
        ISNULL(
            COALESCE(
                NULLIF(LTRIM(RTRIM(CONVERT(VARCHAR(100), voucher.series_id))), ''),
                NULLIF(LTRIM(RTRIM(CONVERT(VARCHAR(100), voucher.doc_num))), ''),
                ''
            ),
            ''
        ) AS VoucherNo,

        ISNULL(CONVERT(VARCHAR(10), voucher.vch_date, 105), '') AS VoucherDate,
        CAST(ISNULL(challan.total_amount, 0) AS DECIMAL(18, 2)) AS BillAmount,
        CAST(ISNULL(detail.deduction, 0) AS DECIMAL(18, 2)) AS DeductionAmount,
        ISNULL(reason.reason, '') AS Reason

    FROM TBL_RECEIPT_DET AS detail WITH (NOLOCK)

    INNER JOIN tbl_receipts_head AS receipt WITH (NOLOCK) ON receipt.row_id = detail.recdet2rec_head
    INNER JOIN TBL_CHALLEN_HEAD_SALES AS challan WITH (NOLOCK) ON challan.row_id = detail.recdet2chalen_head
   
   OUTER APPLY
    (
        SELECT TOP (1)
            vm.series_id,
            vm.doc_num,
            vm.vch_date
        FROM tbl_vmaster AS vm WITH (NOLOCK)

        INNER JOIN TBL_VOUCHERTYPE AS voucherType WITH (NOLOCK) ON voucherType.row_id = vm.vmaster2vouchertype
           AND voucherType.vt_name = 'Receipt'
        WHERE vm._f_row_id = receipt.row_id AND vm._f_obj_id = 131

        ORDER BY vm.row_id DESC
    ) AS voucher

    LEFT JOIN dbo.TBL_REASON_MASTER AS reason WITH (NOLOCK)
        ON reason.row_id = detail.deduction_reason
    WHERE COALESCE(voucher.vch_date, receipt.billdate) >= @FromDate
      AND COALESCE(voucher.vch_date, receipt.billdate) < DATEADD(DAY, 1, @ToDate)
    ORDER BY COALESCE(voucher.vch_date, receipt.billdate), receipt.bill_number, challan.challen_id;
END;
GO