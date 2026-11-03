/*==============================================================================
  MIGRATED: lgt_sp_account_posting_settlement_purchase

  RISK: MEDIUM.  TBL_Settlement_Head holds 8,491 rows, but _f_obj_id = 273 has
  produced only 4 vouchers - so the procedure runs often and posts rarely
  (it only posts when hamali + ddr <> 0).

  DEFECTS IN THE ORIGINAL
  ---------------------------------------------------------------------------
  1. NO TRANSACTION, no XACT_ABORT.  Posts up to three lines with nothing
     tying them together.

  2. "set @cramt = sum(@DDRAMOUNT + @HAMALIAMT)" - SUM() over two scalars.
     Legal but meaningless; it just returns the sum of the two variables.
     Replaced with plain addition.

  3. The credit line posts even when @cramt is 0, and both debit lines are
     conditional (IF @HAMALIAMT > 0 / IF @DDRAMOUNT > 0).  If both are zero
     the outer IF prevents entry - but if one is NEGATIVE and the other
     positive such that the total is non-zero, the negative side is skipped
     and the voucher cannot balance.

  4. Reads TBL_settlement_detail and every lookup WITH (NOLOCK), including
     the amounts being posted.

  5. vch_belongs2fin_year is hard-coded to 0 in the INSERT - every voucher
     this procedure has ever written carries financial year 0.  The framework
     now resolves it from the settlement date.

  6. @LoginBranchID is an INPUT parameter but is immediately OVERWRITTEN from
     TBL_Settlement_Head before it is used - so the caller's value is silently
     discarded.  Preserved (the header value is the correct one) but worth
     knowing the parameter does nothing.

  7. A "VoucherPosting:" label is declared and never jumped to; dead code.

  ACCOUNTING (unchanged)
  ---------------------------------------------------------------------------
      DEBIT   hamali expense ledger (@HML)      hamali total
      DEBIT   ddr expense ledger    (@DDR)      ddr total
      CREDIT  godown or branch cash ledger      hamali + ddr

  No references: this posts to expense and cash ledgers, not to a party.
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
   OR OBJECT_ID('dbo.lgt_sp_cancel_posting') IS NULL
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

CREATE OR ALTER PROCEDURE dbo.lgt_sp_account_posting_settlement_purchase
(
    @settHead       int,
    @isNew          bit,
    @LoginBranchID  int,
    @finYearID      varchar(4)   = NULL,
    @sJsonEntity    varchar(max) = NULL,
    @LoginGodownId  int          = NULL
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OBJ_ID int = 273;

    DECLARE @hamali decimal(19,4), @ddr decimal(19,4), @total decimal(19,4),
            @sett_date datetime2, @sett_no varchar(20),
            @branch_id int, @bus_acc int, @dept int, @user_id int,
            @hamali_ledger int, @ddr_ledger int, @credit_ledger int = 0,
            @vt_payment int, @doc_type int, @gc_list varchar(max) = '',
            @vmaster_id int, @line int = 0;

    ------------------------------------------------------------------ source
    SELECT  @hamali = CONVERT(decimal(19,4), ISNULL(SUM(ISNULL(hamali_amount,0)),0)),
            @ddr    = CONVERT(decimal(19,4), ISNULL(SUM(ISNULL(ddr_amount,0)),0))
    FROM    dbo.TBL_settlement_detail          -- no NOLOCK: this is the money
    WHERE   set_for2st_head = @settHead;

    SET @total = @hamali + @ddr;               -- was SUM() over two scalars

    SELECT  @sett_date = create_dt,
            @branch_id = set_createdby2branch,
            @bus_acc   = set_createdfor2bus_acc,
            @dept      = set_createdfor2bus_dept,
            @user_id   = set_createdby2user,
            @sett_no   = settlement_no
    FROM    dbo.TBL_Settlement_Head
    WHERE   row_id = @settHead;

    IF @@ROWCOUNT = 0      THROW 51001, 'Settlement not found.', 1;
    IF @sett_date IS NULL  THROW 51002, 'Settlement date is missing.', 1;

    IF @total = 0
    BEGIN
        DECLARE @cancelled int,@reversed int;
        EXEC dbo.lgt_sp_cancel_posting
             @source_obj_id=@OBJ_ID,@source_row_id=@settHead,
             @reason='Settlement purchase charges removed during repost.',
             @user_id=@user_id,@posting_purpose='SETTLEMENT',@source_detail_id=0,
             @cancelled=@cancelled OUTPUT,@reversed=@reversed OUTPUT;
        RETURN 0;
    END

    SELECT @vt_payment = row_id FROM dbo.TBL_VOUCHERTYPE      WHERE vt_name = 'Payment';
    SELECT @doc_type   = row_id FROM dbo.TBL_DOCUMENT_TYPES   WHERE doc_type = 'set';

    ------------------------------------------------------------------ ledgers
    SELECT @hamali_ledger = chrg_expenses2ledger FROM dbo.tbl_chrg_head WHERE chrg_code = '@HAM';
    SELECT @ddr_ledger    = chrg_expenses2ledger FROM dbo.tbl_chrg_head WHERE chrg_code = '@DDR';

    -- godown-wise cash ledger, falling back to the branch ledger
    IF ISNULL((SELECT TRY_CONVERT(int, def_value) FROM dbo.tbl_app_config_var
               WHERE var_name = 'LGT_IS_GODOWNWISE_CASHLEDGER'), 0) = 1
        SELECT TOP 1 @credit_ledger = ISNULL(branches2ledgers,0)
        FROM   dbo.tbl_branch WHERE row_id = @LoginGodownId;

    IF ISNULL(@credit_ledger,0) = 0
        SELECT TOP 1 @credit_ledger = ISNULL(branches2ledgers,0)
        FROM   dbo.tbl_branch WHERE row_id = @branch_id;

    IF ISNULL(@credit_ledger,0) = 0
        THROW 51003, 'No cash ledger is linked to the godown or branch.', 1;

    -- LR list for the remark
    SELECT @gc_list = COALESCE(@gc_list + ', ', '') + lh.lr_id
    FROM   dbo.TBL_settlement_detail cds
    JOIN   dbo.TBL_LR_HEAD lh ON lh.row_id = cds.lr2lr_head
    WHERE  cds.set_for2st_head = @settHead
      AND (ISNULL(cds.hamali_amount,0) <> 0 OR ISNULL(cds.ddr_amount,0) <> 0);

    /*====================================================================
      Build the entry.  Both debit sides are emitted whenever non-zero, so a
      negative component can no longer be silently dropped.
    ====================================================================*/
    DECLARE @lines dbo.LGT_VoucherLine;

    IF @hamali <> 0
    BEGIN
        IF ISNULL(@hamali_ledger,0) = 0 THROW 51004, 'Charge head @HML has no expense ledger.', 1;
        SET @line = @line + 1;
        INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
        VALUES (@line, @hamali_ledger, 'DR', @hamali, 'Hamali');
    END

    IF @ddr <> 0
    BEGIN
        IF ISNULL(@ddr_ledger,0) = 0 THROW 51005, 'Charge head @DDR has no expense ledger.', 1;
        SET @line = @line + 1;
        INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
        VALUES (@line, @ddr_ledger, 'DR', @ddr, 'DDR');
    END

    SET @line = @line + 1;
    INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
    VALUES (@line, @credit_ledger, 'CR', @total, 'Settlement paid');

    DECLARE @remarks varchar(max) =
            ' Settlement no ' + ISNULL(@sett_no,'') + ' Lrno : ' + ISNULL(@gc_list,'');

    DECLARE @series_id varchar(50);
    EXEC dbo.lgt_sp_GetSeriesNumber @branch_id,@series_id OUTPUT;

    DECLARE @own_tran bit=0;
    IF @@TRANCOUNT=0 BEGIN BEGIN TRANSACTION; SET @own_tran=1; END

    BEGIN TRY

    IF EXISTS (SELECT 1 FROM @lines)
    BEGIN
        EXEC dbo.lgt_sp_post_voucher @lines            = @lines,
         @source_obj_id    = @OBJ_ID,
         @source_row_id    = @settHead,
         @voucher_type_id  = @vt_payment,
         @doc_num          = @sett_no,
         @posting_purpose  = 'SETTLEMENT',
         @source_detail_id = 0,
         @branch_id        = @branch_id,
         @dept_id          = @dept,
         @bus_acc_id       = @bus_acc,
         @user_id          = @user_id,
         @vch_date         = @sett_date,   -- fin year now resolved from this,
         @vch_doc_type_id  = @doc_type,    -- instead of being hard-coded to 0
         @remarks          = @remarks,
         @series_id        = @series_id,
         @on_existing      = 'AUTO',
         @caller           = 'lgt_sp_account_posting_settlement_purchase',
         @vmaster_row_id   = @vmaster_id OUTPUT;
    END;

        UPDATE dbo.TBL_VMASTER SET APIEntry=0 WHERE row_id=@vmaster_id;
        IF @own_tran=1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @own_tran=1 AND @@TRANCOUNT>0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

SET NOEXEC OFF;   -- release the preflight guard
GO
