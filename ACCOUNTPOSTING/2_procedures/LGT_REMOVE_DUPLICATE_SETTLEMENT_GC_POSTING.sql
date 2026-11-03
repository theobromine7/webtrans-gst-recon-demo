/*
    REMOVE DUPLICATE SETTLEMENT / GC ACCOUNT POSTING

    SCOPE
      All duplicate Settlement / GC voucher groups from 2026-04-01 onward.
      This matches the supplied duplicate-data query and workbook.

    The script keeps one voucher and deletes only additional vouchers having the
    same object, voucher type, document number, exact remarks, debit total,
    credit total and voucher-detail row count.

    Keep rule:
      1. Prefer a sealed voucher.
      2. If sealing is equal, retain the lowest TBL_VMASTER.row_id.

    SAFETY
      @CommitChange=0 performs preview only and returns before any transaction.
      @CommitChange=1 creates permanent backup tables and then deletes
      TBL_REFERENCE -> TBL_VOUCHER_DETAIL -> TBL_VMASTER.
*/

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

DECLARE @CommitChange bit = 0;                 -- Keep 0 for first run.
DECLARE @FromDate date = '20260401';
DECLARE @SettlementDocNo varchar(100) = NULL;  -- NULL = all settlement documents.
DECLARE @GcNo varchar(100) = NULL;             -- NULL = all GC numbers.
DECLARE @DebitType int = 268435687;
DECLARE @CreditType int = 268435634;
DECLARE @Tolerance decimal(19,4) = 0.01;

DROP TABLE IF EXISTS #VoucherTotals;
DROP TABLE IF EXISTS #DuplicateMap;

/* Calculate comparable accounting totals for each settlement/GC voucher. */
SELECT
    vm.row_id AS VoucherRowId,
    vm._f_obj_id,
    vm._f_row_id,
    vm.vmaster2vouchertype,
    vm.doc_num,
    CONVERT(varchar(max),vm.vch_remarks) AS vch_remarks,
    vm.vch_date,
    ISNULL(vm.is_sealed,0) AS is_sealed,
    CONVERT(decimal(19,4),SUM(CASE WHEN vd.vch_amt_type2app_elm=@DebitType
                                  THEN ISNULL(vd.amount,0) ELSE 0 END)) AS DebitAmount,
    CONVERT(decimal(19,4),SUM(CASE WHEN vd.vch_amt_type2app_elm=@CreditType
                                  THEN ISNULL(vd.amount,0) ELSE 0 END)) AS CreditAmount,
    COUNT(vd.row_id) AS DetailRowCount
INTO #VoucherTotals
FROM dbo.TBL_VMASTER vm
INNER JOIN dbo.TBL_VOUCHER_DETAIL vd
    ON vd.voucherdetail2vmaster=vm.row_id
WHERE vm.vch_date>=@FromDate
  AND vm.vch_remarks LIKE '%Settlement Number:%GC No:%'
  AND (@SettlementDocNo IS NULL OR LTRIM(RTRIM(ISNULL(vm.doc_num,'')))=LTRIM(RTRIM(@SettlementDocNo)))
  AND (@GcNo IS NULL OR CONVERT(varchar(max),vm.vch_remarks) LIKE '%GC No:%'+@GcNo+'%')
GROUP BY
    vm.row_id,vm._f_obj_id,vm._f_row_id,vm.vmaster2vouchertype,
    vm.doc_num,CONVERT(varchar(max),vm.vch_remarks),vm.vch_date,vm.is_sealed;

/*
   Rank only accounting-equivalent vouchers. Different amount or detail-count
   vouchers are not treated as duplicates by this script.
*/
;WITH Ranked AS
(
    SELECT
        v.*,
        FIRST_VALUE(v.VoucherRowId) OVER
        (
            PARTITION BY
                ISNULL(v._f_obj_id,0),
                v.vmaster2vouchertype,
                ISNULL(v.doc_num,''),
                v.vch_remarks,
                v.DebitAmount,
                v.CreditAmount,
                v.DetailRowCount
            ORDER BY v.is_sealed DESC,v.VoucherRowId ASC
        ) AS KeepVoucherRowId,
        ROW_NUMBER() OVER
        (
            PARTITION BY
                ISNULL(v._f_obj_id,0),
                v.vmaster2vouchertype,
                ISNULL(v.doc_num,''),
                v.vch_remarks,
                v.DebitAmount,
                v.CreditAmount,
                v.DetailRowCount
            ORDER BY v.is_sealed DESC,v.VoucherRowId ASC
        ) AS DuplicateRank,
        COUNT(*) OVER
        (
            PARTITION BY
                ISNULL(v._f_obj_id,0),
                v.vmaster2vouchertype,
                ISNULL(v.doc_num,''),
                v.vch_remarks,
                v.DebitAmount,
                v.CreditAmount,
                v.DetailRowCount
        ) AS DuplicateCount
    FROM #VoucherTotals v
)
SELECT
    KeepVoucherRowId,
    VoucherRowId AS DeleteVoucherRowId,
    _f_obj_id,
    _f_row_id AS DeleteSourceRowId,
    vmaster2vouchertype,
    doc_num,
    vch_remarks,
    DebitAmount,
    CreditAmount,
    DetailRowCount,
    DuplicateCount
INTO #DuplicateMap
FROM Ranked
WHERE DuplicateCount>1
  AND DuplicateRank>1;

/* Complete preview: the first voucher is kept and the second/additional ones delete. */
SELECT
    m.KeepVoucherRowId,
    keep_vm._f_row_id AS KeepSourceRowId,
    keep_vm.series_id AS KeepVoucherNo,
    m.DeleteVoucherRowId,
    m.DeleteSourceRowId,
    delete_vm.series_id AS DeleteVoucherNo,
    m._f_obj_id,
    m.vmaster2vouchertype,
    vt.vt_name,
    m.doc_num,
    m.vch_remarks,
    m.DebitAmount,
    m.CreditAmount,
    m.DetailRowCount,
    m.DuplicateCount
FROM #DuplicateMap m
JOIN dbo.TBL_VMASTER keep_vm ON keep_vm.row_id=m.KeepVoucherRowId
JOIN dbo.TBL_VMASTER delete_vm ON delete_vm.row_id=m.DeleteVoucherRowId
LEFT JOIN dbo.TBL_VOUCHERTYPE vt ON vt.row_id=m.vmaster2vouchertype
ORDER BY m.doc_num,m.vch_remarks,m.DeleteVoucherRowId;

SELECT
    COUNT(*) AS VouchersToDelete,
    COUNT(DISTINCT KeepVoucherRowId) AS DuplicateGroupsAffected,
    SUM(DebitAmount) AS DebitAmountToDelete,
    SUM(CreditAmount) AS CreditAmountToDelete
FROM #DuplicateMap;

IF NOT EXISTS (SELECT 1 FROM #DuplicateMap)
BEGIN
    PRINT 'No accounting-equivalent duplicate voucher was found. Nothing was changed.';
    RETURN;
END;

IF EXISTS
(
    SELECT 1
    FROM #DuplicateMap
    WHERE ABS(ISNULL(DebitAmount,0)-ISNULL(CreditAmount,0))>@Tolerance
)
    THROW 52010,'At least one proposed duplicate voucher is unbalanced. Nothing was changed.',1;

IF @CommitChange=0
BEGIN
    PRINT 'PREVIEW ONLY: no transaction was started and no rows were changed.';
    RETURN;
END;

BEGIN TRY
    BEGIN TRANSACTION;

    /* Lock and revalidate every voucher selected by the preview. */
    SELECT vm.row_id
    FROM dbo.TBL_VMASTER vm WITH (UPDLOCK,HOLDLOCK)
    JOIN #DuplicateMap m
      ON vm.row_id IN (m.KeepVoucherRowId,m.DeleteVoucherRowId);

    IF EXISTS
    (
        SELECT 1
        FROM #DuplicateMap m
        LEFT JOIN dbo.TBL_VMASTER keep_vm ON keep_vm.row_id=m.KeepVoucherRowId
        LEFT JOIN dbo.TBL_VMASTER delete_vm ON delete_vm.row_id=m.DeleteVoucherRowId
        WHERE keep_vm.row_id IS NULL OR delete_vm.row_id IS NULL
    )
        THROW 52011,'Keep/delete voucher revalidation failed. Nothing was changed.',1;

    /* Do not overwrite an earlier committed cleanup backup. */
    IF OBJECT_ID(N'dbo.LGT_SETTLEMENT_DUP_20261003_MAP_BKP',N'U') IS NOT NULL
       OR OBJECT_ID(N'dbo.LGT_SETTLEMENT_DUP_20261003_VM_BKP',N'U') IS NOT NULL
       OR OBJECT_ID(N'dbo.LGT_SETTLEMENT_DUP_20261003_VD_BKP',N'U') IS NOT NULL
       OR OBJECT_ID(N'dbo.LGT_SETTLEMENT_DUP_20261003_REF_BKP',N'U') IS NOT NULL
        THROW 52012,'Duplicate-cleanup backup tables already exist. Nothing was changed.',1;

    /* Back up keep/delete mapping and every row that will be removed. */
    SELECT *
    INTO dbo.LGT_SETTLEMENT_DUP_20261003_MAP_BKP
    FROM #DuplicateMap;

    SELECT vm.*
    INTO dbo.LGT_SETTLEMENT_DUP_20261003_VM_BKP
    FROM dbo.TBL_VMASTER vm
    JOIN #DuplicateMap m ON m.DeleteVoucherRowId=vm.row_id;

    SELECT vd.*
    INTO dbo.LGT_SETTLEMENT_DUP_20261003_VD_BKP
    FROM dbo.TBL_VOUCHER_DETAIL vd
    JOIN #DuplicateMap m ON m.DeleteVoucherRowId=vd.voucherdetail2vmaster;

    SELECT rf.*
    INTO dbo.LGT_SETTLEMENT_DUP_20261003_REF_BKP
    FROM dbo.[TBL_REFERENCE ] rf
    JOIN dbo.TBL_VOUCHER_DETAIL vd ON vd.row_id=rf.ref_vch_no2voucherdetail
    JOIN #DuplicateMap m ON m.DeleteVoucherRowId=vd.voucherdetail2vmaster;

    /* Verify backup coverage before deleting anything. */
    IF EXISTS
    (
        SELECT 1
        FROM dbo.TBL_VMASTER vm
        JOIN #DuplicateMap m ON m.DeleteVoucherRowId=vm.row_id
        LEFT JOIN dbo.LGT_SETTLEMENT_DUP_20261003_VM_BKP b ON b.row_id=vm.row_id
        WHERE b.row_id IS NULL
    ) THROW 52013,'VMaster backup verification failed. Nothing was deleted.',1;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.TBL_VOUCHER_DETAIL vd
        JOIN #DuplicateMap m ON m.DeleteVoucherRowId=vd.voucherdetail2vmaster
        LEFT JOIN dbo.LGT_SETTLEMENT_DUP_20261003_VD_BKP b ON b.row_id=vd.row_id
        WHERE b.row_id IS NULL
    ) THROW 52014,'Voucher-detail backup verification failed. Nothing was deleted.',1;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.[TBL_REFERENCE ] rf
        JOIN dbo.TBL_VOUCHER_DETAIL vd ON vd.row_id=rf.ref_vch_no2voucherdetail
        JOIN #DuplicateMap m ON m.DeleteVoucherRowId=vd.voucherdetail2vmaster
        LEFT JOIN dbo.LGT_SETTLEMENT_DUP_20261003_REF_BKP b ON b.row_id=rf.row_id
        WHERE b.row_id IS NULL
    ) THROW 52015,'Reference backup verification failed. Nothing was deleted.',1;

    EXEC sys.sp_set_session_context @key=N'lgt_allow_sealed_edit',@value=1;

    DELETE rf
    FROM dbo.[TBL_REFERENCE ] rf
    JOIN dbo.TBL_VOUCHER_DETAIL vd ON vd.row_id=rf.ref_vch_no2voucherdetail
    JOIN #DuplicateMap m ON m.DeleteVoucherRowId=vd.voucherdetail2vmaster;
    SELECT @@ROWCOUNT AS DeletedReferenceRows;

    DELETE vd
    FROM dbo.TBL_VOUCHER_DETAIL vd
    JOIN #DuplicateMap m ON m.DeleteVoucherRowId=vd.voucherdetail2vmaster;
    SELECT @@ROWCOUNT AS DeletedVoucherDetailRows;

    DELETE vm
    FROM dbo.TBL_VMASTER vm
    JOIN #DuplicateMap m ON m.DeleteVoucherRowId=vm.row_id;
    SELECT @@ROWCOUNT AS DeletedVoucherMasterRows;

    EXEC sys.sp_set_session_context @key=N'lgt_allow_sealed_edit',@value=NULL;

    IF EXISTS
    (
        SELECT 1
        FROM #DuplicateMap m
        JOIN dbo.TBL_VMASTER vm ON vm.row_id=m.DeleteVoucherRowId
    ) THROW 52016,'Delete verification failed. All changes were rolled back.',1;

    IF EXISTS
    (
        SELECT 1
        FROM #DuplicateMap m
        LEFT JOIN dbo.TBL_VMASTER vm ON vm.row_id=m.KeepVoucherRowId
        WHERE vm.row_id IS NULL
    ) THROW 52017,'Kept voucher verification failed. All changes were rolled back.',1;

    COMMIT TRANSACTION;
    PRINT 'Duplicate voucher cleanup committed. One validated voucher was retained per group.';
END TRY
BEGIN CATCH
    EXEC sys.sp_set_session_context @key=N'lgt_allow_sealed_edit',@value=NULL;
    IF @@TRANCOUNT>0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
