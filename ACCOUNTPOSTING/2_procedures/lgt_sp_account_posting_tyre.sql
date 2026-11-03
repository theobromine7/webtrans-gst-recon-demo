/*==============================================================================
  MIGRATED: lgt_sp_account_posting_tyre

  RISK: MINIMAL.  TBL_Tyre_Inventory_Head holds 3 rows.

  DEFECTS IN THE ORIGINAL
  ---------------------------------------------------------------------------
  1. The SECOND [TBL_REFERENCE ] insert passes @voucher_detail_row_id_cr where
     it should pass @voucher_detail_row_id_dr.  The debit line therefore never
     got a reference and the credit line got two.
  2. That second reference also omitted party2Buscust, so it could never be
     matched to a party.
  3. A stray "SELECT * FROM TBL_Tyre_Inventory_Head" returned a debug result
     set to the caller on EVERY posting - any client reading the first result
     set got the wrong data.
  4. Financial year resolved with GETDATE() rather than the invoice date, so
     an invoice posted after year end landed in the wrong financial year.
  5. It looked up 'GRN_PURCHASE_AUTHORISED' in the TRANS_ADV_TYPE app list,
     which did not exist - so it silently wrote NULL to Trans_type2app_list on
     every posting.  06_guardrails.sql creates that list.

  ACCOUNTING (unchanged)
  ---------------------------------------------------------------------------
      CREDIT  vendor ledger                grand_total   + NEW reference
      DEBIT   branch cash (CASH mode) or the tyre bank ledger

  NOTE: there is a SECOND tyre posting path outside this procedure -
  LGT_SP_TYRE_POSTING_AUTHORISED, last modified 2026-08-03.  Confirm which one
  the application actually calls before deploying this.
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

CREATE OR ALTER PROCEDURE dbo.lgt_sp_account_posting_tyre
(
    @Tyre_row_id int
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    ---------------------------------------------------------------- constants
    DECLARE @CASH_MODE   int = 268435632,
            @NEW_REF     int = 268435682,
            @BUS_ACC     int = 268435457,
            @BUS_DEPT    int = 268435502,
            @VTYPE_PURCH int = 268435461,
            @DOCTYPE     int = 268435547,
            @OBJ_ID      int = 431;

    ------------------------------------------------------------- source data
    DECLARE @amount        decimal(19,4),
            @invoice_date  datetime2,
            @tyre_inv_no   varchar(100),
            @branch_id     int,
            @user_id       int,
            @vendor_id     int,
            @vendor_name   nvarchar(1000),
            @create_date   datetime2,
            @pay_mode      int,
            @bank_ledger   int,
            @trans_type    int,
            @vendor_ledger int,
            @branch_ledger int,
            @debit_ledger  int,
            @vmaster_id    int;

    SELECT  @amount       = CONVERT(decimal(19,4), ISNULL(grand_total, 0)),
            @invoice_date = invoice_date,
            @tyre_inv_no  = tyre_inv_number,
            @branch_id    = createdby_branch,
            @user_id      = ISNULL(create_user, modify_user),
            @vendor_id    = vendor,
            @create_date  = create_date,
            @pay_mode     = ISNULL(payment_mode2app_elm, 0),
            @bank_ledger  = tyre2ledgers
    FROM    dbo.TBL_Tyre_Inventory_Head
    WHERE   row_id = @Tyre_row_id;

    IF @@ROWCOUNT = 0
        THROW 51001, 'Tyre invoice not found.', 1;

    IF @amount <= 0
        THROW 51002, 'Invalid tyre invoice amount.', 1;

    IF @invoice_date IS NULL
        THROW 51003, 'Tyre invoice date is missing.', 1;

    ------------------------------------------------------------------ ledgers
    SELECT @vendor_ledger = bus_cust_ledger2ledgers, @vendor_name = cust_name
    FROM   dbo.tbl_bus_cust WHERE row_id = @vendor_id;

    IF @vendor_ledger IS NULL
        THROW 51004, 'Vendor is not linked to a ledger.', 1;

    SELECT @branch_ledger = ISNULL(branches2ledgers, 0)
    FROM   dbo.TBL_BRANCH WHERE row_id = @branch_id;

    IF ISNULL(@branch_ledger, 0) = 0
        THROW 51005, 'Branch is not linked to a ledger.', 1;

    SET @debit_ledger = CASE WHEN @pay_mode = @CASH_MODE THEN @branch_ledger ELSE @bank_ledger END;

    -- Ledger existence is re-checked by the framework; these THROWs simply
    -- give the user a message in their own language instead of a generic one.
    IF @debit_ledger IS NULL OR @debit_ledger = 0
        THROW 51006, 'No debit ledger could be determined for this payment mode.', 1;

    -- The original looked up GRN_PURCHASE_AUTHORISED here and wrote it to
    -- Trans_type2app_list.  That column now carries the posting purpose, which
    -- the framework resolves from @posting_purpose - so the lookup is gone.
    -- (It never worked anyway: the TRANS_ADV_TYPE list did not exist, so it
    --  returned NULL on every posting.)

    /*======================================================================
      Build the accounting entry.

      Purchase of tyres on credit:
          CR   vendor              (we now owe the vendor)
          DR   bank / branch cash  (the asset side)

      The vendor line carries the reference so the payable can be settled
      later.  The bank/cash line does not need one.
    ======================================================================*/
    DECLARE @lines dbo.LGT_VoucherLine;

    -- EXEC parameter values must be a literal or a variable - never an
    -- expression - so the remark is built here.
    DECLARE @remarks varchar(max) =
            'TYRE NO.- ' + ISNULL(@tyre_inv_no,'')
          + ', VENDOR NAME : ' + ISNULL(@vendor_name,'');

    INSERT INTO @lines
          (line_no, ledger_id, dr_cr, amount, narration,
           reference_id, reference_date, reference_type, party_id, ref_from_doc)
    VALUES
          (1, @vendor_ledger, 'CR', @amount, 'Tyre purchase - vendor',
           @tyre_inv_no, @invoice_date, @NEW_REF, @vendor_id, 'TYRE'),

          (2, @debit_ledger,  'DR', @amount, 'Tyre purchase - payment',
           NULL, NULL, NULL, NULL, NULL);

    /*======================================================================
      Hand it over.  Everything below this point - transaction, locking,
      idempotency, id allocation, series number, balance check, ledger
      validation, sealing - is the framework's responsibility.
    ======================================================================*/
    IF EXISTS (SELECT 1 FROM @lines)
    BEGIN
        EXEC dbo.lgt_sp_post_voucher @lines            = @lines,
         @source_obj_id    = @OBJ_ID,
         @source_row_id    = @Tyre_row_id,
         @voucher_type_id  = @VTYPE_PURCH,
         @doc_num          = @tyre_inv_no,
         @posting_purpose  = 'TYRE_PURCHASE',   -- tyre posts one voucher only,
         @source_detail_id = 0,                 -- so no detail key is needed
         @branch_id        = @branch_id,
         @dept_id          = @BUS_DEPT,
         @bus_acc_id       = @BUS_ACC,
         @user_id          = @user_id,
         @vch_date         = @invoice_date,     -- NOT GETDATE(): the fin year
                                                -- must follow the invoice date
         @vch_doc_type_id  = @DOCTYPE,
         @remarks          = @remarks,
         @on_existing      = 'AUTO',            -- period lock decides whether an
                                                -- edit replaces in place or
                                                -- reverses and re-posts
         @caller           = 'lgt_sp_account_posting_tyre',
         @vmaster_row_id   = @vmaster_id OUTPUT;
    END;
END
GO

SET NOEXEC OFF;   -- release the preflight guard
GO
