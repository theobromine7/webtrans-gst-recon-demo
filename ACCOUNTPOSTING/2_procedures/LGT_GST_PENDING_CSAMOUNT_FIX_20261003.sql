/*
    FOLLOW-UP: CONVERT CSAmount FROM GST-INCLUSIVE TO GST-EXCLUSIVE BASE

    Scope is restricted to the 22 detail rows backed up by the previously
    committed LGT_GST_PENDING_FIX_20261003 correction.

    Example:
      Gross LR/old CS amount = 2300
      Correct IGST           =  100
      Correct CSAmount       = 2200
      Displayed total        = 2300

    No accounting voucher table is changed.
*/

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

DECLARE @CommitChange bit=0;       -- Preview first. Change only this value to 1 after review.
DECLARE @Tolerance decimal(19,4)=0.01;

IF OBJECT_ID(N'dbo.LGT_GST_PENDING_FIX_20261003_DETAIL_BKP',N'U') IS NULL
    THROW 52200,'Required original pending-detail backup table is missing.',1;

DROP TABLE IF EXISTS #DetailFix;
DROP TABLE IF EXISTS #HeadFix;

SELECT
    h.row_id AS CashMemoRowId,
    h.challen_id AS CashMemoNo,
    d.row_id AS CashDetailRowId,
    lr.lr_id AS LrNo,
    CONVERT(decimal(19,4),ISNULL(d.CSAmount,0)) AS OldCSAmount,
    CONVERT(decimal(19,4),ISNULL(d.CGST,0)+ISNULL(d.SGST,0)+ISNULL(d.IGST,0)+ISNULL(d.UGST,0)) AS CurrentGst,
    CONVERT(decimal(19,4),ISNULL(d.CSAmount,0)-
        (ISNULL(d.CGST,0)+ISNULL(d.SGST,0)+ISNULL(d.IGST,0)+ISNULL(d.UGST,0))) AS NewCSAmount
INTO #DetailFix
FROM dbo.LGT_GST_PENDING_FIX_20261003_DETAIL_BKP original_bkp
JOIN dbo.TBL_CHALLEN_DETAILS_SALES d ON d.row_id=original_bkp.row_id
JOIN dbo.TBL_CHALLEN_HEAD_SALES h ON h.row_id=d.chal_for2chal_head
JOIN dbo.TBL_LR_HEAD lr ON lr.row_id=d.chal_for2challr_head;

IF NOT EXISTS (SELECT 1 FROM #DetailFix)
    THROW 52201,'No backed-up pending detail row is available for CSAmount correction.',1;

IF EXISTS (SELECT 1 FROM #DetailFix WHERE NewCSAmount<=0 OR CurrentGst<=0)
    THROW 52202,'At least one proposed CSAmount or GST value is not positive. Nothing was changed.',1;

/* Ensure this is the first application and the gross CSAmount still matches the original backup. */
IF EXISTS
(
    SELECT 1
    FROM #DetailFix f
    JOIN dbo.LGT_GST_PENDING_FIX_20261003_DETAIL_BKP b ON b.row_id=f.CashDetailRowId
    WHERE ABS(ISNULL(f.OldCSAmount,0)-ISNULL(b.CSAmount,0))>@Tolerance
)
    THROW 52203,'A CSAmount already differs from the original backup. Nothing was changed.',1;

SELECT
    f.CashMemoRowId,
    MAX(f.CashMemoNo) AS CashMemoNo,
    CONVERT(decimal(19,4),SUM(f.CurrentGst)) AS GstRemovedFromCSAmount,
    CONVERT(decimal(19,4),SUM(f.NewCSAmount)) AS NewHeaderTotalAmount
INTO #HeadFix
FROM #DetailFix f
GROUP BY f.CashMemoRowId;

/* Every scoped cash memo currently has exactly one detail; block if that changes. */
IF EXISTS
(
    SELECT h.CashMemoRowId
    FROM #HeadFix h
    JOIN dbo.TBL_CHALLEN_DETAILS_SALES d ON d.chal_for2chal_head=h.CashMemoRowId
    GROUP BY h.CashMemoRowId
    HAVING COUNT(*)<>(SELECT COUNT(*) FROM #DetailFix f WHERE f.CashMemoRowId=h.CashMemoRowId)
)
    THROW 52204,'A scoped cash memo contains an additional detail row. Nothing was changed.',1;

/* Preview detail and resulting displayed total. */
SELECT
    f.CashMemoRowId,f.CashMemoNo,f.CashDetailRowId,f.LrNo,
    f.OldCSAmount,f.CurrentGst,f.NewCSAmount,
    f.NewCSAmount+f.CurrentGst AS NewDisplayedTotal,
    h.total_amount AS OldHeaderTotalAmount,
    hf.NewHeaderTotalAmount,
    h.Total_Received_Amount AS OldReceivedAmount,
    CASE
      WHEN h.Total_Received_Amount IS NULL THEN NULL
      WHEN ABS(ISNULL(h.Total_Received_Amount,0)-
               (ISNULL(h.total_amount,0)+ISNULL(h.CGST,0)+ISNULL(h.SGST,0)+ISNULL(h.IGST,0)+ISNULL(h.UGST,0)
                -ISNULL(h.TDS,0)-ISNULL(h.Deduction,0)))<=@Tolerance
      THEN h.Total_Received_Amount-hf.GstRemovedFromCSAmount
      ELSE h.Total_Received_Amount
    END AS NewReceivedAmount
FROM #DetailFix f
JOIN #HeadFix hf ON hf.CashMemoRowId=f.CashMemoRowId
JOIN dbo.TBL_CHALLEN_HEAD_SALES h ON h.row_id=f.CashMemoRowId
ORDER BY f.CashMemoNo;

SELECT
    COUNT(*) AS DetailRowsToUpdate,
    COUNT(DISTINCT CashMemoRowId) AS CashMemosToUpdate,
    CONVERT(decimal(19,4),SUM(CurrentGst)) AS TotalGstRemovedFromCSAmount
FROM #DetailFix;

IF @CommitChange=0
BEGIN
    PRINT 'READ-ONLY PREVIEW COMPLETE: no transaction was started and no rows were changed.';
    RETURN;
END;

BEGIN TRY
    BEGIN TRANSACTION;

    SELECT d.row_id
    FROM dbo.TBL_CHALLEN_DETAILS_SALES d WITH (UPDLOCK,HOLDLOCK)
    JOIN #DetailFix f ON f.CashDetailRowId=d.row_id;

    SELECT h.row_id
    FROM dbo.TBL_CHALLEN_HEAD_SALES h WITH (UPDLOCK,HOLDLOCK)
    JOIN #HeadFix f ON f.CashMemoRowId=h.row_id;

    IF OBJECT_ID(N'dbo.LGT_GST_PENDING_CSAMOUNT_20261003_HEAD_BKP',N'U') IS NOT NULL
       OR OBJECT_ID(N'dbo.LGT_GST_PENDING_CSAMOUNT_20261003_DETAIL_BKP',N'U') IS NOT NULL
        THROW 52205,'CSAmount follow-up backup tables already exist. Nothing was changed.',1;

    SELECT h.*
    INTO dbo.LGT_GST_PENDING_CSAMOUNT_20261003_HEAD_BKP
    FROM dbo.TBL_CHALLEN_HEAD_SALES h
    JOIN #HeadFix f ON f.CashMemoRowId=h.row_id;

    SELECT d.*
    INTO dbo.LGT_GST_PENDING_CSAMOUNT_20261003_DETAIL_BKP
    FROM dbo.TBL_CHALLEN_DETAILS_SALES d
    JOIN #DetailFix f ON f.CashDetailRowId=d.row_id;

    UPDATE d
       SET CSAmount=f.NewCSAmount
    FROM dbo.TBL_CHALLEN_DETAILS_SALES d
    JOIN #DetailFix f ON f.CashDetailRowId=d.row_id;

    UPDATE h
       SET total_amount=f.NewHeaderTotalAmount,
           Total_Received_Amount=
             CASE
               WHEN h.Total_Received_Amount IS NULL THEN NULL
               WHEN ABS(ISNULL(h.Total_Received_Amount,0)-
                        (ISNULL(h.total_amount,0)+ISNULL(h.CGST,0)+ISNULL(h.SGST,0)+ISNULL(h.IGST,0)+ISNULL(h.UGST,0)
                         -ISNULL(h.TDS,0)-ISNULL(h.Deduction,0)))<=@Tolerance
               THEN h.Total_Received_Amount-f.GstRemovedFromCSAmount
               ELSE h.Total_Received_Amount
             END
    FROM dbo.TBL_CHALLEN_HEAD_SALES h
    JOIN #HeadFix f ON f.CashMemoRowId=h.row_id;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.TBL_CHALLEN_DETAILS_SALES d
        JOIN #DetailFix f ON f.CashDetailRowId=d.row_id
        WHERE ABS(ISNULL(d.CSAmount,0)-f.NewCSAmount)>@Tolerance
    ) THROW 52206,'Final detail CSAmount validation failed. All changes were rolled back.',1;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.TBL_CHALLEN_HEAD_SALES h
        JOIN #HeadFix f ON f.CashMemoRowId=h.row_id
        WHERE ABS(ISNULL(h.total_amount,0)-f.NewHeaderTotalAmount)>@Tolerance
    ) THROW 52207,'Final header total validation failed. All changes were rolled back.',1;

    COMMIT TRANSACTION;
    PRINT 'PENDING CASH MEMO CSAmount CORRECTION COMMITTED.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
