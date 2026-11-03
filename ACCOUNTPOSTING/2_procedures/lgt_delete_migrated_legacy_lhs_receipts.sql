/* Delete only successfully migrated legacy LHS receipt rows. */
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @CommitDelete bit = 0;  -- 0 = preview, 1 = delete
DECLARE @LhsObjectId int = 46;

DROP TABLE IF EXISTS #DeleteHead;
DROP TABLE IF EXISTS #DeleteDetail;

SELECT h.row_id
INTO #DeleteHead
FROM dbo.TBL_RECEIPTS_HEAD AS h
INNER JOIN dbo.TBL_BILL_RECEIPTS AS b
    ON b._f_obj_id = h._f_obj_id
   AND b._f_row_id = h._f_row_id
   AND b.bill_number = h.bill_number
   AND ABS(ISNULL(b.total_inv_rec_amt, 0) - ISNULL(h.total_inv_rec_amt, 0)) < 0.01
   AND ABS(ISNULL(b.total_inv_est_amt, 0) - ISNULL(h.total_inv_est_amt, 0)) < 0.01
WHERE h._f_obj_id = @LhsObjectId
  AND ISNULL(h._f_row_id, 0) <> 0
  AND NOT EXISTS
      (
          SELECT 1
          FROM dbo.TBL_RECEIPT_DET AS ld
          WHERE ld.recdet2rec_head = h.row_id
            AND NOT EXISTS
                (
                    SELECT 1
                    FROM dbo.TBL_BILL_CHALLANS_DET AS bd
                    WHERE bd.bill_chal_det2bill_receipt = b.row_id
                      AND ISNULL(bd.bill_chal2challan, 0) = ISNULL(ld.recdet2chalen_head, 0)
                      AND ABS(ISNULL(bd.amount, 0) - ISNULL(ld.amount, 0)) < 0.01
                      AND ABS(ISNULL(bd.recd_amt, 0) - ISNULL(ld.recd_amt, 0)) < 0.01
                )
      )
  AND
      (
          SELECT COUNT(*)
          FROM dbo.TBL_RECEIPT_DET AS ld
          WHERE ld.recdet2rec_head = h.row_id
      ) =
      (
          SELECT COUNT(*)
          FROM dbo.TBL_BILL_CHALLANS_DET AS bd
          WHERE bd.bill_chal_det2bill_receipt = b.row_id
      );

SELECT d.row_id
INTO #DeleteDetail
FROM dbo.TBL_RECEIPT_DET AS d
INNER JOIN #DeleteHead AS h
    ON h.row_id = d.recdet2rec_head;

SELECT
    h.row_id AS legacy_receipt_head_id,
    h.bill_number,
    h._f_obj_id,
    h._f_row_id,
    h.total_inv_rec_amt,
    b.row_id AS migrated_bill_receipt_id,
    COUNT(d.row_id) AS legacy_detail_count
FROM dbo.TBL_RECEIPTS_HEAD AS h
INNER JOIN #DeleteHead AS x
    ON x.row_id = h.row_id
INNER JOIN dbo.TBL_BILL_RECEIPTS AS b
    ON b._f_obj_id = h._f_obj_id
   AND b._f_row_id = h._f_row_id
   AND b.bill_number = h.bill_number
LEFT JOIN dbo.TBL_RECEIPT_DET AS d
    ON d.recdet2rec_head = h.row_id
GROUP BY h.row_id, h.bill_number, h._f_obj_id, h._f_row_id,
         h.total_inv_rec_amt, b.row_id
ORDER BY h.row_id;

SELECT
    (SELECT COUNT(*) FROM #DeleteHead) AS legacy_headers_ready_to_delete,
    (SELECT COUNT(*) FROM #DeleteDetail) AS legacy_details_ready_to_delete,
    (SELECT COUNT(*) FROM dbo.TBL_RECEIPTS_HEAD WHERE _f_obj_id = @LhsObjectId)
        AS total_legacy_lhs_headers;

IF @CommitDelete = 0
BEGIN
    PRINT 'PREVIEW ONLY. Set @CommitDelete = 1 after checking the counts.';
    RETURN;
END;

IF NOT EXISTS (SELECT 1 FROM #DeleteHead)
    THROW 51020, 'No fully migrated legacy LHS receipt rows qualify for deletion.', 1;

BEGIN TRY
    BEGIN TRANSACTION;

    IF OBJECT_ID(N'dbo.LGT_BKP_LHS_RECEIPTS_HEAD', N'U') IS NULL
    BEGIN
        EXEC sys.sp_executesql N'
            SELECT TOP (0)
                   h.*,
                   CAST(NULL AS datetime2) AS migration_backup_date
            INTO dbo.LGT_BKP_LHS_RECEIPTS_HEAD
            FROM dbo.TBL_RECEIPTS_HEAD AS h;';
    END;

    IF OBJECT_ID(N'dbo.LGT_BKP_LHS_RECEIPT_DET', N'U') IS NULL
    BEGIN
        EXEC sys.sp_executesql N'
            SELECT TOP (0)
                   d.*,
                   CAST(NULL AS datetime2) AS migration_backup_date
            INTO dbo.LGT_BKP_LHS_RECEIPT_DET
            FROM dbo.TBL_RECEIPT_DET AS d;';
    END;

    INSERT INTO dbo.LGT_BKP_LHS_RECEIPTS_HEAD
    SELECT h.*, SYSDATETIME()
    FROM dbo.TBL_RECEIPTS_HEAD AS h
    INNER JOIN #DeleteHead AS x
        ON x.row_id = h.row_id
    WHERE NOT EXISTS
          (
              SELECT 1
              FROM dbo.LGT_BKP_LHS_RECEIPTS_HEAD AS bk
              WHERE bk.row_id = h.row_id
          );

    INSERT INTO dbo.LGT_BKP_LHS_RECEIPT_DET
    SELECT d.*, SYSDATETIME()
    FROM dbo.TBL_RECEIPT_DET AS d
    INNER JOIN #DeleteDetail AS x
        ON x.row_id = d.row_id
    WHERE NOT EXISTS
          (
              SELECT 1
              FROM dbo.LGT_BKP_LHS_RECEIPT_DET AS bk
              WHERE bk.row_id = d.row_id
          );

    IF EXISTS
    (
        SELECT 1
        FROM #DeleteHead AS x
        WHERE NOT EXISTS
              (
                  SELECT 1
                  FROM dbo.LGT_BKP_LHS_RECEIPTS_HEAD AS bk
                  WHERE bk.row_id = x.row_id
              )
    )
        THROW 51021, 'Backup validation failed for legacy receipt headers.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM #DeleteDetail AS x
        WHERE NOT EXISTS
              (
                  SELECT 1
                  FROM dbo.LGT_BKP_LHS_RECEIPT_DET AS bk
                  WHERE bk.row_id = x.row_id
              )
    )
        THROW 51022, 'Backup validation failed for legacy receipt details.', 1;

    DECLARE @ExpectedDetails int = (SELECT COUNT(*) FROM #DeleteDetail);
    DECLARE @ExpectedHeads int = (SELECT COUNT(*) FROM #DeleteHead);
    DECLARE @DeletedDetails int;
    DECLARE @DeletedHeads int;

    DELETE d
    FROM dbo.TBL_RECEIPT_DET AS d
    INNER JOIN #DeleteDetail AS x
        ON x.row_id = d.row_id;

    SET @DeletedDetails = @@ROWCOUNT;

    DELETE h
    FROM dbo.TBL_RECEIPTS_HEAD AS h
    INNER JOIN #DeleteHead AS x
        ON x.row_id = h.row_id;

    SET @DeletedHeads = @@ROWCOUNT;

    IF @DeletedDetails <> @ExpectedDetails OR @DeletedHeads <> @ExpectedHeads
        THROW 51023, 'Deleted row count did not match the validated row count.', 1;

    COMMIT TRANSACTION;

    SELECT
        @DeletedHeads AS deleted_legacy_headers,
        @DeletedDetails AS deleted_legacy_details,
        CAST('DELETE COMPLETED; migrated bill records were retained.' AS varchar(100)) AS result;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
