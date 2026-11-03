/*
    ONE-TIME CASH MEMO GST CORRECTION - CORRECTED 2026-10-03

    IMPORTANT LIVE DATA FINDINGS
      1. Several cash memos share the same _f_row_id. The Receipt voucher must also
         match TBL_VMASTER.doc_num = TBL_CHALLEN_HEAD_SALES.challen_id.
      2. total_amount is the GST-exclusive cash-memo base and must not be reduced.
      3. Total_Received_Amount may already exclude GST. It is reduced only when it
         equals base receivable + the problem GST.
      4. GST charge rows can legitimately be absent. Existing rows are zeroed, but
         zero charge GST is not a blocking condition.
      5. A cash memo can have no Receipt voucher, or a Receipt voucher already net
         of GST. Voucher rows are changed only when the exact voucher contains GST.

    @CommitChange = 0: read-only preview; returns before BEGIN TRANSACTION.
    @CommitChange = 1: creates permanent backups and commits validated changes.
*/

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

DECLARE @FromDate date = '20260930';
DECLARE @SourceObjectId int = 269;
DECLARE @CommitChange bit = 0;
DECLARE @Tolerance decimal(19,4) = 0.01;

DECLARE @DebitType int = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE','DEBIT');
DECLARE @CreditType int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');

IF ISNULL(@DebitType,0)=0 OR ISNULL(@CreditType,0)=0
    THROW 51000, 'Debit/Credit application-list IDs could not be resolved.', 1;

DROP TABLE IF EXISTS #LrGst;
DROP TABLE IF EXISTS #IssueRows;
DROP TABLE IF EXISTS #Fix;

SELECT
    lc.lr_chrg_item2lr_head AS LrRowId,
    CONVERT(decimal(19,4),SUM(CASE WHEN ch.chrg_code IN ('@CGS','@SGS','@IGS','@UGS')
                                   THEN ISNULL(lc.amount,0) ELSE 0 END)) AS LrGst
INTO #LrGst
FROM dbo.TBL_LR_CHARGES lc
JOIN dbo.TBL_CHRG_HEAD ch ON ch.row_id=lc.lr_chrg_hd2chrg_hd
GROUP BY lc.lr_chrg_item2lr_head;

SELECT
    h.row_id AS CashMemoRowId,
    h.challen_id AS CashMemoNo,
    d.row_id AS CashDetailRowId,
    d.chal_for2challr_head AS LrRowId,
    CONVERT(decimal(19,4),ISNULL(d.CGST,0)+ISNULL(d.SGST,0)+ISNULL(d.IGST,0)+ISNULL(d.UGST,0)) AS DetailGst
INTO #IssueRows
FROM dbo.TBL_CHALLEN_HEAD_SALES h
JOIN dbo.TBL_CHALLEN_DETAILS_SALES d ON d.chal_for2chal_head=h.row_id
LEFT JOIN #LrGst lg ON lg.LrRowId=d.chal_for2challr_head
WHERE h._f_obj_id=@SourceObjectId
  AND h.create_dt>=@FromDate
  AND ISNULL(d.CGST,0)+ISNULL(d.SGST,0)+ISNULL(d.IGST,0)+ISNULL(d.UGST,0)>0
  AND ISNULL(lg.LrGst,0)=0;

IF NOT EXISTS (SELECT 1 FROM #IssueRows)
    THROW 51001, 'No matching CS/LR GST mismatch was found. Nothing was changed.', 1;

;WITH IssueByCash AS
(
    SELECT CashMemoRowId,MAX(ISNULL(CashMemoNo,'')) CashMemoNo,
           CONVERT(decimal(19,4),SUM(DetailGst)) IssueGst
    FROM #IssueRows
    GROUP BY CashMemoRowId
),
AllDetail AS
(
    SELECT d.chal_for2chal_head CashMemoRowId,
           CONVERT(decimal(19,4),SUM(ISNULL(d.CGST,0)+ISNULL(d.SGST,0)+ISNULL(d.IGST,0)+ISNULL(d.UGST,0))) AllDetailGst
    FROM dbo.TBL_CHALLEN_DETAILS_SALES d
    GROUP BY d.chal_for2chal_head
),
CashCharge AS
(
    SELECT c.chal_for2chal_head CashMemoRowId,
           CONVERT(decimal(19,4),SUM(CASE WHEN ch.chrg_code IN ('@CGS','@SGS','@IGS','@UGS')
                                         THEN ISNULL(c.charges_amount,0) ELSE 0 END)) CashChargeGst
    FROM dbo.TBL_CHALLEN_CHARGES_SALES c
    JOIN dbo.TBL_CHRG_HEAD ch ON ch.row_id=c.chal_charges2charg_head
    GROUP BY c.chal_for2chal_head
)
SELECT
    i.CashMemoRowId,
    i.CashMemoNo,
    vm.VMasterRowId,
    vm.VMasterCount,
    va.DebitDetailRowId,
    va.ReceivedDebitCount,
    va.OldDebit,
    va.DebitTotal,
    va.CreditTotal,
    va.VoucherGst,
    va.VoucherGstRowCount,
    i.IssueGst,
    CONVERT(decimal(19,4),ISNULL(h.CGST,0)+ISNULL(h.SGST,0)+ISNULL(h.IGST,0)) HeaderGst,
    CONVERT(decimal(19,4),ISNULL(ad.AllDetailGst,0)) AllDetailGst,
    CONVERT(decimal(19,4),ISNULL(cc.CashChargeGst,0)) CashChargeGst,
    CONVERT(decimal(19,4),ISNULL(h.total_amount,0)) OldTotalAmount,
    CONVERT(decimal(19,4),ISNULL(h.Total_Received_Amount,0)) OldReceived,
    CONVERT(decimal(19,4),ISNULL(h.TDS,0)) Tds,
    CONVERT(decimal(19,4),ISNULL(h.Deduction,0)) Deduction,
    CONVERT(decimal(19,4),ISNULL(h.total_amount,0)-ISNULL(h.TDS,0)-ISNULL(h.Deduction,0)) BaseReceivable,
    CONVERT(decimal(19,4),
        CASE
          WHEN ABS(ISNULL(h.Total_Received_Amount,0)-
                   (ISNULL(h.total_amount,0)-ISNULL(h.TDS,0)-ISNULL(h.Deduction,0)+i.IssueGst))<=@Tolerance
          THEN ISNULL(h.Total_Received_Amount,0)-i.IssueGst
          ELSE ISNULL(h.Total_Received_Amount,0)
        END) NewReceived,
    CONVERT(varchar(50),'') FixMode,
    CONVERT(varchar(500),'') BlockedReason
INTO #Fix
FROM IssueByCash i
JOIN dbo.TBL_CHALLEN_HEAD_SALES h ON h.row_id=i.CashMemoRowId
LEFT JOIN AllDetail ad ON ad.CashMemoRowId=i.CashMemoRowId
LEFT JOIN CashCharge cc ON cc.CashMemoRowId=i.CashMemoRowId
OUTER APPLY
(
    SELECT MAX(v.row_id) VMasterRowId,COUNT(*) VMasterCount
    FROM dbo.TBL_VMASTER v
    JOIN dbo.TBL_VOUCHERTYPE vt ON vt.row_id=v.vmaster2vouchertype AND vt.vt_name='Receipt'
    WHERE v._f_obj_id=ISNULL(h._f_obj_id,@SourceObjectId)
      AND v._f_row_id=ISNULL(h._f_row_id,h.row_id)
      AND LTRIM(RTRIM(ISNULL(v.doc_num,'')))=LTRIM(RTRIM(ISNULL(h.challen_id,'')))
) vm
OUTER APPLY
(
    SELECT
        NULLIF(MAX(CASE WHEN d.vch_amt_type2app_elm=@DebitType
                            AND d.narration IN ('Received by bank','Received in cash')
                        THEN d.row_id ELSE 0 END),0) DebitDetailRowId,
        SUM(CASE WHEN d.vch_amt_type2app_elm=@DebitType
                      AND d.narration IN ('Received by bank','Received in cash') THEN 1 ELSE 0 END) ReceivedDebitCount,
        NULLIF(MAX(CASE WHEN d.vch_amt_type2app_elm=@DebitType
                            AND d.narration IN ('Received by bank','Received in cash')
                        THEN CONVERT(decimal(19,4),ISNULL(d.amount,0)) ELSE CONVERT(decimal(19,4),0) END),0) OldDebit,
        CONVERT(decimal(19,4),SUM(CASE WHEN d.vch_amt_type2app_elm=@DebitType THEN ISNULL(d.amount,0) ELSE 0 END)) DebitTotal,
        CONVERT(decimal(19,4),SUM(CASE WHEN d.vch_amt_type2app_elm=@CreditType THEN ISNULL(d.amount,0) ELSE 0 END)) CreditTotal,
        CONVERT(decimal(19,4),SUM(CASE WHEN d.vch_amt_type2app_elm=@CreditType
                                           AND d.narration IN ('GST @CGS','GST @SGS','GST @IGS','GST @UGS')
                                      THEN ISNULL(d.amount,0) ELSE 0 END)) VoucherGst,
        SUM(CASE WHEN d.vch_amt_type2app_elm=@CreditType
                      AND d.narration IN ('GST @CGS','GST @SGS','GST @IGS','GST @UGS') THEN 1 ELSE 0 END) VoucherGstRowCount
    FROM dbo.TBL_VOUCHER_DETAIL d
    WHERE d.voucherdetail2vmaster=vm.VMasterRowId
) va;

UPDATE f
SET FixMode=
    CASE
      WHEN ISNULL(f.VMasterCount,0)=0 THEN 'SOURCE_ONLY_NO_VOUCHER'
      WHEN ABS(ISNULL(f.VoucherGst,0))<=@Tolerance
       AND ABS(ISNULL(f.DebitTotal,0)-ISNULL(f.BaseReceivable,0))<=@Tolerance
        THEN 'SOURCE_ONLY_VOUCHER_ALREADY_NET'
      WHEN ABS(ISNULL(f.VoucherGst,0)-ISNULL(f.IssueGst,0))<=@Tolerance
       AND ABS(ISNULL(f.DebitTotal,0)-(ISNULL(f.BaseReceivable,0)+ISNULL(f.IssueGst,0)))<=@Tolerance
        THEN 'SOURCE_AND_VOUCHER'
      ELSE 'BLOCKED'
    END
FROM #Fix f;

UPDATE f SET BlockedReason=
    CASE
      WHEN ISNULL(f.VMasterCount,0)>1 THEN 'More than one exact Receipt voucher matches cash memo document number'
      WHEN ABS(ISNULL(f.IssueGst,0)-ISNULL(f.AllDetailGst,0))>@Tolerance THEN 'Cash memo also contains GST for a non-target LR'
      WHEN ABS(ISNULL(f.IssueGst,0)-ISNULL(f.HeaderGst,0))>@Tolerance THEN 'Header GST does not equal problem-detail GST'
      WHEN ABS(ISNULL(f.CashChargeGst,0))>@Tolerance
       AND ABS(ISNULL(f.IssueGst,0)-ISNULL(f.CashChargeGst,0))>@Tolerance THEN 'Nonzero CS charge GST does not equal problem-detail GST'
      WHEN ISNULL(f.OldReceived,0)>0
       AND ABS(ISNULL(f.OldReceived,0)-ISNULL(f.BaseReceivable,0))>@Tolerance
       AND ABS(ISNULL(f.OldReceived,0)-(ISNULL(f.BaseReceivable,0)+ISNULL(f.IssueGst,0)))>@Tolerance
        THEN 'Received amount is neither base receivable nor base receivable plus GST'
      WHEN ISNULL(f.VMasterCount,0)=1 AND ISNULL(f.ReceivedDebitCount,0)<>1 THEN 'Expected exactly one Received debit row in exact Receipt voucher'
      WHEN ISNULL(f.VMasterCount,0)=1
       AND ABS(ISNULL(f.DebitTotal,0)-ISNULL(f.CreditTotal,0))>@Tolerance THEN 'Exact Receipt voucher is already unbalanced'
      WHEN f.FixMode='BLOCKED' THEN 'Exact Receipt voucher is neither GST-inclusive nor already net of GST'
      WHEN f.FixMode='SOURCE_AND_VOUCHER' AND EXISTS
      (
          SELECT 1 FROM dbo.[TBL_REFERENCE ] r
          JOIN dbo.TBL_VOUCHER_DETAIL d ON d.row_id=r.ref_vch_no2voucherdetail
          WHERE d.voucherdetail2vmaster=f.VMasterRowId
            AND d.vch_amt_type2app_elm=@CreditType
            AND d.narration IN ('GST @CGS','GST @SGS','GST @IGS','GST @UGS')
      ) THEN 'A reference points directly to a GST voucher row'
      WHEN f.FixMode='SOURCE_AND_VOUCHER' AND EXISTS
      (
          SELECT 1 FROM dbo.[TBL_REFERENCE ] r
          WHERE r.ref_vch_no2voucherdetail=f.DebitDetailRowId
            AND ABS(ISNULL(r.amount,0)-ISNULL(f.OldDebit,0))>@Tolerance
      ) THEN 'Received debit reference amount differs from debit amount'
      ELSE ''
    END
FROM #Fix f;

SELECT CashMemoRowId,CashMemoNo,VMasterRowId,FixMode,
       IssueGst AS RemoveGst,OldTotalAmount,
       OldReceived,NewReceived,BaseReceivable,
       OldDebit,
       CASE WHEN FixMode='SOURCE_AND_VOUCHER' THEN OldDebit-IssueGst ELSE OldDebit END NewDebit,
       DebitTotal,CreditTotal,VoucherGst,
       CASE WHEN BlockedReason='' THEN 'READY' ELSE 'BLOCKED' END Status,
       BlockedReason
FROM #Fix
ORDER BY CashMemoNo,CashMemoRowId;

SELECT
    COUNT(*) CashMemosFound,
    SUM(CASE WHEN BlockedReason='' THEN 1 ELSE 0 END) ReadyCashMemos,
    SUM(CASE WHEN BlockedReason<>'' THEN 1 ELSE 0 END) BlockedCashMemos,
    SUM(CASE WHEN BlockedReason='' AND FixMode='SOURCE_ONLY_NO_VOUCHER' THEN 1 ELSE 0 END) SourceOnlyNoVoucher,
    SUM(CASE WHEN BlockedReason='' AND FixMode='SOURCE_ONLY_VOUCHER_ALREADY_NET' THEN 1 ELSE 0 END) SourceOnlyVoucherAlreadyNet,
    SUM(CASE WHEN BlockedReason='' AND FixMode='SOURCE_AND_VOUCHER' THEN 1 ELSE 0 END) SourceAndVoucher
FROM #Fix;

IF EXISTS (SELECT 1 FROM #Fix WHERE BlockedReason<>'')
BEGIN
    SELECT * FROM #Fix WHERE BlockedReason<>'' ORDER BY CashMemoNo,CashMemoRowId;
    IF @CommitChange=1
        THROW 51010, 'At least one cash memo remains BLOCKED. No rows were changed. Review BlockedReason.',1;
END;

IF @CommitChange=0
BEGIN
    PRINT 'READ-ONLY PREVIEW COMPLETE: no transaction was started and no rows were changed.';
    RETURN;
END;

IF EXISTS (SELECT 1 FROM #Fix WHERE BlockedReason<>'')
    RETURN;

BEGIN TRY
    BEGIN TRANSACTION;

    IF OBJECT_ID(N'dbo.LGT_GST_FIX_20261003_HEAD_BKP',N'U') IS NOT NULL
       OR OBJECT_ID(N'dbo.LGT_GST_FIX_20261003_DETAIL_BKP',N'U') IS NOT NULL
       OR OBJECT_ID(N'dbo.LGT_GST_FIX_20261003_CHARGE_BKP',N'U') IS NOT NULL
       OR OBJECT_ID(N'dbo.LGT_GST_FIX_20261003_VD_BKP',N'U') IS NOT NULL
       OR OBJECT_ID(N'dbo.LGT_GST_FIX_20261003_REF_BKP',N'U') IS NOT NULL
        THROW 51011, 'Backup tables already exist. The committed correction was already started earlier.',1;

    SELECT h.* INTO dbo.LGT_GST_FIX_20261003_HEAD_BKP
    FROM dbo.TBL_CHALLEN_HEAD_SALES h JOIN #Fix f ON f.CashMemoRowId=h.row_id;

    SELECT d.* INTO dbo.LGT_GST_FIX_20261003_DETAIL_BKP
    FROM dbo.TBL_CHALLEN_DETAILS_SALES d JOIN #IssueRows i ON i.CashDetailRowId=d.row_id;

    SELECT c.* INTO dbo.LGT_GST_FIX_20261003_CHARGE_BKP
    FROM dbo.TBL_CHALLEN_CHARGES_SALES c
    JOIN dbo.TBL_CHRG_HEAD ch ON ch.row_id=c.chal_charges2charg_head
    WHERE ch.chrg_code IN ('@CGS','@SGS','@IGS','@UGS')
      AND EXISTS
      (
          SELECT 1
          FROM #IssueRows i
          WHERE i.CashMemoRowId=c.chal_for2chal_head
            AND i.LrRowId=c.chal_for2challr_head
      );

    SELECT d.* INTO dbo.LGT_GST_FIX_20261003_VD_BKP
    FROM dbo.TBL_VOUCHER_DETAIL d JOIN #Fix f ON f.VMasterRowId=d.voucherdetail2vmaster;

    SELECT r.* INTO dbo.LGT_GST_FIX_20261003_REF_BKP
    FROM dbo.[TBL_REFERENCE ] r
    JOIN dbo.TBL_VOUCHER_DETAIL d ON d.row_id=r.ref_vch_no2voucherdetail
    JOIN #Fix f ON f.VMasterRowId=d.voucherdetail2vmaster;

    UPDATE d SET CGST=0,SGST=0,IGST=0,UGST=0
    FROM dbo.TBL_CHALLEN_DETAILS_SALES d
    JOIN #IssueRows i ON i.CashDetailRowId=d.row_id;

    UPDATE c SET charges_amount=0
    FROM dbo.TBL_CHALLEN_CHARGES_SALES c
    JOIN #IssueRows i ON i.CashMemoRowId=c.chal_for2chal_head AND i.LrRowId=c.chal_for2challr_head
    JOIN dbo.TBL_CHRG_HEAD ch ON ch.row_id=c.chal_charges2charg_head
    WHERE ch.chrg_code IN ('@CGS','@SGS','@IGS','@UGS');

    /* total_amount is deliberately retained because live data confirms it is the GST-exclusive base. */
    UPDATE h
       SET CGST=0,SGST=0,IGST=0,
           Total_Received_Amount=f.NewReceived
    FROM dbo.TBL_CHALLEN_HEAD_SALES h
    JOIN #Fix f ON f.CashMemoRowId=h.row_id;

    UPDATE r SET amount=f.OldDebit-f.IssueGst
    FROM dbo.[TBL_REFERENCE ] r
    JOIN #Fix f ON f.DebitDetailRowId=r.ref_vch_no2voucherdetail
    WHERE f.FixMode='SOURCE_AND_VOUCHER';

    UPDATE d SET amount=f.OldDebit-f.IssueGst
    FROM dbo.TBL_VOUCHER_DETAIL d
    JOIN #Fix f ON f.DebitDetailRowId=d.row_id
    WHERE f.FixMode='SOURCE_AND_VOUCHER';

    DELETE d
    FROM dbo.TBL_VOUCHER_DETAIL d
    JOIN #Fix f ON f.VMasterRowId=d.voucherdetail2vmaster
    WHERE f.FixMode='SOURCE_AND_VOUCHER'
      AND d.vch_amt_type2app_elm=@CreditType
      AND d.narration IN ('GST @CGS','GST @SGS','GST @IGS','GST @UGS');

    IF EXISTS
    (
        SELECT f.VMasterRowId
        FROM #Fix f
        JOIN dbo.TBL_VOUCHER_DETAIL d ON d.voucherdetail2vmaster=f.VMasterRowId
        WHERE f.VMasterRowId IS NOT NULL
        GROUP BY f.VMasterRowId
        HAVING ABS(SUM(CASE WHEN d.vch_amt_type2app_elm=@DebitType THEN ISNULL(d.amount,0) ELSE 0 END)
                 -SUM(CASE WHEN d.vch_amt_type2app_elm=@CreditType THEN ISNULL(d.amount,0) ELSE 0 END))>@Tolerance
    ) THROW 51012, 'Final debit and credit totals differ. All changes were rolled back.',1;

    IF EXISTS
    (
        SELECT 1 FROM dbo.TBL_CHALLEN_DETAILS_SALES d
        JOIN #IssueRows i ON i.CashDetailRowId=d.row_id
        WHERE ISNULL(d.CGST,0)+ISNULL(d.SGST,0)+ISNULL(d.IGST,0)+ISNULL(d.UGST,0)<>0
    ) THROW 51013, 'Final CS detail GST validation failed. All changes were rolled back.',1;

    COMMIT TRANSACTION;
    PRINT 'ALL VALIDATED CASH MEMO GST CORRECTIONS COMMITTED.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
