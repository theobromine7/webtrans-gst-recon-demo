/*==============================================================================
  MIGRATED: lgt_sp_account_posting_payment

  RISK: LOW VOLUME, HIGH VALUE.  TBL_PAYMENT_HEAD holds only 55 rows, but this
  procedure carries the worst defects in the set and is responsible for
  1,217 of the 1,218 party lines with no reference.

  DEFECTS IN THE ORIGINAL
  ---------------------------------------------------------------------------
  1. *** MONEY TRUNCATED TO WHOLE RUPEES ***
         declare @Net_Pay int;
         select  @Net_Pay = net_pay from TBL_PAYMENT_HEAD ...
     TBL_PAYMENT_HEAD.net_pay is float.  The credit side posts the ROUNDED
     integer while the debit side posts @Net_Pay + @tdsamt + @dedamt.  Any
     payment with paise is guaranteed out of balance.  You can see it in the
     ledger today: payment vouchers off by exactly 1, 2, 10, 18, 20.
     lgt_sp_account_posting_receipt declares the same variable as float - the
     two procedures disagree.  Now decimal(19,4).

  2. NO TRANSACTION AT ALL, and no XACT_ABORT.

  3. Deletes in the WRONG ORDER - tbl_vmaster first, then the references,
     then the details.  A failure between them strands the children.  This is
     the source of the 1,202 orphan detail rows.

  4. Runs the settlement cursor and UPDATEs tbl_payment_on_account_details
     and TBL_PAYMENT_HEAD.net_pay BEFORE deciding whether posting is even
     allowed (is_final check comes later).  A non-final payment therefore
     still mutates settlement data.  Now the guard comes first.

  5. Reads everything WITH (NOLOCK), including the amounts being posted.

  6. Financial year derived by YEAR(billdate)-1 / YEAR(billdate) string
     matching rather than a date-range lookup.

  7. Calls lgt_sp_AccountPostingValidations AFTER the rows are committed,
     with no transaction to roll back.

  WHAT IS PRESERVED
  ---------------------------------------------------------------------------
  The on-account settlement logic, the on-account voucher, TDS and deduction
  handling, and the reference rows built from TBL_PAYMENT_DET are all kept.
  The settlement cursor is replaced by a set-based running-total, which is
  equivalent and cannot loop.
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

CREATE OR ALTER PROCEDURE dbo.lgt_sp_account_posting_payment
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

    DECLARE @AGAINST_REF   int = 268435683,
            @ONACCOUNT_REF int = 268435684,
            @CASH_MODE     int = 268435632,
            @OBJ_ID        int = 131;

    DECLARE @bill_no varchar(20), @bill_date datetime, @branch_id int,
            @bus_acc int, @bus_dept int, @user_id int, @cust_id int,
            @pay_mode int, @bank_ledger int, @is_final int,
            @cust_ledger int, @branch_ledger int, @vt_payment int,
            @total decimal(19,4), @tds decimal(19,4), @ded decimal(19,4),
            @net_pay decimal(19,4),                  -- was int. That was the bug.
            @on_account int, @on_account_amt decimal(19,4),
            @cust_name varchar(200), @pay_mode_ref varchar(200),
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
            @on_account = ISNULL(OnAccount,0),
            @on_account_amt = CONVERT(decimal(19,4), ISNULL(OnAccountAmt,0))
    FROM    dbo.TBL_PAYMENT_HEAD            -- no NOLOCK: this is the money
    WHERE   row_id = @nRowId;

    IF @@ROWCOUNT = 0 THROW 51001, 'Payment not found.', 1;

    /*  GUARD FIRST.  The original ran the whole settlement rewrite before
        reaching this check, so a non-final payment still mutated data.      */
    IF @is_final = 0
        RETURN 0;   -- posting happens only after the Final tick

    SELECT @vt_payment = row_id FROM dbo.TBL_VOUCHERTYPE WHERE vt_name = 'Payment';

    SELECT @cust_ledger = ISNULL(bus_cust_ledger2ledgers,0), @cust_name = cust_name
    FROM   dbo.tbl_bus_cust WHERE row_id = @cust_id;

    IF @cust_ledger = 0
        THROW 51002, 'Ledger not linked to the selected customer; posting aborted.', 1;

    SELECT @branch_ledger = ISNULL(branches2ledgers,0) FROM dbo.TBL_BRANCH WHERE row_id = @branch_id;
    SELECT @pay_mode_ref  = elm_ref FROM dbo.tbl_app_list_elm WHERE row_id = @pay_mode;

    DECLARE @own_tran bit = 0;
    IF @@TRANCOUNT = 0 BEGIN BEGIN TRANSACTION; SET @own_tran = 1; END

    BEGIN TRY

        /*============================================ settlement of on-account
          Same result as the original cursor, without the cursor: allocate the
          received total across the on-account rows in row_id order, capped at
          each row's remaining balance.
        ====================================================================*/
        UPDATE dbo.tbl_payment_on_account_details
           SET settled_amount = 0
         WHERE on_account_details2payment_head = @nRowId;

        DECLARE @to_settle decimal(19,4) =
            (SELECT ISNULL(SUM(CONVERT(decimal(19,4), ISNULL(recd_amt,0))),0)
             FROM dbo.TBL_PAYMENT_DET WHERE paydet2pay_head = @nRowId);

        ;WITH a AS (
            SELECT row_id,
                   avail   = CASE WHEN CONVERT(decimal(19,4),ISNULL(balance_amount,0)) < 0 THEN 0
                                  ELSE CONVERT(decimal(19,4),ISNULL(balance_amount,0)) END,
                   run_before = ISNULL(SUM(CASE WHEN CONVERT(decimal(19,4),ISNULL(balance_amount,0)) < 0 THEN 0
                                                ELSE CONVERT(decimal(19,4),ISNULL(balance_amount,0)) END)
                                       OVER (ORDER BY row_id ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING), 0)
            FROM   dbo.tbl_payment_on_account_details
            WHERE  on_account_details2payment_head = @nRowId
        )
        UPDATE d
           SET settled_amount =
                 CASE WHEN @to_settle - a.run_before <= 0 THEN 0
                      WHEN @to_settle - a.run_before >= a.avail THEN a.avail
                      ELSE @to_settle - a.run_before END
        FROM   dbo.tbl_payment_on_account_details d
        JOIN   a ON a.row_id = d.row_id;

        SELECT @total = ISNULL(SUM(CONVERT(decimal(19,4), ISNULL(recd_amt,0)))
                             + SUM(CONVERT(decimal(19,4), ISNULL(tds,0)))
                             + SUM(CONVERT(decimal(19,4), ISNULL(deduction,0))), 0),
               @tds   = ISNULL(SUM(CONVERT(decimal(19,4), ISNULL(tds,0))),0),
               @ded   = ISNULL(SUM(CONVERT(decimal(19,4), ISNULL(deduction,0))),0)
        FROM   dbo.TBL_PAYMENT_DET WHERE paydet2pay_head = @nRowId;

        -- net_pay recomputed in decimal, then persisted in decimal
        SET @net_pay =
            ISNULL((SELECT SUM(CONVERT(decimal(19,4), ISNULL(recd_amt,0)))
                    FROM dbo.TBL_PAYMENT_DET WHERE paydet2pay_head = @nRowId), 0)
          - ISNULL((SELECT SUM(CONVERT(decimal(19,4), ISNULL(settled_amount,0)))
                    FROM dbo.tbl_payment_on_account_details
                    WHERE on_account_details2payment_head = @nRowId), 0);

        IF @net_pay < 0 SET @net_pay = 0;

        UPDATE dbo.TBL_PAYMENT_HEAD SET net_pay = @net_pay WHERE row_id = @nRowId;

        IF @total = 0 AND NOT (@on_account = 1 AND @on_account_amt > 0)
        BEGIN
            IF @own_tran = 1 COMMIT TRANSACTION;
            RETURN 0;
        END

        /*==================================================== main payment ===*/
        DECLARE @lines dbo.LGT_VoucherLine;
        SET @line = 0;

        -- DEBIT the party for what is being settled
        SET @line = @line + 1;
        INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
        VALUES (@line, @cust_ledger, 'DR', @net_pay + @tds + @ded, 'Payment to party');

        /*  References against the bills being paid.  The original built these
            as a separate INSERT ... SELECT after the fact; here they ride on
            the party line, so the framework creates them in the same
            transaction or not at all.

            NOTE: the framework attaches at most one reference per line.  Where
            a payment settles several bills, the party debit is split into one
            line per bill so every bill keeps its own reference.  That is what
            closes the 1,217 missing references.                              */
        DELETE FROM @lines;
        SET @line = 0;

        INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration,
                            reference_id, reference_date, reference_type, party_id, ref_from_doc)
        SELECT  ROW_NUMBER() OVER (ORDER BY d.paydet2refrence),
                @cust_ledger, 'DR',
                CONVERT(decimal(19,4), ISNULL(d.recd_amt,0) + ISNULL(d.deduction,0) + ISNULL(d.tds,0)),
                'Payment against ' + ISNULL(ch.referenceid,''),
                ch.referenceid, @bill_date, @AGAINST_REF, @cust_id, 'PAYMENT'
        FROM    dbo.TBL_PAYMENT_DET d
        JOIN    dbo.[TBL_REFERENCE ] ch ON ch.row_id = d.paydet2refrence
        WHERE   d.paydet2pay_head = @nRowId
          AND   ISNULL(d.recd_amt,0) + ISNULL(d.deduction,0) + ISNULL(d.tds,0) <> 0;

        SELECT @line = ISNULL(MAX(line_no),0) FROM @lines;

        /*  Reconcile the per-bill lines against what is actually being paid.

            @net_pay is net of on-account settlement, so it can legitimately be
            SMALLER than the sum of the bill lines.  The earlier version only
            handled the shortfall in one direction and would have produced an
            unbalanced entry the other way.                                    */
        DECLARE @party_total decimal(19,4) = @net_pay + @tds + @ded;
        DECLARE @referenced  decimal(19,4) = (SELECT ISNULL(SUM(amount),0) FROM @lines);
        DECLARE @gap         decimal(19,4) = @party_total - @referenced;

        IF @gap > 0.0001
        BEGIN
            -- paying more than the bills account for: the remainder is unallocated
            SET @line = @line + 1;
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            VALUES (@line, @cust_ledger, 'DR', @gap, 'Payment - unallocated');
        END
        ELSE IF @gap < -0.0001
        BEGIN
            -- bills exceed the payable amount: settle it against the party as a
            -- credit rather than letting the voucher go out of balance
            SET @line = @line + 1;
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            VALUES (@line, @cust_ledger, 'CR', -@gap, 'Payment - settled on account');
        END

        -- CREDIT cash or bank
        IF @net_pay > 0
        BEGIN
            DECLARE @pay_from int = CASE WHEN @bank_ledger = 0 THEN @branch_ledger ELSE @bank_ledger END;
            IF ISNULL(@pay_from,0) = 0
                THROW 51003, 'Branch/bank ledger is not linked; posting aborted.', 1;

            SET @line = @line + 1;
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            VALUES (@line, @pay_from, 'CR', @net_pay,
                    CASE WHEN @bank_ledger = 0 THEN 'Paid in cash' ELSE 'Paid by bank' END);
        END

        -- CREDIT deduction
        IF @ded > 0
        BEGIN
            DECLARE @ded_ledger int =
                (SELECT TOP 1 ISNULL(chrg_expenses2ledger,0) FROM dbo.TBL_CHRG_HEAD
                 WHERE chrg_code IN ('@DED','@DCT'));
            IF ISNULL(@ded_ledger,0) = 0
                THROW 51004, 'Deduction charge head is not linked to a ledger.', 1;
            SET @line = @line + 1;
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            VALUES (@line, @ded_ledger, 'CR', @ded, 'Deduction');
        END

        -- CREDIT TDS
        IF @tds > 0
        BEGIN
            DECLARE @tds_ledger int =
                (SELECT TOP 1 ISNULL(chrg_expenses2ledger,0) FROM dbo.TBL_CHRG_HEAD WHERE chrg_code = '@TDS');
            IF ISNULL(@tds_ledger,0) = 0
                THROW 51005, 'TDS charge head is not linked to a ledger.', 1;
            SET @line = @line + 1;
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            VALUES (@line, @tds_ledger, 'CR', @tds, 'TDS');
        END

        DECLARE @remarks varchar(max) =
                'Payment NO.-' + ISNULL(@bill_no,'') + ',' + ISNULL(@pay_mode_ref,'')
              + ' , ISSUED TO ' + ISNULL(@cust_name,'');

        SELECT @reference_ids = STUFF((
            SELECT ',' + ISNULL(r.referenceid,'')
            FROM dbo.TBL_PAYMENT_DET d
            JOIN dbo.[TBL_REFERENCE ] r ON r.row_id=d.paydet2refrence
            WHERE d.paydet2pay_head=@nRowId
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
             @voucher_type_id  = @vt_payment,
             @doc_num          = @bill_no,
             @posting_purpose  = 'PAYMENT',
             @source_detail_id = 0,
             @branch_id        = @branch_id,
             @dept_id          = @bus_dept,
             @bus_acc_id       = @bus_acc,
             @user_id          = @user_id,
             @vch_date         = @bill_date,
             @remarks          = @remarks,
             @series_id        = @series_id,
             @on_existing      = 'AUTO',
             @caller           = 'lgt_sp_account_posting_payment',
             @vmaster_row_id   = @vmaster_id OUTPUT;
        END;

        /*============================================ on-account voucher =====*/
        IF @on_account = 1 AND @on_account_amt > 0
        BEGIN
            DECLARE @oa_ledger int =
                CASE WHEN @pay_mode = @CASH_MODE THEN @branch_ledger ELSE @bank_ledger END;
            IF ISNULL(@oa_ledger,0) = 0
                THROW 51006, 'Branch/bank ledger for the on-account entry is not linked.', 1;

            DECLARE @loa dbo.LGT_VoucherLine;
            INSERT INTO @loa (line_no, ledger_id, dr_cr, amount, narration,
                              reference_id, reference_date, reference_type, party_id, ref_from_doc)
            VALUES (1, @cust_ledger, 'DR', @on_account_amt, 'On account',
                    @bill_no, @bill_date, @ONACCOUNT_REF, @cust_id, 'PAYMENT'),
                   (2, @oa_ledger,   'CR', @on_account_amt, 'On account', NULL, NULL, NULL, NULL, NULL);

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
                 @voucher_type_id  = @vt_payment,
                 @doc_num          = @bill_no,
                 @posting_purpose  = 'ONACCOUNT',   -- distinct purpose: the original
                 @source_detail_id = 0,             -- posted this as a second voucher
                 @branch_id        = @branch_id,    -- with the SAME key, which the
                 @dept_id          = @bus_dept,     -- new unique index would reject
                 @bus_acc_id       = @bus_acc,
                 @user_id          = @user_id,
                 @vch_date         = @bill_date,
                 @remarks          = @remarks,
                 @series_id        = @series_id,
                 @on_existing      = 'AUTO',
                 @caller           = 'lgt_sp_account_posting_payment',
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
