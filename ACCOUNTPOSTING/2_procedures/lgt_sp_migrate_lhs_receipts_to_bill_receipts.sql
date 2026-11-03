/*
    One-time LHS receipt migration
    Source : dbo.TBL_RECEIPTS_HEAD / dbo.TBL_RECEIPT_DET
    Target : dbo.TBL_BILL_RECEIPTS / dbo.TBL_BILL_CHALLANS_DET

    Safety:
      @CommitChange = 0 : preview only (default)
      @CommitChange = 1 : back up and migrate eligible rows
      @DeleteLegacy = 0 : retain legacy rows (default)
      @DeleteLegacy = 1 : delete migrated legacy detail/header rows after validation
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @CommitChange bit = 0;
DECLARE @DeleteLegacy bit = 0;
DECLARE @LhsObjectId int = 46;
DECLARE @FromDate date = '20261006'; -- yesterday to migrate
DECLARE @ToDate date = '20261007';   -- exclusive

IF OBJECT_ID(N'dbo.TBL_RECEIPTS_HEAD', N'U') IS NULL
    THROW 51000, 'dbo.TBL_RECEIPTS_HEAD does not exist.', 1;
IF OBJECT_ID(N'dbo.TBL_RECEIPT_DET', N'U') IS NULL
    THROW 51000, 'dbo.TBL_RECEIPT_DET does not exist.', 1;
IF OBJECT_ID(N'dbo.TBL_BILL_RECEIPTS', N'U') IS NULL
    THROW 51000, 'dbo.TBL_BILL_RECEIPTS does not exist.', 1;
IF OBJECT_ID(N'dbo.TBL_BILL_CHALLANS_DET', N'U') IS NULL
    THROW 51000, 'dbo.TBL_BILL_CHALLANS_DET does not exist.', 1;
IF OBJECT_ID(N'dbo.seq_bill_receipts', N'SO') IS NULL
    THROW 51000, 'dbo.seq_bill_receipts does not exist.', 1;
IF OBJECT_ID(N'dbo.seq_bill_challans_det', N'SO') IS NULL
    THROW 51000, 'dbo.seq_bill_challans_det does not exist.', 1;

DROP TABLE IF EXISTS #EligibleHead;
DROP TABLE IF EXISTS #EligibleDetail;
DROP TABLE IF EXISTS #HeadMap;
DROP TABLE IF EXISTS #DetailMap;

SELECT h.*
INTO #EligibleHead
FROM dbo.TBL_RECEIPTS_HEAD AS h
WHERE h._f_obj_id = @LhsObjectId
  AND ISNULL(h._f_row_id, 0) <> 0
  AND h.billdate >= @FromDate
  AND h.billdate < @ToDate
  AND NOT EXISTS
      (
          SELECT 1
          FROM dbo.TBL_BILL_RECEIPTS AS b
          WHERE b.bill_number = h.bill_number
      );

SELECT d.*
INTO #EligibleDetail
FROM dbo.TBL_RECEIPT_DET AS d
INNER JOIN #EligibleHead AS h
    ON h.row_id = d.recdet2rec_head;

IF EXISTS
(
    SELECT 1
    FROM #EligibleHead AS h
    WHERE NOT EXISTS
          (
              SELECT 1
              FROM #EligibleDetail AS d
              WHERE d.recdet2rec_head = h.row_id
          )
)
    THROW 51001, 'Migration blocked: at least one eligible legacy header has no detail row.', 1;

IF EXISTS
(
    SELECT 1
    FROM #EligibleDetail AS d
    LEFT JOIN dbo.tbl_challen_head AS c
        ON c.row_id = d.recdet2chalen_head
    WHERE d.recdet2chalen_head IS NULL OR c.row_id IS NULL
)
    THROW 51002, 'Migration blocked: at least one legacy detail has an invalid purchase challan link.', 1;

IF EXISTS
(
    SELECT h.bill_number
    FROM #EligibleHead AS h
    GROUP BY h.bill_number
    HAVING COUNT(*) > 1
)
    THROW 51003, 'Migration blocked: duplicate legacy bill_number found.', 1;

SELECT
    h.row_id AS legacy_receipt_head_id,
    CAST(NULL AS int) AS bill_receipt_id
INTO #HeadMap
FROM #EligibleHead AS h;

SELECT
    d.row_id AS legacy_receipt_detail_id,
    CAST(NULL AS int) AS bill_challan_detail_id
INTO #DetailMap
FROM #EligibleDetail AS d;

SELECT
    h.row_id AS legacy_receipt_head_id,
    hm.bill_receipt_id,
    h.bill_number,
    h._f_obj_id,
    h._f_row_id,
    h.billdate,
    h.bill_for2bus_cust,
    h.total_inv_rec_amt,
    COUNT(d.row_id) AS detail_count,
    SUM(ISNULL(d.amount, 0)) AS detail_amount
FROM #EligibleHead AS h
INNER JOIN #HeadMap AS hm
    ON hm.legacy_receipt_head_id = h.row_id
LEFT JOIN #EligibleDetail AS d
    ON d.recdet2rec_head = h.row_id
GROUP BY h.row_id, hm.bill_receipt_id, h.bill_number, h._f_obj_id,
         h._f_row_id, h.billdate, h.bill_for2bus_cust, h.total_inv_rec_amt
ORDER BY h._f_row_id, h.row_id;

IF @CommitChange = 0
BEGIN
    SELECT
        COUNT(*) AS headers_ready,
        (SELECT COUNT(*) FROM #EligibleDetail) AS details_ready,
        SUM(ISNULL(total_inv_rec_amt, 0)) AS header_amount_ready,
        CAST('PREVIEW ONLY - no rows changed' AS varchar(100)) AS result
    FROM #EligibleHead;
    RETURN;
END;

BEGIN TRY
    BEGIN TRANSACTION;

    DELETE FROM #HeadMap;
    INSERT INTO #HeadMap (legacy_receipt_head_id, bill_receipt_id)
    SELECT
        h.row_id,
        NEXT VALUE FOR dbo.seq_bill_receipts
    FROM #EligibleHead AS h;

    DELETE FROM #DetailMap;
    INSERT INTO #DetailMap (legacy_receipt_detail_id, bill_challan_detail_id)
    SELECT
        d.row_id,
        NEXT VALUE FOR dbo.seq_bill_challans_det
    FROM #EligibleDetail AS d;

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
    FROM #EligibleHead AS h
    WHERE NOT EXISTS
          (
              SELECT 1
              FROM dbo.LGT_BKP_LHS_RECEIPTS_HEAD AS b
              WHERE b.row_id = h.row_id
          );

    INSERT INTO dbo.LGT_BKP_LHS_RECEIPT_DET
    SELECT d.*, SYSDATETIME()
    FROM #EligibleDetail AS d
    WHERE NOT EXISTS
          (
              SELECT 1
              FROM dbo.LGT_BKP_LHS_RECEIPT_DET AS b
              WHERE b.row_id = d.row_id
          );

    INSERT INTO dbo.TBL_BILL_RECEIPTS
    (
        row_id, billdate, receipt_type, chq_dt, chq_no, chq_bank,
        bill_number, [status], reserv1, reserv3, reserv4,
        receipt_type2app_elm, bill_for2bus_cust, bill_type2app_elm,
        bill_createdfor2bus_acc, bill_createdfor2bus_dept,
        bill_createdby2user, trans_against, trans_nature,
        total_inv_rec_amt, total_inv_est_amt, note, chq_bank2ledgers,
        is_edit, bill_recfor2branch, _f_row_id, _f_obj_id,
        deposit_slip, slip_date, payment_advise, payment_date, trans_no,
        pos_id, chqamount, bill_remarks, bankchrgamt, entry_date, isFinal,
        OnAccount, OnAccountAmt, on_account_settled_amount, createdDate,
        updatedDate, createdBy, updatedBy, createdIp, updatedIp,
        createdBranch, updatedBranch, doc_approval_status2app_elm,
        IFSC_code, adv_type2app_list, uploadimg_cnt, attachment_id,
        not_allow, net_pay, assignee_person2user, is_posting_dn,
        is_super_biling, cancel_user, cancel_date
    )
    SELECT
        hm.bill_receipt_id, h.billdate, 'REC', h.chq_dt, h.chq_no, h.chq_bank,
        h.bill_number, h.[status], h.reserv1, h.reserv3, h.reserv4,
        h.receipt_type2app_elm, h.bill_for2bus_cust, h.bill_type2app_elm,
        h.bill_createdfor2bus_acc, h.bill_createdfor2bus_dept,
        h.bill_createdby2user, h.trans_against, h.trans_nature,
        h.total_inv_rec_amt, h.total_inv_est_amt, h.note, h.chq_bank2ledgers,
        h.is_edit, h.bill_recfor2branch, h._f_row_id, h._f_obj_id,
        h.deposit_slip, h.slip_date, h.payment_advise, h.payment_date, h.trans_no,
        h.pos_id, h.chqamount, h.bill_remarks, h.bankchrgamt, h.entry_date, h.isFinal,
        h.OnAccount, h.OnAccountAmt, h.on_account_settled_amount, h.createdDate,
        h.updatedDate, h.createdBy, h.updatedBy, h.createdIp, h.updatedIp,
        h.createdBranch, h.updatedBranch, h.doc_approval_status2app_elm,
        h.IFSC_code, h.adv_type2app_list, h.uploadimg_cnt, h.attachment_id,
        h.not_allow, h.net_pay, h.assignee_person2user, h.is_posting_dn,
        h.is_super_biling, h.cancel_user, h.cancel_date
    FROM #EligibleHead AS h
    INNER JOIN #HeadMap AS hm
        ON hm.legacy_receipt_head_id = h.row_id;

    INSERT INTO dbo.TBL_BILL_CHALLANS_DET
    (
        row_id, amount, bill_chal_det2bill_receipt, bill_chal2challan,
        balance, tds, excess_amt, recd_amt, bill_rec2trip_head,
        bill_rec2trip_close, pay_type2app_elm, deduction,
        _f_row_id, _f_obj_id, f_obj_id, deduction_reason,
        is_payment, amt_for_pstng_det, row_id_onAcc_setl_amt,
        Setled_amt_onAcc_setl_amt, cr_balance, dr_payed
    )
    SELECT
        dm.bill_challan_detail_id, d.amount, hm.bill_receipt_id,
        d.recdet2chalen_head, d.balance, d.tds, d.excess_amt, d.recd_amt,
        d.bill_rec2trip_head, d.bill_rec2trip_close, d.pay_type2app_elm,
        d.deduction, d._f_row_id, d._f_obj_id, d.f_obj_id,
        d.deduction_reason, d.is_payment, d.amt_for_pstng_det,
        d.row_id_onAcc_setl_amt, d.Setled_amt_onAcc_setl_amt,
        d.cr_balance, d.dr_payed
    FROM #EligibleDetail AS d
    INNER JOIN #DetailMap AS dm
        ON dm.legacy_receipt_detail_id = d.row_id
    INNER JOIN #HeadMap AS hm
        ON hm.legacy_receipt_head_id = d.recdet2rec_head;

    IF (SELECT COUNT(*) FROM dbo.TBL_BILL_RECEIPTS AS b
        INNER JOIN #HeadMap AS hm ON hm.bill_receipt_id = b.row_id)
       <> (SELECT COUNT(*) FROM #EligibleHead)
        THROW 51004, 'Migration validation failed for bill receipt headers.', 1;

    IF (SELECT COUNT(*) FROM dbo.TBL_BILL_CHALLANS_DET AS d
        INNER JOIN #DetailMap AS dm ON dm.bill_challan_detail_id = d.row_id)
       <> (SELECT COUNT(*) FROM #EligibleDetail)
        THROW 51005, 'Migration validation failed for bill challan details.', 1;

    IF @DeleteLegacy = 1
    BEGIN
        DELETE d
        FROM dbo.TBL_RECEIPT_DET AS d
        INNER JOIN #EligibleDetail AS e
            ON e.row_id = d.row_id;

        DELETE h
        FROM dbo.TBL_RECEIPTS_HEAD AS h
        INNER JOIN #EligibleHead AS e
            ON e.row_id = h.row_id;
    END;

    COMMIT TRANSACTION;

    SELECT
        (SELECT COUNT(*) FROM #EligibleHead) AS migrated_headers,
        (SELECT COUNT(*) FROM #EligibleDetail) AS migrated_details,
        @DeleteLegacy AS legacy_rows_deleted,
        CAST('MIGRATION COMPLETED' AS varchar(100)) AS result;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
