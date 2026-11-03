SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @LhsObjectId int = 46;

IF OBJECT_ID(N'dbo.LGT_BKP_LHS_RECEIPTS_HEAD', N'U') IS NULL
    THROW 51100, 'LHS receipt header backup table is missing.', 1;
IF OBJECT_ID(N'dbo.LGT_BKP_LHS_RECEIPT_DET', N'U') IS NULL
    THROW 51100, 'LHS receipt detail backup table is missing.', 1;

DROP TABLE IF EXISTS #RollbackBillHead;

SELECT DISTINCT b.row_id
INTO #RollbackBillHead
FROM dbo.TBL_BILL_RECEIPTS AS b
INNER JOIN dbo.LGT_BKP_LHS_RECEIPTS_HEAD AS bk
    ON bk._f_obj_id = b._f_obj_id
   AND bk._f_row_id = b._f_row_id
   AND bk.bill_number = b.bill_number
   AND ABS(ISNULL(bk.total_inv_rec_amt, 0) - ISNULL(b.total_inv_rec_amt, 0)) < 0.01
WHERE bk._f_obj_id = @LhsObjectId;

IF (SELECT COUNT(*) FROM #RollbackBillHead) <> 91
    THROW 51101, 'Rollback blocked: expected exactly 91 migrated bill receipt headers.', 1;

IF EXISTS
(
    SELECT 1
    FROM dbo.LGT_BKP_LHS_RECEIPTS_HEAD AS bk
    WHERE bk._f_obj_id = @LhsObjectId
      AND EXISTS (SELECT 1 FROM dbo.TBL_RECEIPTS_HEAD AS h WHERE h.row_id = bk.row_id)
)
    THROW 51102, 'Rollback blocked: at least one legacy header row_id already exists.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    DELETE d
    FROM dbo.TBL_BILL_CHALLANS_DET AS d
    INNER JOIN #RollbackBillHead AS h
        ON h.row_id = d.bill_chal_det2bill_receipt;

    DECLARE @DeletedBillDetails int = @@ROWCOUNT;

    DELETE b
    FROM dbo.TBL_BILL_RECEIPTS AS b
    INNER JOIN #RollbackBillHead AS h
        ON h.row_id = b.row_id;

    DECLARE @DeletedBillHeads int = @@ROWCOUNT;

    IF @DeletedBillHeads <> 91 OR @DeletedBillDetails <> 91
        THROW 51103, 'Rollback blocked: migrated header/detail delete count is not 91.', 1;

    DECLARE @HeadColumns nvarchar(max);
    DECLARE @DetailColumns nvarchar(max);
    DECLARE @Sql nvarchar(max);

    SELECT @HeadColumns = STRING_AGG(CONVERT(nvarchar(max), QUOTENAME(c.name)), ',')
                              WITHIN GROUP (ORDER BY c.column_id)
    FROM sys.columns AS c
    WHERE c.object_id = OBJECT_ID(N'dbo.TBL_RECEIPTS_HEAD');

    SELECT @DetailColumns = STRING_AGG(CONVERT(nvarchar(max), QUOTENAME(c.name)), ',')
                                WITHIN GROUP (ORDER BY c.column_id)
    FROM sys.columns AS c
    WHERE c.object_id = OBJECT_ID(N'dbo.TBL_RECEIPT_DET');

    SET @Sql = N'INSERT INTO dbo.TBL_RECEIPTS_HEAD (' + @HeadColumns + N')
                 SELECT ' + @HeadColumns + N'
                 FROM dbo.LGT_BKP_LHS_RECEIPTS_HEAD
                 WHERE _f_obj_id = @ObjId;';
    EXEC sys.sp_executesql @Sql, N'@ObjId int', @ObjId = @LhsObjectId;

    IF @@ROWCOUNT <> 91
        THROW 51104, 'Rollback blocked: legacy header restore count is not 91.', 1;

    SET @Sql = N'INSERT INTO dbo.TBL_RECEIPT_DET (' + @DetailColumns + N')
                 SELECT d.' + REPLACE(@DetailColumns, N',', N',d.') + N'
                 FROM dbo.LGT_BKP_LHS_RECEIPT_DET AS d
                 INNER JOIN dbo.LGT_BKP_LHS_RECEIPTS_HEAD AS h
                     ON h.row_id = d.recdet2rec_head
                 WHERE h._f_obj_id = @ObjId;';
    EXEC sys.sp_executesql @Sql, N'@ObjId int', @ObjId = @LhsObjectId;

    IF @@ROWCOUNT <> 91
        THROW 51105, 'Rollback blocked: legacy detail restore count is not 91.', 1;

    IF (SELECT COUNT(*) FROM dbo.TBL_RECEIPTS_HEAD WHERE _f_obj_id = @LhsObjectId) <> 91
        THROW 51106, 'Rollback validation failed for restored legacy headers.', 1;

    IF (SELECT COUNT(*)
        FROM dbo.TBL_RECEIPT_DET AS d
        INNER JOIN dbo.TBL_RECEIPTS_HEAD AS h ON h.row_id = d.recdet2rec_head
        WHERE h._f_obj_id = @LhsObjectId) <> 91
        THROW 51107, 'Rollback validation failed for restored legacy details.', 1;

    COMMIT TRANSACTION;

    SELECT @DeletedBillHeads AS deleted_bill_headers,
           @DeletedBillDetails AS deleted_bill_details,
           91 AS restored_legacy_headers,
           91 AS restored_legacy_details,
           'ROLLBACK COMPLETED' AS result;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
