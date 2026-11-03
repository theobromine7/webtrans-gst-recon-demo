/*
    PENDING / UNPOSTED CASH MEMO GST ALIGNMENT

    Covers source rows where CS-detail GST is greater than the GST stored against
    the LR, including Credit cash memos for which no Receipt voucher was posted.

    Example checked on live data:
      LR 2615201187 / cash memo row 500249910
      CS IGST = 115, LR IGST = 100, excess = 15

    This script changes source tables only. It does not create, update or delete
    TBL_VMASTER, TBL_VOUCHER_DETAIL or TBL_REFERENCE records.
*/

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

DECLARE @FromDate date='20260930';
DECLARE @SourceObjectId int=269;
DECLARE @CommitChange bit=0;       -- Preview first. Change only this value to 1 after review.
DECLARE @Tolerance decimal(19,4)=0.01;

DROP TABLE IF EXISTS #LrTax;
DROP TABLE IF EXISTS #PendingDetail;
DROP TABLE IF EXISTS #PendingHead;

SELECT
    lc.lr_chrg_item2lr_head AS LrRowId,
    CONVERT(decimal(19,4),SUM(CASE WHEN ch.chrg_code='@CGS' THEN ISNULL(lc.amount,0) ELSE 0 END)) AS LrCGST,
    CONVERT(decimal(19,4),SUM(CASE WHEN ch.chrg_code='@SGS' THEN ISNULL(lc.amount,0) ELSE 0 END)) AS LrSGST,
    CONVERT(decimal(19,4),SUM(CASE WHEN ch.chrg_code='@IGS' THEN ISNULL(lc.amount,0) ELSE 0 END)) AS LrIGST,
    CONVERT(decimal(19,4),SUM(CASE WHEN ch.chrg_code='@UGS' THEN ISNULL(lc.amount,0) ELSE 0 END)) AS LrUGST
INTO #LrTax
FROM dbo.TBL_LR_CHARGES lc
JOIN dbo.TBL_CHRG_HEAD ch ON ch.row_id=lc.lr_chrg_hd2chrg_hd
GROUP BY lc.lr_chrg_item2lr_head;

/*
   Only reduce over-stated CS tax. A row where CS tax is below LR tax is not
   changed by this script because that requires a different business decision.
*/
SELECT
    h.row_id AS CashMemoRowId,
    h.challen_id AS CashMemoNo,
    h.receiptmode2AppElm,
    d.row_id AS CashDetailRowId,
    d.chal_for2challr_head AS LrRowId,
    lr.lr_id AS LrNo,
    CONVERT(decimal(19,4),ISNULL(d.CGST,0)) AS OldCGST,
    CONVERT(decimal(19,4),ISNULL(d.SGST,0)) AS OldSGST,
    CONVERT(decimal(19,4),ISNULL(d.IGST,0)) AS OldIGST,
    CONVERT(decimal(19,4),ISNULL(d.UGST,0)) AS OldUGST,
    CONVERT(decimal(19,4),ISNULL(t.LrCGST,0)) AS NewCGST,
    CONVERT(decimal(19,4),ISNULL(t.LrSGST,0)) AS NewSGST,
    CONVERT(decimal(19,4),ISNULL(t.LrIGST,0)) AS NewIGST,
    CONVERT(decimal(19,4),ISNULL(t.LrUGST,0)) AS NewUGST,
    CONVERT(decimal(19,4),
        (ISNULL(d.CGST,0)-ISNULL(t.LrCGST,0))+
        (ISNULL(d.SGST,0)-ISNULL(t.LrSGST,0))+
        (ISNULL(d.IGST,0)-ISNULL(t.LrIGST,0))+
        (ISNULL(d.UGST,0)-ISNULL(t.LrUGST,0))) AS ExcessGst
INTO #PendingDetail
FROM dbo.TBL_CHALLEN_HEAD_SALES h
JOIN dbo.TBL_CHALLEN_DETAILS_SALES d ON d.chal_for2chal_head=h.row_id
JOIN dbo.TBL_LR_HEAD lr ON lr.row_id=d.chal_for2challr_head
LEFT JOIN #LrTax t ON t.LrRowId=d.chal_for2challr_head
WHERE h._f_obj_id=@SourceObjectId
  AND h.create_dt>=@FromDate
  AND ISNULL(d.CGST,0)>=ISNULL(t.LrCGST,0)
  AND ISNULL(d.SGST,0)>=ISNULL(t.LrSGST,0)
  AND ISNULL(d.IGST,0)>=ISNULL(t.LrIGST,0)
  AND ISNULL(d.UGST,0)>=ISNULL(t.LrUGST,0)
  AND
  (
      (ISNULL(d.CGST,0)-ISNULL(t.LrCGST,0))+
      (ISNULL(d.SGST,0)-ISNULL(t.LrSGST,0))+
      (ISNULL(d.IGST,0)-ISNULL(t.LrIGST,0))+
      (ISNULL(d.UGST,0)-ISNULL(t.LrUGST,0))
  )>@Tolerance
  AND NOT EXISTS
  (
      SELECT 1
      FROM dbo.TBL_VMASTER vm
      JOIN dbo.TBL_VOUCHERTYPE vt
        ON vt.row_id=vm.vmaster2vouchertype
       AND vt.vt_name='Receipt'
      WHERE vm._f_obj_id=h._f_obj_id
        AND vm._f_row_id=ISNULL(h._f_row_id,h.row_id)
        AND LTRIM(RTRIM(ISNULL(vm.doc_num,'')))=LTRIM(RTRIM(ISNULL(h.challen_id,'')))
  );

IF NOT EXISTS (SELECT 1 FROM #PendingDetail)
BEGIN
    PRINT 'No pending unposted CS-over-LR GST rows were found. Nothing was changed.';
    RETURN;
END;

/* The live data currently has one CS detail for each cash-memo/LR pair. */
IF EXISTS
(
    SELECT CashMemoRowId,LrRowId
    FROM #PendingDetail
    GROUP BY CashMemoRowId,LrRowId
    HAVING COUNT(*)<>1
)
    THROW 52100,'Multiple CS details exist for one cash-memo/LR pair. Nothing was changed.',1;

SELECT
    p.CashMemoRowId,
    MAX(p.CashMemoNo) AS CashMemoNo,
    MAX(p.receiptmode2AppElm) AS ReceiptMode,
    CONVERT(decimal(19,4),SUM(p.ExcessGst)) AS ExcessGst,
    CONVERT(decimal(19,4),SUM(p.NewCGST)) AS NewHeaderCGST,
    CONVERT(decimal(19,4),SUM(p.NewSGST)) AS NewHeaderSGST,
    CONVERT(decimal(19,4),SUM(p.NewIGST)) AS NewHeaderIGST,
    CONVERT(decimal(19,4),SUM(p.NewUGST)) AS NewHeaderUGST
INTO #PendingHead
FROM #PendingDetail p
GROUP BY p.CashMemoRowId;

/* Detailed preview. */
SELECT
    p.CashMemoRowId,p.CashMemoNo,p.receiptmode2AppElm,
    elm.elm_ref AS ReceiptModeRef,
    p.CashDetailRowId,p.LrRowId,p.LrNo,
    p.OldCGST,p.NewCGST,p.OldSGST,p.NewSGST,
    p.OldIGST,p.NewIGST,p.OldUGST,p.NewUGST,p.ExcessGst
FROM #PendingDetail p
LEFT JOIN dbo.TBL_APP_LIST_ELM elm ON elm.row_id=p.receiptmode2AppElm
ORDER BY p.CashMemoNo,p.LrNo;

SELECT
    COUNT(*) AS PendingDetailRows,
    COUNT(DISTINCT CashMemoRowId) AS PendingCashMemos,
    SUM(CASE WHEN receiptmode2AppElm=268435634 THEN 1 ELSE 0 END) AS CreditCashMemos,
    CONVERT(decimal(19,4),SUM(ExcessGst)) AS TotalExcessGst
FROM #PendingDetail;

IF @CommitChange=0
BEGIN
    PRINT 'READ-ONLY PREVIEW COMPLETE: no transaction was started and no rows were changed.';
    RETURN;
END;

BEGIN TRY
    BEGIN TRANSACTION;

    SELECT h.row_id
    FROM dbo.TBL_CHALLEN_HEAD_SALES h WITH (UPDLOCK,HOLDLOCK)
    JOIN #PendingHead p ON p.CashMemoRowId=h.row_id;

    SELECT d.row_id
    FROM dbo.TBL_CHALLEN_DETAILS_SALES d WITH (UPDLOCK,HOLDLOCK)
    JOIN #PendingDetail p ON p.CashDetailRowId=d.row_id;

    IF OBJECT_ID(N'dbo.LGT_GST_PENDING_FIX_20261003_HEAD_BKP',N'U') IS NOT NULL
       OR OBJECT_ID(N'dbo.LGT_GST_PENDING_FIX_20261003_DETAIL_BKP',N'U') IS NOT NULL
       OR OBJECT_ID(N'dbo.LGT_GST_PENDING_FIX_20261003_CHARGE_BKP',N'U') IS NOT NULL
        THROW 52101,'Pending-GST backup tables already exist. Nothing was changed.',1;

    SELECT h.*
    INTO dbo.LGT_GST_PENDING_FIX_20261003_HEAD_BKP
    FROM dbo.TBL_CHALLEN_HEAD_SALES h
    JOIN #PendingHead p ON p.CashMemoRowId=h.row_id;

    SELECT d.*
    INTO dbo.LGT_GST_PENDING_FIX_20261003_DETAIL_BKP
    FROM dbo.TBL_CHALLEN_DETAILS_SALES d
    JOIN #PendingDetail p ON p.CashDetailRowId=d.row_id;

    SELECT c.*
    INTO dbo.LGT_GST_PENDING_FIX_20261003_CHARGE_BKP
    FROM dbo.TBL_CHALLEN_CHARGES_SALES c
    WHERE EXISTS
    (
        SELECT 1
        FROM #PendingDetail p
        WHERE p.CashMemoRowId=c.chal_for2chal_head
          AND p.LrRowId=c.chal_for2challr_head
    );

    UPDATE d
       SET CGST=p.NewCGST,
           SGST=p.NewSGST,
           IGST=p.NewIGST,
           UGST=p.NewUGST
    FROM dbo.TBL_CHALLEN_DETAILS_SALES d
    JOIN #PendingDetail p ON p.CashDetailRowId=d.row_id;

    /* Align existing CS GST charge rows to the LR component. No new rows are created. */
    UPDATE c
       SET charges_amount=
           CASE ch.chrg_code
             WHEN '@CGS' THEN p.NewCGST
             WHEN '@SGS' THEN p.NewSGST
             WHEN '@IGS' THEN p.NewIGST
             WHEN '@UGS' THEN p.NewUGST
           END
    FROM dbo.TBL_CHALLEN_CHARGES_SALES c
    JOIN #PendingDetail p
      ON p.CashMemoRowId=c.chal_for2chal_head
     AND p.LrRowId=c.chal_for2challr_head
    JOIN dbo.TBL_CHRG_HEAD ch ON ch.row_id=c.chal_charges2charg_head
    WHERE ch.chrg_code IN ('@CGS','@SGS','@IGS','@UGS');

    /* total_amount remains unchanged: it is the GST-exclusive source amount. */
    UPDATE h
       SET CGST=p.NewHeaderCGST,
           SGST=p.NewHeaderSGST,
           IGST=p.NewHeaderIGST,
           UGST=p.NewHeaderUGST,
           Total_Received_Amount=
             CASE
               WHEN ABS(ISNULL(h.Total_Received_Amount,0)-
                        (ISNULL(h.total_amount,0)-ISNULL(h.TDS,0)-ISNULL(h.Deduction,0)+p.ExcessGst+
                         p.NewHeaderCGST+p.NewHeaderSGST+p.NewHeaderIGST+p.NewHeaderUGST))<=@Tolerance
               THEN ISNULL(h.Total_Received_Amount,0)-p.ExcessGst
               ELSE h.Total_Received_Amount
             END
    FROM dbo.TBL_CHALLEN_HEAD_SALES h
    JOIN #PendingHead p ON p.CashMemoRowId=h.row_id;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.TBL_CHALLEN_DETAILS_SALES d
        JOIN #PendingDetail p ON p.CashDetailRowId=d.row_id
        WHERE ABS(ISNULL(d.CGST,0)-p.NewCGST)>@Tolerance
           OR ABS(ISNULL(d.SGST,0)-p.NewSGST)>@Tolerance
           OR ABS(ISNULL(d.IGST,0)-p.NewIGST)>@Tolerance
           OR ABS(ISNULL(d.UGST,0)-p.NewUGST)>@Tolerance
    ) THROW 52102,'Final CS-detail GST validation failed. All changes were rolled back.',1;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.TBL_CHALLEN_HEAD_SALES h
        JOIN #PendingHead p ON p.CashMemoRowId=h.row_id
        WHERE ABS(ISNULL(h.CGST,0)-p.NewHeaderCGST)>@Tolerance
           OR ABS(ISNULL(h.SGST,0)-p.NewHeaderSGST)>@Tolerance
           OR ABS(ISNULL(h.IGST,0)-p.NewHeaderIGST)>@Tolerance
           OR ABS(ISNULL(h.UGST,0)-p.NewHeaderUGST)>@Tolerance
    ) THROW 52103,'Final cash-memo header GST validation failed. All changes were rolled back.',1;

    COMMIT TRANSACTION;
    PRINT 'PENDING UNPOSTED CASH MEMO GST ALIGNMENT COMMITTED.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
