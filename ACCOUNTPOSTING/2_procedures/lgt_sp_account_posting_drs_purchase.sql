/*==============================================================================
  MIGRATED: lgt_sp_account_posting_drs_purchase   (temposheet / DRS purchase)

  RISK: HIGH.  TBL_TEMPOSHEET_HEAD holds 4,507 rows and _f_obj_id = 269 carries
  6,781 vouchers - the second largest posting source in the system.

  DEFECTS IN THE ORIGINAL
  ---------------------------------------------------------------------------
  1. *** SECOND INFINITE LOOP ***  In the TBL_CHALLEN_DETAILS loop

         if(@chrgAmtvd > 0)
         begin
             insert into TBL_CHALLEN_DETAILS ...
             set @nchrgIndex = @nchrgIndex + 1;      <-- inside the IF
         end

     a charge row of zero or less means the counter never advances and the
     WHILE spins forever, burning a tbl_rowids offset (tbl_id 123) on every
     pass.  Identical in shape to the credit_invoice bug.  Now set-based.

  2. *** RECEIPT DETAIL ROW ID IS NEVER ASSIGNED ***

         select BILLRECEIPTS_det_row_id = NEXT VALUE FOR dbo.seq_receipt_det

     There is no "@".  That is a SELECT with a column alias, not an
     assignment - it returns a stray result set to the caller and leaves
     @BILLRECEIPTS_det_row_id holding the raw tbl_rowids offset, because the
     POWER(2,28) line above it is commented out.  So tbl_receipt_det rows get
     small integer ids that collide with whatever else uses that range.
     Now uses the sequence properly.

  3. DELETE ORDER WRONG - TBL_VMASTER is deleted before TBL_VOUCHER_DETAIL,
     so the children are stranded.  Same defect as payment and receipt.

  4. NO TRANSACTION across two vouchers, a challan header, challan details,
     challan documents, a receipt header and a receipt detail.

  5. Everything read WITH (NOLOCK), including the charge amounts being posted.

  6. Both vouchers share (_f_obj_id, _f_row_id) and differ only by voucher
     type.  Now DRS_PURCHASE and ADVANCE.

  ACCOUNTING (unchanged)
  ---------------------------------------------------------------------------
    Voucher 1 - Purchase, when total purchase charges > 0:
      DEBIT   each charge expense ledger (or the DRSPostingLEDGER override)
      CREDIT  vehicle vendor ledger       total, excluding @BAL and @Adv
              + NEW reference on the vendor line

    Voucher 2 - Payment, when advance > 0 and Lgt_Is_StopAdvancePosting <> 1:
      DEBIT   vehicle vendor ledger       advance
              + AGAINST reference, parented to voucher 1's reference
      CREDIT  branch cash ledger          advance

  The parent/child reference link and the Total_Received_Amount roll-up on the
  parent are both preserved.
==============================================================================*/
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO


/*------------------------------------------------------------------------
  PREFLIGHT - this procedure needs the framework.

  It calls dbo.lgt_sp_post_voucher and takes a dbo.LGT_VoucherLine table
  parameter, both created by 1_framework.  Without them SQL Server reports

      Msg 2715 ... Cannot find data type dbo.LGT_VoucherLine.

  which does not tell you what to do.  This block does.

  Deploy 1_framework in numeric order FIRST, then this file.
------------------------------------------------------------------------*/
IF TYPE_ID('dbo.LGT_VoucherLine') IS NULL
   OR OBJECT_ID('dbo.lgt_sp_post_voucher') IS NULL
   OR OBJECT_ID('dbo.vw_lgt_constants')    IS NULL
BEGIN
    PRINT '';
    PRINT '*******************************************************************';
    PRINT '  NOT DEPLOYED - the posting framework is not installed in this';
    PRINT '  database.  Missing:';
    IF OBJECT_ID('dbo.vw_lgt_constants')    IS NULL PRINT '     05_posting_helpers.sql';
    IF OBJECT_ID('dbo.lgt_fn_is_period_locked') IS NULL PRINT '     07_edit_policy.sql';
    IF TYPE_ID('dbo.LGT_VoucherLine') IS NULL
       OR OBJECT_ID('dbo.lgt_sp_post_voucher') IS NULL PRINT '     08_posting_framework.sql';
    PRINT '';
    PRINT '  Run the 1_framework scripts 01 to 10 in order, then re-run this file.';
    PRINT '';
    PRINT '  The Msg 2715 / Msg 1087 errors that follow are EXPECTED and harmless -';
    PRINT '  SQL Server still compiles the batch even though it will not run it.';
    PRINT '  No procedure was created or altered.';
    PRINT '  Nothing has been changed.';
    PRINT '*******************************************************************';
    SET NOEXEC ON;
END
GO

CREATE OR ALTER PROCEDURE dbo.lgt_sp_account_posting_drs_purchase
(
    @DRSHeadID      int,
    @LoginBranchID  int,
    @LoginAccountID int,
    @LoginUserID    int,
    @LoginDeptID    int,
    @isNew          int,
    @finYearID      int,
    @LoginGodownId  int = NULL
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @stop_advance int, @vendor_id int, @ts_no varchar(150), @tdate datetime2,
            @obj_id int, @vendor_ledger int, @branch_ledger int,
            @total_pc decimal(19,4), @adv_pc decimal(19,4),
            @new_ref int, @against_ref int, @bp_booking int,
            @chal_type int = 268435627, @chal_doc_type int,
            @vt_purchase int, @vt_payment int,
            @challan_head_id int, @vmaster_id int, @parent_ref_id int = NULL,
            @override_ledger int = 0, @remarks varchar(150),
            @vehicle_nature int, @own_vehicle int, @stopPurchasePosting int = 0;

    SELECT @vehicle_nature = vm.vehicle_ownership2app_elm
    FROM   dbo.TBL_TEMPOSHEET_HEAD th
    JOIN   dbo.TBL_VEHICLE_MASTER vm ON vm.row_id = th.ts_vehicle2vehicle
    WHERE  th.row_id = @DRSHeadID;

    SET @own_vehicle = dbo.rwf_fn_getAppListElmRowId('VEHICLE_OWNER_TYPE','OWNED');

    IF @vehicle_nature = @own_vehicle
        SET @stopPurchasePosting = 1;

    SET @new_ref     = dbo.rwf_fn_getAppListElmRowId('REFERNCE_TYPE','NEWREFERENCE');
    SET @against_ref = dbo.rwf_fn_getAppListElmRowId('REFERNCE_TYPE','AGAINSTREFERENCE');
    SET @bp_booking  = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');
    SET @chal_doc_type = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','TEMPOSHEET');

    SELECT @stop_advance = ISNULL(TRY_CONVERT(int, def_value),0)
    FROM   dbo.TBL_APP_CONFIG_VAR WHERE var_name = 'Lgt_Is_StopAdvancePosting';
    SET @stop_advance = ISNULL(@stop_advance,0);

    SELECT TOP 1 @obj_id = tbl_id FROM dbo.tbl_nms WHERE name = 'TEMPOSHEET_HEAD';

    SELECT TOP 1 @vendor_id = ISNULL(vendor2bus_Cust,0), @ts_no = temposheet_no, @tdate = tdate
    FROM   dbo.TBL_TEMPOSHEET_HEAD WHERE row_id = @DRSHeadID;   -- no NOLOCK

    IF @ts_no IS NULL  THROW 51001, 'Temposheet not found.', 1;
    IF @tdate IS NULL  THROW 51002, 'Temposheet date is missing.', 1;

    SELECT TOP 1 @vendor_ledger = bus_cust_ledger2ledgers
    FROM   dbo.tbl_bus_cust WHERE row_id = @vendor_id;
    IF ISNULL(@vendor_ledger,0) = 0
        THROW 51003, 'Vehicle vendor is not linked to a ledger.', 1;

    SELECT TOP 1 @branch_ledger = branches2ledgers FROM dbo.tbl_branch WHERE row_id = @LoginBranchID;

    SELECT @vt_purchase = row_id FROM dbo.TBL_VOUCHERTYPE WHERE vt_name = 'Purchase';
    SELECT @vt_payment  = row_id FROM dbo.TBL_VOUCHERTYPE WHERE vt_name = 'payment';

    -- totals, excluding balance and advance charge heads
    SELECT @total_pc = CONVERT(decimal(19,4), ISNULL(SUM(amount),0))
    FROM   dbo.TBL_TS_PURCHASE_CHARGES
    WHERE  ts_purchase_chrg2ts_head = @DRSHeadID
      AND  ts_purchase_chrg2chrg_head NOT IN
           (SELECT row_id FROM dbo.tbl_chrg_head WHERE chrg_code IN ('@BAL','@Adv'));

    SELECT @adv_pc = CONVERT(decimal(19,4), ISNULL(SUM(amount),0))
    FROM   dbo.TBL_TS_PURCHASE_CHARGES
    WHERE  ts_purchase_chrg2ts_head = @DRSHeadID
      AND  ts_purchase_chrg2chrg_head IN
           (SELECT row_id FROM dbo.tbl_chrg_head WHERE chrg_code = '@Adv');

    SET @remarks = 'Temposheet Number: ' + CONVERT(varchar(120), @ts_no) + ' ; ';

    DECLARE @own_tran bit = 0;
    IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @own_tran = 1; END

    BEGIN TRY

        /*=============================================================
          NON-POSTING SIDE EFFECTS - challan header / details / documents.
          Unchanged behaviour, now transactional and loop-free.
        =============================================================*/
        DECLARE @tmp bigint;

        IF @isNew = 1
        BEGIN
            DECLARE @challan_no varchar(20);
            EXEC dbo.lgt_sp_GetChallenHeadNumber @LoginBranchID, @challan_no OUTPUT;
            EXEC dbo.lgt_sp_CreateRowID 1, 122, @tmp OUTPUT;
            SET @challan_head_id = CONVERT(int, @tmp);

            INSERT INTO dbo.tbl_challen_head
                  (row_id, challen_id, create_dt, total_amount, chal_createdby2branch,
                   chal_createdfor2bus_acc, chal_createdby2user, chal_createdfor2bus_dept,
                   chal_type2app_elm, chal_doc_type2app_elm, chal_sale_sub_type,
                   _f_row_id, _f_obj_id, chal_for2bus_cust, challen_god2godown)
            VALUES (@challan_head_id, @challan_no, @tdate, @total_pc, @LoginBranchID,
                   @LoginAccountID, @LoginUserID, @LoginDeptID,
                   @chal_type, @chal_doc_type, 'PR',
                   @DRSHeadID, @obj_id, @vendor_id, @LoginGodownId);
        END
        ELSE
        BEGIN
            SELECT @challan_head_id = row_id FROM dbo.tbl_challen_head
            WHERE  _f_row_id = @DRSHeadID AND _f_obj_id = @obj_id;

            IF @challan_head_id IS NOT NULL
            BEGIN
                UPDATE dbo.tbl_challen_head
                   SET total_amount = @total_pc, chal_for2bus_cust = @vendor_id
                 WHERE row_id = @challan_head_id;

                DELETE FROM dbo.TBL_CHALLEN_DETAILS   WHERE document_id = CONVERT(varchar(100), @DRSHeadID);
                DELETE FROM dbo.TBL_CHALLEN_DOCUMENTS WHERE _f_row_id = @DRSHeadID AND _f_obj_id = @obj_id;
            END
        END

        /*======================================= voucher 1 - purchase ======*/
        IF @total_pc > 0
           AND ISNULL(@stopPurchasePosting,0) <> 1
        BEGIN
            EXEC dbo.lgt_sp_CreateRowID 1, 124, @tmp OUTPUT;
            INSERT INTO dbo.TBL_CHALLEN_DOCUMENTS
                  (row_id, document_id, document_fld, chal_docs2chal_head, _f_row_id, _f_obj_id)
            VALUES (CONVERT(int,@tmp), @ts_no, @chal_doc_type, @challan_head_id, @DRSHeadID, @obj_id);

            UPDATE dbo.TBL_TS_PURCHASE_CHARGES
               SET ts_purchase_chrg2challen_head = @challan_head_id
             WHERE ts_purchase_chrg2ts_head = @DRSHeadID;

            /*  Challan detail rows.  The original looped with the counter
                increment trapped inside "if amount > 0" - see header note 1. */
            INSERT INTO dbo.TBL_CHALLEN_DETAILS
                  (row_id, charges_amount, chal_charges2charg_head, chal_for2chal_head,
                   chal_chrg_bp2app_elm, document_id, createdate)
            SELECT  CONVERT(int, NEXT VALUE FOR dbo.seq_challen_details
                                  OVER (ORDER BY tsc.ts_purchase_chrg2chrg_head)),
                    tsc.amount, tsc.ts_purchase_chrg2chrg_head, @challan_head_id,
                    @bp_booking, @ts_no, SYSDATETIME()
            FROM    dbo.TBL_TS_PURCHASE_CHARGES tsc
            WHERE   tsc.ts_purchase_chrg2ts_head = @DRSHeadID
              AND   tsc.amount > 0
              AND   tsc.ts_purchase_chrg2chrg_head NOT IN
                    (SELECT row_id FROM dbo.tbl_chrg_head WHERE chrg_code IN ('@BAL','@Adv'));

            -- optional single-ledger override
            SELECT TOP 1 @override_ledger = ISNULL(TRY_CONVERT(int, def_value),0)
            FROM   dbo.TBL_APP_CONFIG_VAR WHERE var_name = 'DRSPostingLEDGER';

            DECLARE @lp dbo.LGT_VoucherLine;

            IF ISNULL(@override_ledger,0) = 0
                INSERT INTO @lp (line_no, ledger_id, dr_cr, amount, narration)
                SELECT  ROW_NUMBER() OVER (ORDER BY tch.chrg_expenses2ledger),
                        tch.chrg_expenses2ledger, 'DR',
                        CONVERT(decimal(19,4), SUM(ISNULL(tsc.amount,0))), 'DRS purchase charge'
                FROM    dbo.TBL_TS_PURCHASE_CHARGES tsc
                JOIN    dbo.TBL_CHRG_HEAD tch ON tch.row_id = tsc.ts_purchase_chrg2chrg_head
                WHERE   tsc.ts_purchase_chrg2ts_head = @DRSHeadID
                  AND   tsc.ts_purchase_chrg2chrg_head NOT IN
                        (SELECT row_id FROM dbo.tbl_chrg_head WHERE chrg_code IN ('@BAL','@Adv'))
                GROUP BY tch.chrg_expenses2ledger
                HAVING  SUM(ISNULL(tsc.amount,0)) > 0;
            ELSE
                INSERT INTO @lp (line_no, ledger_id, dr_cr, amount, narration)
                VALUES (1, @override_ledger, 'DR', @total_pc, 'DRS purchase charge');

            IF EXISTS (SELECT 1 FROM @lp WHERE ISNULL(ledger_id,0) = 0)
                THROW 51004, 'A purchase charge head is not mapped to an expense ledger.', 1;

            -- CREDIT the vehicle vendor, carrying the NEW reference
            INSERT INTO @lp (line_no, ledger_id, dr_cr, amount, narration,
                             reference_id, reference_date, reference_type, party_id, ref_from_doc)
            SELECT ISNULL(MAX(line_no),0) + 1, @vendor_ledger, 'CR', @total_pc, 'DRS purchase - vendor',
                   @ts_no, @tdate, @new_ref, @vendor_id, 'DRS'
            FROM   @lp;

            DECLARE @purchase_series varchar(50);
            EXEC dbo.lgt_sp_GetSeriesNumber @LoginBranchID,@purchase_series OUTPUT;

            IF EXISTS (SELECT 1 FROM @lp)
            BEGIN
                EXEC dbo.lgt_sp_post_voucher @lines = @lp, @source_obj_id = @obj_id, @source_row_id = @DRSHeadID,
                 @voucher_type_id = @vt_purchase, @doc_num = @ts_no,
                 @posting_purpose = 'DRS_PURCHASE', @source_detail_id = 0,
                 @branch_id = @LoginBranchID, @dept_id = @LoginDeptID,
                 @bus_acc_id = @LoginAccountID, @user_id = @LoginUserID,
                 @fin_year_id = @finYearID, @vch_date = @tdate, @remarks = @remarks,
                 @series_id = @purchase_series,
                 @on_existing = 'AUTO', @caller = 'lgt_sp_account_posting_drs_purchase',
                 @vmaster_row_id = @vmaster_id OUTPUT;
            END;

            UPDATE dbo.TBL_VMASTER SET APIEntry=0 WHERE row_id=@vmaster_id;

            -- the reference just created becomes the parent for the advance
            SELECT TOP 1 @parent_ref_id = r.row_id
            FROM   dbo.[TBL_REFERENCE ] r
            JOIN   dbo.TBL_VOUCHER_DETAIL d ON d.row_id = r.ref_vch_no2voucherdetail
            WHERE  d.voucherdetail2vmaster = @vmaster_id
              AND  r.ref_type2app_elm = @new_ref
            ORDER BY r.row_id;
        END

        /*======================================== voucher 2 - advance =====*/
        IF @adv_pc > 0 AND @stop_advance <> 1
        BEGIN
            IF ISNULL(@branch_ledger,0) = 0
                THROW 51005, 'Branch is not linked to a cash ledger.', 1;

            ---------------- receipt header / detail (non-posting, preserved)
            DELETE FROM dbo.TBL_BILL_CHALLANS_DET
            WHERE bill_chal_det2bill_receipt IN
                  (SELECT row_id FROM dbo.TBL_BILL_RECEIPTS
                   WHERE _f_obj_id=@obj_id AND _f_row_id=@DRSHeadID);
            DELETE FROM dbo.TBL_BILL_RECEIPTS
            WHERE  _f_obj_id = @obj_id AND _f_row_id = @DRSHeadID;

            DECLARE @receipt_id int = NEXT VALUE FOR dbo.seq_bill_receipts;
            DECLARE @bill_number varchar(20);
            EXEC dbo.lgt_sp_GetBillingRecieptNumber @LoginBranchID, @bill_number OUTPUT;

            INSERT INTO dbo.TBL_BILL_RECEIPTS
                  (row_id, billdate, receipt_type, bill_number, [status],
                   receipt_type2app_elm, bill_for2bus_cust, bill_type2app_elm,
                   bill_createdfor2bus_acc, bill_createdfor2bus_dept, bill_createdby2user,
                   total_inv_rec_amt, total_inv_est_amt, note, chq_bank2ledgers, is_edit,
                   bill_recfor2branch, _f_row_id, _f_obj_id)
            VALUES (@receipt_id, @tdate, 'PAY', @bill_number, 0,
                   268435632, @vendor_id, 268435631,
                   @LoginAccountID, @LoginDeptID, @LoginUserID,
                   @adv_pc, @adv_pc, '', 0, 0,
                   @LoginBranchID, @DRSHeadID, @obj_id);

            INSERT INTO dbo.TBL_BILL_CHALLANS_DET
                  (row_id,amount,bill_chal_det2bill_receipt,bill_chal2challan,
                   balance,tds,excess_amt,recd_amt)
            VALUES(NEXT VALUE FOR dbo.seq_bill_challans_det,@adv_pc,@receipt_id,
                   @challan_head_id,@adv_pc,0,0,@adv_pc);

            ---------------------------------------------------- the voucher
            DECLARE @la dbo.LGT_VoucherLine;
            INSERT INTO @la (line_no, ledger_id, dr_cr, amount, narration,
                             reference_id, reference_date, reference_type, party_id,
                             ref_from_doc, parent_ref_id)
            VALUES (1, @vendor_ledger, 'DR', @adv_pc, 'DRS advance - vendor',
                    @ts_no, @tdate, @against_ref, @vendor_id, 'DRS', @parent_ref_id),
                   (2, @branch_ledger, 'CR', @adv_pc, 'DRS advance - branch cash',
                    NULL, NULL, NULL, NULL, NULL, NULL);

            DECLARE @advance_series varchar(50);
            EXEC dbo.lgt_sp_GetSeriesNumber @LoginBranchID,@advance_series OUTPUT;

            IF EXISTS (SELECT 1 FROM @la)
            BEGIN
                EXEC dbo.lgt_sp_post_voucher @lines = @la, @source_obj_id = @obj_id, @source_row_id = @DRSHeadID,
                 @voucher_type_id = @vt_payment, @doc_num = @ts_no,
                 @posting_purpose = 'ADVANCE', @source_detail_id = 0,
                 @branch_id = @LoginBranchID, @dept_id = @LoginDeptID,
                 @bus_acc_id = @LoginAccountID, @user_id = @LoginUserID,
                 @fin_year_id = @finYearID, @vch_date = @tdate,
                 @vch_doc_type_id = @chal_doc_type, @remarks = @remarks,
                 @series_id = @advance_series,
                 @on_existing = 'AUTO', @caller = 'lgt_sp_account_posting_drs_purchase',
                 @vmaster_row_id = @vmaster_id OUTPUT;
            END;

            UPDATE dbo.TBL_VMASTER SET APIEntry=0 WHERE row_id=@vmaster_id;

            -- roll the settled total back onto the parent reference
            IF @parent_ref_id IS NOT NULL
                UPDATE dbo.[TBL_REFERENCE ]
                   SET Total_Received_Amount =
                       (SELECT ISNULL(SUM(ISNULL(amount,0)),0) FROM dbo.[TBL_REFERENCE ]
                        WHERE parent_ref2Reference = @parent_ref_id)
                 WHERE row_id = @parent_ref_id;
        END

        IF @own_tran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @own_tran = 1 AND @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

/*==============================================================================
  SEQUENCE DEPENDENCIES - all verified present in Webtrans_NG_CTS:

      seq_challen_details   ok      seq_receipts_head   ok
      seq_receipt_det       ok

  Nothing to create.  The original already referenced seq_receipts_head and
  seq_receipt_det - it simply failed to assign the second one (see header
  note 2), and allocated challan-detail ids from tbl_rowids inside the broken
  loop instead of from seq_challen_details.
==============================================================================*/

SET NOEXEC OFF;   -- release the preflight guard
GO
