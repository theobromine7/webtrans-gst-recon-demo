/*==============================================================================
  MIGRATED: lgt_sp_account_posting_receipt

  RISK: HIGH.  tbl_receipts_head holds 4,285 rows and _f_obj_id = 131 carries
  11,930 vouchers (shared with payment).

  This is the mirror of lgt_sp_account_posting_payment - money coming in
  rather than going out - and it carries the same defects, plus one of its own.

  DEFECTS IN THE ORIGINAL
  ---------------------------------------------------------------------------
  1. *** REFERENCES POINTING AT VOUCHER DETAIL 0 ***
     In the is_super_biling branch:

         INSERT INTO [TBL_REFERENCE ] (... ref_vch_no2voucherdetail ...)
         VALUES (..., 0,  -- Will map later dynamically using Ledger criteria
                 ...);

     The comment says it will be mapped later.  Nothing ever maps it.  Every
     reference written by that branch points at voucher detail 0, which does
     not exist - so the bill can never be matched, aged or settled.  This is a
     direct contributor to the 1,222 party lines with no usable reference.

     Fixed by posting ONE LINE PER REFERENCE, each carrying its own reference,
     the same shape used in the migrated payment procedure.

  2. NO TRANSACTION AT ALL, and no XACT_ABORT.

  3. Deletes in the WRONG ORDER - tbl_vmaster first, then the references, then
     the details.  Source of orphan detail rows.

  4. Runs the settlement rewrite and UPDATEs tbl_receipts_head.net_pay BEFORE
     the is_final guard, so a non-final receipt still mutates settlement data.

  5. Financial year derived by YEAR(billdate)-1 / YEAR(billdate) rather than a
     date-range lookup.

  6. Everything read WITH (NOLOCK), including the amounts being posted.

  7. Two cursors (challan_cursor, grouped_post_cursor) that are set operations.

  NOTE: @Net_Pay is declared FLOAT here and INT in payment - the two
  procedures disagreed.  Both are now decimal(19,4).

  ACCOUNTING (unchanged in direction, mirrored from payment)
  ---------------------------------------------------------------------------
      CREDIT  the party, per reference/bill, each line carrying its own reference
      DEBIT   branch cash ledger (cash) or the bank ledger    net received
      DEBIT   deduction expense ledger
      DEBIT   TDS expense ledger
      plus, when OnAccount is set, a second voucher:
      CREDIT  party      on-account amount  + ON-ACCOUNT reference
      DEBIT   cash/bank  on-account amount
==============================================================================*/
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO


/*------------------------------------------------------------------------
  PREFLIGHT - this procedure needs the framework.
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
    PRINT '*******************************************************************';
    SET NOEXEC ON;
END
GO

CREATE OR ALTER PROCEDURE dbo.lgt_sp_account_posting_receipt
(
    @nRowId             int,
    @lIsNewEntry        bit           = NULL,
    @nLoginBranchRowId  int           = NULL,
    @sFinancialYear     varchar(4)    = NULL,
    @sAddedGcRowIds     varchar(3000) = NULL,
    @sDeletedGcRowIds   varchar(3000) = NULL,
    @sJsonEntity        varchar(max)  = NULL,
    @nLoginuserRowId    int           = NULL
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OBJ_ID int = 131;

    DECLARE @against_ref int, @onaccount_ref int, @cash_mode int;
    SELECT @against_ref = ref_against, @onaccount_ref = ref_onaccount,
           @cash_mode   = paymode_cash
    FROM   dbo.vw_lgt_constants;

    DECLARE @bill_no varchar(20), @bill_date datetime, @branch_id int,
            @bus_acc int, @bus_dept int, @user_id int, @cust_id int,
            @pay_mode int, @bank_ledger int, @is_final int, @cust_wise int,
            @cust_ledger int, @branch_ledger int, @vt_receipt int,
            @tds decimal(19,4), @ded decimal(19,4), @net_pay decimal(19,4),
            @on_account int, @on_account_amt decimal(19,4),
            @cust_name varchar(200), @pay_mode_ref varchar(200),
            @trans_date datetime2, @trans_id varchar(max),
            @vmaster_id int, @line int, @series_id varchar(50),
            @reference_ids varchar(max);

    ------------------------------------------------------------------ source
    SELECT  @bill_no    = bill_number,
            @bill_date  = billdate,
            @branch_id  = bill_recfor2branch,
            @bus_acc    = bill_createdfor2bus_acc,
            @bus_dept   = bill_createdfor2bus_dept,
            @user_id    = bill_createdby2user,
            @cust_id    = bill_for2bus_cust,
            @pay_mode   = receipt_type2app_elm,
            @bank_ledger= ISNULL(chq_bank2ledgers,0),
            @is_final   = ISNULL(isfinal,0),
            @cust_wise  = ISNULL(is_super_biling,0),
            @on_account = ISNULL(OnAccount,0),
            @on_account_amt = CONVERT(decimal(19,4), ISNULL(OnAccountAmt,0)),
            @trans_date = chq_dt,
            @trans_id   = trans_no
    FROM    dbo.tbl_receipts_head          -- no NOLOCK: this is the money
    WHERE   row_id = @nRowId;

    IF @@ROWCOUNT = 0 THROW 51001, 'Receipt not found.', 1;

    /*  GUARD FIRST.  The original ran the settlement rewrite before this.   */
    IF @is_final = 0
        RETURN 0;

    SET @vt_receipt = dbo.lgt_fn_voucher_type('Receipt');

    SET @cust_ledger = dbo.lgt_fn_party_ledger(@cust_id);
    IF @cust_ledger = 0
        THROW 51002, 'Ledger not linked to the selected customer; posting aborted.', 1;

    SET @branch_ledger = dbo.lgt_fn_branch_ledger(@branch_id);
    SELECT @cust_name = cust_name FROM dbo.tbl_bus_cust WHERE row_id = @cust_id;
    SELECT @pay_mode_ref = elm_ref FROM dbo.tbl_app_list_elm WHERE row_id = @pay_mode;

    DECLARE @own_tran bit = 0;
    IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @own_tran = 1; END

    BEGIN TRY

        /*============================================ settlement of on-account
          Same result as the original cursor, set-based: allocate the received
          total across the on-account rows in row_id order, capped at each
          row's remaining balance.
        ====================================================================*/
        UPDATE dbo.TBL_RECEIPT_ON_ACCOUNT_DETAILS
           SET settled_amount = 0
         WHERE on_account_details2receipt_head = @nRowId;

        DECLARE @to_settle decimal(19,4) =
            (SELECT ISNULL(SUM(CONVERT(decimal(19,4), ISNULL(recd_amt,0))),0)
             FROM dbo.TBL_RECEIPT_DET WHERE recdet2rec_head = @nRowId);

        ;WITH a AS (
            SELECT row_id,
                   avail = CASE WHEN CONVERT(decimal(19,4),ISNULL(balance_amount,0)) < 0 THEN 0
                                ELSE CONVERT(decimal(19,4),ISNULL(balance_amount,0)) END,
                   run_before = ISNULL(SUM(CASE WHEN CONVERT(decimal(19,4),ISNULL(balance_amount,0)) < 0 THEN 0
                                                ELSE CONVERT(decimal(19,4),ISNULL(balance_amount,0)) END)
                                       OVER (ORDER BY row_id ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING), 0)
            FROM   dbo.TBL_RECEIPT_ON_ACCOUNT_DETAILS
            WHERE  on_account_details2receipt_head = @nRowId
        )
        UPDATE d
           SET settled_amount = CASE WHEN @to_settle - a.run_before <= 0 THEN 0
                                     WHEN @to_settle - a.run_before >= a.avail THEN a.avail
                                     ELSE @to_settle - a.run_before END
        FROM   dbo.TBL_RECEIPT_ON_ACCOUNT_DETAILS d
        JOIN   a ON a.row_id = d.row_id;

        SELECT @tds = ISNULL(SUM(CONVERT(decimal(19,4), ISNULL(tds,0))),0),
               @ded = ISNULL(SUM(CONVERT(decimal(19,4), ISNULL(deduction,0))),0)
        FROM   dbo.TBL_RECEIPT_DET WHERE recdet2rec_head = @nRowId;

        SET @net_pay =
            ISNULL((SELECT SUM(CONVERT(decimal(19,4), ISNULL(recd_amt,0)))
                    FROM dbo.TBL_RECEIPT_DET WHERE recdet2rec_head = @nRowId),0)
          - ISNULL((SELECT SUM(CONVERT(decimal(19,4), ISNULL(settled_amount,0)))
                    FROM dbo.TBL_RECEIPT_ON_ACCOUNT_DETAILS
                    WHERE on_account_details2receipt_head = @nRowId),0);

        IF @net_pay < 0 SET @net_pay = 0;

        UPDATE dbo.tbl_receipts_head SET net_pay = @net_pay WHERE row_id = @nRowId;

        IF @net_pay + @tds + @ded = 0
           AND NOT (@on_account = 1 AND @on_account_amt > 0)
        BEGIN
            IF @own_tran = 1 COMMIT TRANSACTION;
            RETURN 0;
        END

        /*==================================================== main receipt ===*/
        DECLARE @lines dbo.LGT_VoucherLine;
        SET @line = 0;

        /*  CREDIT the party, ONE LINE PER REFERENCE/BILL so every bill keeps its own
            reference.

            The original had two shapes and both were wrong in their own way:
            the normal branch wrote a single credit line then attached every
            reference to it; the is_super_biling branch grouped by ledger and
            wrote references pointing at voucher detail 0.  Neither could be
            settled reliably.                                                */
        INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration,
                            reference_id, reference_date, reference_type, party_id, ref_from_doc)
        SELECT  ROW_NUMBER() OVER (ORDER BY d.row_id),
                CASE WHEN @cust_wise = 1
                     THEN ISNULL(NULLIF(dbo.lgt_fn_party_ledger(ref.party2Buscust),0), @cust_ledger)
                     ELSE @cust_ledger END,
                'CR',
                CONVERT(decimal(19,4), ISNULL(d.recd_amt,0) + ISNULL(d.deduction,0) + ISNULL(d.tds,0)),
                'Receipt against ' + ISNULL(ref.referenceid,''),
                ref.referenceid, @bill_date, @against_ref,
                CASE WHEN @cust_wise = 1 THEN ref.party2Buscust ELSE @cust_id END,
                'RECEIPT'
        FROM    dbo.TBL_RECEIPT_DET d
        INNER   JOIN dbo.TBL_REFERENCE ref ON ref.row_id = d.recdet2chalen_head
        WHERE   d.recdet2rec_head = @nRowId
          AND   ISNULL(d.recd_amt,0) + ISNULL(d.deduction,0) + ISNULL(d.tds,0) <> 0;

        SELECT @line = ISNULL(MAX(line_no),0) FROM @lines;

        /*  Reconcile the per-bill lines against what is actually receivable.
            @net_pay is net of on-account settlement, so it can be smaller
            than the sum of the bill lines - guarded in both directions.     */
        DECLARE @party_total decimal(19,4) = @net_pay + @tds + @ded;
        DECLARE @referenced  decimal(19,4) = (SELECT ISNULL(SUM(amount),0) FROM @lines);
        DECLARE @gap         decimal(19,4) = @party_total - @referenced;

        IF @gap > 0.0001
        BEGIN
            SET @line = @line + 1;
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            VALUES (@line, @cust_ledger, 'CR', @gap, 'Receipt - unallocated');
        END
        ELSE IF @gap < -0.0001
        BEGIN
            SET @line = @line + 1;
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            VALUES (@line, @cust_ledger, 'DR', -@gap, 'Receipt - settled on account');
        END

        -- DEBIT cash or bank for what actually came in
        IF @net_pay > 0
        BEGIN
            DECLARE @into int = CASE WHEN @bank_ledger = 0 THEN @branch_ledger ELSE @bank_ledger END;
            IF dbo.lgt_fn_ledger_exists(@into) = 0
                THROW 51003, 'Branch/bank ledger is not linked; posting aborted.', 1;

            SET @line = @line + 1;
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            VALUES (@line, @into, 'DR', @net_pay,
                    CASE WHEN @bank_ledger = 0 THEN 'Received in cash' ELSE 'Received by bank' END);
        END

        -- DEBIT deduction allowed to the customer
        IF @ded > 0
        BEGIN
            DECLARE @ded_ledger int = dbo.lgt_fn_charge_expense_ledger('@DED');
            IF @ded_ledger = 0 SET @ded_ledger = dbo.lgt_fn_charge_expense_ledger('@DCT');
            IF dbo.lgt_fn_ledger_exists(@ded_ledger) = 0
                THROW 51004, 'Deduction charge head is not linked to a ledger.', 1;
            SET @line = @line + 1;
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            VALUES (@line, @ded_ledger, 'DR', @ded, 'Deduction');
        END

        -- DEBIT TDS withheld by the customer
        IF @tds > 0
        BEGIN
            DECLARE @tds_ledger int = dbo.lgt_fn_charge_expense_ledger('@TDS');
            IF dbo.lgt_fn_ledger_exists(@tds_ledger) = 0
                THROW 51005, 'TDS charge head is not linked to a ledger.', 1;
            SET @line = @line + 1;
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            VALUES (@line, @tds_ledger, 'DR', @tds, 'TDS');
        END

        DECLARE @remarks varchar(max) =
                'Receipt NO.-' + ISNULL(@bill_no,'') + ',' + ISNULL(@pay_mode_ref,'')
              + ' , RECEIVED FROM ' + ISNULL(@cust_name,'');

        SELECT @reference_ids = STUFF((
            SELECT ',' + ISNULL(ref.referenceid,'')
            FROM dbo.TBL_RECEIPT_DET d
            INNER JOIN dbo.TBL_REFERENCE ref ON ref.row_id=d.recdet2chalen_head
            WHERE d.recdet2rec_head=@nRowId
            FOR XML PATH(''),TYPE).value('.','varchar(max)'),1,1,'');
        SET @remarks = @remarks + ' against :' + ISNULL(@reference_ids,'');

        DECLARE @series table(InvoiceNumber varchar(50));

        IF EXISTS (SELECT 1 FROM @lines)
        BEGIN
            INSERT INTO @series(InvoiceNumber)
            EXEC dbo.lgt_sp_GetCashSeriesNumber @nLoginBranchRowId;
            SELECT TOP(1) @series_id=InvoiceNumber FROM @series;

            EXEC dbo.lgt_sp_post_voucher @lines            = @lines,
             @source_obj_id    = @OBJ_ID,
             @source_row_id    = @nRowId,
             @voucher_type_id  = @vt_receipt,
             @doc_num          = @bill_no,
             @posting_purpose  = 'RECEIPT',
             @source_detail_id = 0,
             @branch_id        = @branch_id,
             @dept_id          = @bus_dept,
             @bus_acc_id       = @bus_acc,
             @user_id          = @user_id,
             @vch_date         = @bill_date,
             @remarks          = @remarks,
             @series_id        = @series_id,
             @chq_no           = @trans_id,
             @chq_date         = @trans_date,
             @on_existing      = 'AUTO',
             @caller           = 'lgt_sp_account_posting_receipt',
             @vmaster_row_id   = @vmaster_id OUTPUT;
        END;

        /*============================================ on-account voucher =====*/
        IF @on_account = 1 AND @on_account_amt > 0
        BEGIN
            DECLARE @oa_ledger int =
                CASE WHEN @pay_mode = @cash_mode THEN @branch_ledger ELSE @bank_ledger END;
            IF dbo.lgt_fn_ledger_exists(@oa_ledger) = 0
                THROW 51006, 'Branch/bank ledger for the on-account entry is not linked.', 1;

            DECLARE @loa dbo.LGT_VoucherLine;
            INSERT INTO @loa (line_no, ledger_id, dr_cr, amount, narration,
                              reference_id, reference_date, reference_type, party_id, ref_from_doc)
            VALUES (1, @cust_ledger, 'CR', @on_account_amt, 'On account',
                    @bill_no, @bill_date, @onaccount_ref, @cust_id, 'RECEIPT'),
                   (2, @oa_ledger,   'DR', @on_account_amt, 'On account', NULL, NULL, NULL, NULL, NULL);

            DELETE FROM @series;
            SET @series_id=NULL;
            INSERT INTO @series(InvoiceNumber)
            EXEC dbo.lgt_sp_GetCashSeriesNumber @nLoginBranchRowId;
            SELECT TOP(1) @series_id=InvoiceNumber FROM @series;

            IF EXISTS (SELECT 1 FROM @loa)
            BEGIN
                EXEC dbo.lgt_sp_post_voucher @lines            = @loa,
                 @source_obj_id    = @OBJ_ID,
                 @source_row_id    = @nRowId,
                 @voucher_type_id  = @vt_receipt,
                 @doc_num          = @bill_no,
                 @posting_purpose  = 'ONACCOUNT',   -- the original posted this
                 @source_detail_id = 0,             -- with the SAME key as the
                 @branch_id        = @branch_id,    -- main receipt
                 @dept_id          = @bus_dept,
                 @bus_acc_id       = @bus_acc,
                 @user_id          = @user_id,
                 @vch_date         = @bill_date,
                 @remarks          = @remarks,
                 @series_id        = @series_id,
                 @on_existing      = 'AUTO',
                 @caller           = 'lgt_sp_account_posting_receipt',
                 @vmaster_row_id   = @vmaster_id OUTPUT;
            END;
        END

        IF @own_tran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @own_tran = 1 AND @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

SET NOEXEC OFF;   -- release the preflight guard
GO


