/*==============================================================================
  MIGRATED: lgt_GCwise_CashinvoicePosting

  NOT one of the 13.  This is one of the 58 live writers outside that scope,
  and it is a hot path: it is called from jwf_sp_lr_postInsertLrEntry and
  jwf_sp_lr_postUpdateLrEntry, so it fires on EVERY LR insert and update.
  _f_obj_id = 20 carries 5,879 vouchers, most recent 2026-08-27.

  *** KEY COLLISION WITH lgt_sp_account_posting_cash_invoice ***
  ---------------------------------------------------------------------------
  This procedure writes _f_obj_id = 20 with _f_row_id = the LR row id, AND it
  creates the TBL_CHALLEN_HEAD_SALES row carrying _f_obj_id = 20 /
  _f_row_id = the same LR.  lgt_sp_account_posting_cash_invoice then reads
  those two columns off the challan head and posts with the SAME pair - also
  as voucher type Receipt.

  So both procedures can target one identical posting key.  Today nothing
  stops the second from silently duplicating or overwriting the first; under
  the new unique index one of them would simply fail.

  Resolved by giving this procedure its own purposes - GC_PAID and GC_TOPAY -
  so the two can coexist and neither can clobber the other.  If they are in
  fact meant to be the SAME voucher, that is a business decision to make
  before deploying either: one of the two should stop posting.

  DEFECTS IN THE ORIGINAL
  ---------------------------------------------------------------------------
  1. NO TRANSACTION and no XACT_ABORT - across challan head, challan detail,
     challan charges, a voucher header and N detail lines, all on the LR save
     path.  A failure mid-way leaves a challan with no voucher.

  2. *** vch_belongs2fin_year IS HARD-CODED TO 0 ***
         values (@vmaster_row_id, ..., @LoginUserID, 0, ...)
     Every one of the 5,879 vouchers this has written carries financial year
     zero.  Same defect as settlement_purchase.  Now resolved from the LR
     creation date.

  3. @BookingAmount = (select sum(amount) ...) with NO ISNULL.  An LR with no
     booking charges yields NULL, and the debit line posts NULL - which is
     exactly the class of row that makes a voucher silently unbalanced,
     because SUM ignores NULL.

  4. @CRLedger comes from the PAID_INCOME_LEDGER / TOPAY_INCOME_LEDGER app
     variables and @debitLedgerrowid for TO_PAY comes from ADHOCK, none of
     them validated.  A missing variable posts to ledger NULL or 0.

  5. When the paid GC is not final (@isfinal_on = 0) it has ALREADY deleted
     and recreated the challan head, then jumps to NoPosting - leaving a
     challan with no voucher behind it.

  6. Everything read WITH (NOLOCK), including the charge amounts posted.

  7. Two row-at-a-time WHILE loops that are plain set operations.

  8. A "VoucherPosting:" label that nothing jumps to; the goto was commented
     out. Dead code.

  ACCOUNTING (unchanged)
  ---------------------------------------------------------------------------
    PAID GC    -> voucher type Receipt
        DEBIT   lr_bank2ledger, or the branch cash ledger when it is 0
        CREDIT  per charge income ledger when ChargeHeadWisePosting = 1,
                otherwise a single PAID_INCOME_LEDGER line
    TO PAY GC  -> voucher type Sales
        DEBIT   the ADHOCK ledger
        CREDIT  per charge income ledger, or TOPAY_INCOME_LEDGER

    Balance identity:  BookingAmount = SUM(booking charge amounts)
    Both sides are built from the same source, so this holds by construction.

  NOT MIGRATED, STILL CALLED FROM HERE
  ---------------------------------------------------------------------------
    lgt_GCwise_CashinvoicePosting_ForFM   - handles franchise LRs
  It is invoked unchanged.  Migrate it separately.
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

CREATE OR ALTER PROCEDURE dbo.lgt_GCwise_CashinvoicePosting
(
    @sAddedGCRowIds int
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OBJ_ID int = 20;

    DECLARE @tdate datetime2, @branch_id int, @bus_acc int, @dept int, @user_id int,
            @lr_pay_type int, @receipt_mode int, @lr_id varchar(20),
            @to_branch int, @old_data int, @fm_cust int,
            @debit_ledger int, @gdn_branch int, @chq_no varchar(20), @chq_date datetime2,
            @booking_amt decimal(19,4), @to_branch_name varchar(150),
            @booking_bp int, @topay int, @paid int, @cash int,
            @chln_type varchar(20), @chln_type_id int,
            @is_final int = 1, @vt int, @vmaster_id int,
            @challan_head_id int, @remarks varchar(200),@series_id varchar(50);

    ------------------------------------------------------------------ source
    SELECT  @tdate        = creation_dt,
            @branch_id    = lr_frm2branch,
            @bus_acc      = lr_created_for2account,
            @receipt_mode = lr_reciptmode2app_elm,
            @dept         = lr_created2bus_dept,
            @user_id      = lr_create2user,
            @lr_pay_type  = lr_payment_type2app_elm,
            @lr_id        = lr_id,
            @to_branch    = lr_to2branch,
            @old_data     = ISNULL(lr_chrg2chrg_tmpl,0),
            @debit_ledger = ISNULL(lr_bank2ledger,0),
            @gdn_branch   = ISNULL(lr_gdn2branch,0),
            @chq_no       = chequeNo,
            @chq_date     = cheque_dt,
            @fm_cust      = lr_franchise2bus_cust
    FROM    dbo.tbl_lr_head                      -- no NOLOCK: this is the money
    WHERE   row_id = @sAddedGCRowIds;

    IF @@ROWCOUNT = 0 RETURN 0;

    IF @old_data = 1 RETURN 0;                   -- pre-migration GC: never posted

    IF ISNULL(@fm_cust,0) > 0
    BEGIN
        -- franchise LR: handed to the FM procedure, which is NOT yet migrated
        EXEC dbo.lgt_GCwise_CashinvoicePosting_ForFM @sAddedGCRowIds;
        RETURN 0;
    END

    SET @booking_bp = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');
    SET @topay      = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');
    SET @paid       = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID');
    SET @cash       = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH');

    IF @lr_pay_type NOT IN (@paid, @topay) RETURN 0;

    SELECT @to_branch_name = branch_name FROM dbo.tbl_Branch WHERE row_id = @to_branch;

    SELECT @chln_type = elm.name, @chln_type_id = elm.row_id
    FROM   dbo.tbl_app_list_elm elm
    JOIN   dbo.tbl_app_list e ON e.row_id = elm.list_elm2app_list
    WHERE  elm.elm_ref = 'CASHINVOICE' AND e.list_ref = 'CHALLEN_TYPE';

    -- ISNULL added: the original posted NULL when an LR had no booking charges
    SELECT @booking_amt = CONVERT(decimal(19,4), ISNULL(SUM(amount),0))
    FROM   dbo.tbl_lr_Charges
    WHERE  lr_chrg_item2lr_head = @sAddedGCRowIds AND lr_chrg_bp2app_elm = @booking_bp;

    IF @booking_amt <= 0 RETURN 0;               -- nothing to post

    -- charge lines, grouped by income ledger
    DECLARE @lrc TABLE (charge_head int, amt decimal(19,4), ledger_id int);
    INSERT INTO @lrc (charge_head, amt, ledger_id)
    SELECT tlrc.lr_chrg_hd2chrg_hd,
           CONVERT(decimal(19,4), SUM(tlrc.amount)),
           ISNULL(chrg.chrg_income2ledger,0)
    FROM   dbo.tbl_lr_Charges tlrc
    JOIN   dbo.TBL_CHRG_HEAD chrg ON chrg.row_id = tlrc.lr_chrg_hd2chrg_hd
    WHERE  tlrc.lr_chrg_item2lr_head = @sAddedGCRowIds
      AND  tlrc.lr_chrg_bp2app_elm = @booking_bp
    GROUP BY tlrc.lr_chrg_hd2chrg_hd, ISNULL(chrg.chrg_income2ledger,0);

    -- final-tick requirement applies to non-cash paid GCs only
    IF @cash <> @receipt_mode
        SELECT @is_final = ISNULL(TRY_CONVERT(int, def_value),0)
        FROM   dbo.tbl_app_config_Var WHERE var_name = 'IsFinalTickForPaidGC';

    DECLARE @own_tran bit = 0;
    IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @own_tran = 1; END

    BEGIN TRY

        /*=============================================================
          Challan header rebuild.  In the original this ran even when the
          GC was not final, leaving a challan with no voucher.  It is now
          inside the transaction, so a later failure undoes it.
        =============================================================*/
        SELECT TOP 1 @challan_head_id = row_id
        FROM   dbo.TBL_CHALLEN_HEAD_SALES
        WHERE  _f_obj_id = @OBJ_ID AND _f_row_id = @sAddedGCRowIds
          AND  chal_sale_sub_type = @chln_type AND chal_type2app_elm = @chln_type_id;

        IF @challan_head_id IS NOT NULL
        BEGIN
            DELETE FROM dbo.TBL_CHALLEN_CHARGES_SALES WHERE chal_for2chal_head = @challan_head_id;
            DELETE FROM dbo.TBL_CHALLEN_DETAILS_SALES WHERE chal_for2chal_head = @challan_head_id;
            DELETE FROM dbo.TBL_CHALLEN_HEAD_SALES    WHERE row_id = @challan_head_id;
            SET @challan_head_id = NULL;
        END

        /*========================================= PAID: Receipt voucher ===*/
        IF @lr_pay_type = @paid
        BEGIN
            DECLARE @invoice_no varchar(150);
            EXEC dbo.lgt_sp_GetCashInvoiceNumber @branch_id, @gdn_branch, @invoice_no OUTPUT;

            SET @challan_head_id = NEXT VALUE FOR dbo.seq_CHALLEN_HEAD_SALES;

            INSERT INTO dbo.TBL_CHALLEN_HEAD_SALES
                  (row_id, challen_id, create_dt, total_amount, chal_createdby2branch,
                   chal_createdfor2bus_acc, chal_createdfor2bus_dept, chal_createdby2user,
                   _f_row_id, _f_obj_id, isFinal, chal_sale_sub_type, chal_type2app_elm,
                   receiptmode2AppElm, bank2Ledger, transaction_date, transaction_id)
            VALUES (@challan_head_id, @invoice_no, @tdate, @booking_amt, @branch_id,
                   @bus_acc, @dept, @user_id,
                   @sAddedGCRowIds, @OBJ_ID, @is_final, @chln_type, @chln_type_id,
                   @receipt_mode, @debit_ledger, @chq_date, @chq_no);

            INSERT INTO dbo.TBL_CHALLEN_DETAILS_SALES
                  (row_id, chal_for2chal_head, chal_for2challr_head, BookingAmount,
                   AdditionalCharges, CSAmount, RecievedAmount, createdate)
            VALUES (NEXT VALUE FOR dbo.seq_CHALLEN_DETAILS_SALES, @challan_head_id,
                   @sAddedGCRowIds, @booking_amt, 0, @booking_amt, @booking_amt, @tdate);

            -- set-based; the original looped one row at a time
            INSERT INTO dbo.TBL_CHALLEN_CHARGES_SALES
                  (row_id, charges_amount, chal_charges2charg_head, chal_for2chal_head,
                   chal_chrg_bp2app_elm, chal_for2challr_head, createdate, _f_row_id, _f_obj_id)
            SELECT NEXT VALUE FOR dbo.seq_CHALLEN_CHARGES_SALES OVER (ORDER BY charge_head),
                   amt, charge_head, @challan_head_id, @booking_bp,
                   @sAddedGCRowIds, SYSDATETIME(), @sAddedGCRowIds, @OBJ_ID
            FROM   @lrc;

            SELECT @vt = row_id FROM dbo.TBL_VOUCHERTYPE WHERE vt_name = 'Receipt';

            IF ISNULL(@debit_ledger,0) = 0
                SELECT @debit_ledger = ISNULL(branches2ledgers,0)
                FROM   dbo.tbl_branch WHERE row_id = @branch_id;

            SET @remarks = LEFT('CS Number: ' + ISNULL(@invoice_no,'')
                              + ' ; CS Amount: ' + CONVERT(varchar(20), @booking_amt)
                              + ' ; GC No: ' + ISNULL(@lr_id,'')
                              + ' DelBranch:' + ISNULL(@to_branch_name,'') + ' ;', 200);
        END
        ELSE
        /*========================================= TO PAY: Sales voucher ===*/
        BEGIN
            SELECT @vt = row_id FROM dbo.TBL_VOUCHERTYPE WHERE vt_name = 'Sales';

            SELECT @debit_ledger = TRY_CONVERT(int, def_Value)
            FROM   dbo.TBL_APP_CONFIG_VAR WHERE var_name = 'ADHOCK';

            SET @remarks = LEFT('  GC No: ' + ISNULL(@lr_id,'')
                              + ' DelBranch:' + ISNULL(@to_branch_name,'') + '  ;', 200);
        END

        IF ISNULL(@debit_ledger,0) = 0
            THROW 51001, 'No debit ledger could be determined (bank, branch cash, or ADHOCK).', 1;

        -- not final: challan rebuild is undone with the transaction
        IF @is_final = 0
        BEGIN
            IF @own_tran = 1 ROLLBACK TRANSACTION;
            RETURN 0;
        END

        /*====================================================== the voucher */
        DECLARE @lines dbo.LGT_VoucherLine;

        INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
        VALUES (1, @debit_ledger, 'DR', @booking_amt, 'GC booking');

        DECLARE @head_wise int =
            (SELECT TRY_CONVERT(int, def_value) FROM dbo.TBL_APP_CONFIG_VAR
             WHERE var_name = 'ChargeHeadWisePosting');

        IF ISNULL(@head_wise,0) = 1
            -- one credit per charge income ledger
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            SELECT 1 + ROW_NUMBER() OVER (ORDER BY ledger_id), ledger_id, 'CR',
                   CONVERT(decimal(19,4), SUM(amt)), 'GC charges'
            FROM   @lrc GROUP BY ledger_id HAVING SUM(amt) > 0;
        ELSE
        BEGIN
            -- one credit to the configured income ledger
            DECLARE @cr_ledger int =
                (SELECT TRY_CONVERT(int, def_Value) FROM dbo.TBL_APP_CONFIG_VAR
                 WHERE var_name = CASE WHEN @lr_pay_type = @paid
                                       THEN 'PAID_INCOME_LEDGER' ELSE 'TOPAY_INCOME_LEDGER' END);
            IF ISNULL(@cr_ledger,0) = 0
                THROW 51002, 'PAID_INCOME_LEDGER / TOPAY_INCOME_LEDGER app variable is not set.', 1;

            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            VALUES (2, @cr_ledger, 'CR', @booking_amt, 'GC charges');
        END

        IF EXISTS (SELECT 1 FROM @lines WHERE ISNULL(ledger_id,0) = 0)
            THROW 51003, 'A booking charge head is not mapped to an income ledger.', 1;

        -- EXEC parameter values must be a literal or a variable, never an
        -- expression - so the purpose is resolved into a variable first.
        DECLARE @purpose varchar(40) =
                CASE WHEN @lr_pay_type = @paid THEN 'GC_PAID' ELSE 'GC_TOPAY' END;

        IF EXISTS (SELECT 1 FROM @lines)
        BEGIN
            EXEC dbo.lgt_sp_GetSeriesNumber @branch_id,@series_id OUTPUT;

            EXEC dbo.lgt_sp_post_voucher @lines            = @lines,
             @source_obj_id    = @OBJ_ID,
             @source_row_id    = @sAddedGCRowIds,
             @voucher_type_id  = @vt,
             @doc_num          = @lr_id,
             -- distinct from cash_invoice's RECEIPT purpose; see header note
             @posting_purpose  = @purpose,
             @source_detail_id = 0,
             @branch_id        = @branch_id,
             @dept_id          = @dept,
             @bus_acc_id       = @bus_acc,
             @user_id          = @user_id,
             @vch_date         = @tdate,      -- fin year now resolved from this,
             @vch_doc_type_id  = @chln_type_id,   -- instead of hard-coded 0
             @remarks          = @remarks,
             @series_id        = @series_id,
             @chq_no           = @chq_no,
             @chq_date         = @chq_date,
             @on_existing      = 'AUTO',
             @caller           = 'lgt_GCwise_CashinvoicePosting',
             @vmaster_row_id   = @vmaster_id OUTPUT;
        END;

        IF @own_tran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @own_tran = 1 AND @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

/*==============================================================================
  PREREQUISITE - add the two new purposes to the TRANS_ADV_TYPE app list
  before deploying (06_guardrails.sql seeds the rest):

      DECLARE @l int = (SELECT row_id FROM dbo.tbl_app_list WHERE list_ref='TRANS_ADV_TYPE');
      DECLARE @id bigint;
      EXEC dbo.sp_CreateRowID 1, 33, @id OUTPUT;
      INSERT INTO dbo.tbl_app_list_elm (row_id,name,elm_ref,list_elm2app_list,active,createdate)
      VALUES (CONVERT(int,@id),'GC paid booking','GC_PAID',@l,1,SYSDATETIME());
      EXEC dbo.sp_CreateRowID 1, 33, @id OUTPUT;
      INSERT INTO dbo.tbl_app_list_elm (row_id,name,elm_ref,list_elm2app_list,active,createdate)
      VALUES (CONVERT(int,@id),'GC to-pay booking','GC_TOPAY',@l,1,SYSDATETIME());
==============================================================================*/

SET NOEXEC OFF;   -- release the preflight guard
GO
