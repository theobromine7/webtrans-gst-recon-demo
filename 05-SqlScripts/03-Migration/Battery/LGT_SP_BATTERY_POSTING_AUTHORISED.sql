IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE name = 'LGT_SP_BATTERY_POSTING_AUTHORISED' 
      AND type = 'P'
)
DROP PROCEDURE LGT_SP_BATTERY_POSTING_AUTHORISED;
GO

CREATE OR ALTER PROCEDURE dbo.LGT_SP_BATTERY_POSTING_AUTHORISED
(
    @Tyre_row_id int
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @amount            decimal(19,4),
        @igst              decimal(19,4),
        @cgst              decimal(19,4),
        @sgst              decimal(19,4),
        @ugst              decimal(19,4),
        @net_amount        decimal(19,4),
        @invoice_date      datetime2,
        @battery_no        varchar(100),
        @branch_id         int,
        @user_id           int,
        @vendor_id         int,
        @vendor_name       nvarchar(1000),
        @payment_mode      int,
        @bank_ledger       int,
        @vendor_ledger     int,
        @branch_ledger     int,
        @debit_ledger      int,
        @cash_mode         int,
        @new_reference     int,
        @source_obj_id     int,
        @purchase_vt       int,
        @business_account  int,
        @business_dept     int,
        @vmaster_row_id    int,
        @remarks           varchar(500);
		--@acc               INT,
  --      @dept              INT;

    SELECT
        @amount       = CONVERT(decimal(19,4),ISNULL(grand_total,0)),
        @igst         = CONVERT(decimal(19,4),ISNULL(igst,0)),
        @cgst         = CONVERT(decimal(19,4),ISNULL(cgst,0)),
        @sgst         = CONVERT(decimal(19,4),ISNULL(sgst,0)),
        @ugst         = CONVERT(decimal(19,4),ISNULL(ugst,0)),
        @invoice_date = invoice_date,
        @battery_no   = battery_id,
        @branch_id    = createdby_branch,
        @user_id      = ISNULL(create_user,modify_user),
        @vendor_id    = vendor,
        @payment_mode = ISNULL(payment_mode2app_elm,0),
        @bank_ledger  = battery2ledgers,
		@business_account  =  ISNULL(createdAccount,0),
		@business_dept  =  ISNULL(created2bus_dept,0)
    FROM dbo.TBL_Battery_Head
    WHERE row_id = @Tyre_row_id;

    IF @@ROWCOUNT = 0
        THROW 51301, 'Battery document was not found.', 1;
    IF @amount <= 0
        THROW 51302, 'Battery amount must be greater than zero.', 1;
    IF @invoice_date IS NULL
        THROW 51303, 'Battery invoice date is missing.', 1;
    IF NULLIF(LTRIM(RTRIM(ISNULL(@battery_no,''))),'') IS NULL
        THROW 51304, 'Battery document number is missing.', 1;

    SELECT @vendor_ledger = bus_cust_ledger2ledgers,
           @vendor_name = cust_name
    FROM dbo.TBL_BUS_CUST
    WHERE row_id = @vendor_id;

    IF dbo.lgt_fn_ledger_exists(@vendor_ledger) = 0
        THROW 51305, 'Battery vendor is not linked to a valid ledger.', 1;

    SET @branch_ledger = dbo.lgt_fn_branch_ledger(@branch_id);
    IF dbo.lgt_fn_ledger_exists(@branch_ledger) = 0
        THROW 51306, 'Battery branch is not linked to a valid ledger.', 1;

    SELECT TOP (1) @source_obj_id = tbl_id
    FROM dbo.TBL_NMS
    WHERE LOWER(LTRIM(RTRIM(name))) IN
          ('battery_head','tbl_battery_head','battery_inventory_head')
    ORDER BY CASE LOWER(LTRIM(RTRIM(name)))
                 WHEN 'battery_head' THEN 0
                 WHEN 'tbl_battery_head' THEN 1
                 ELSE 2 END;

    IF @source_obj_id IS NULL
        THROW 51307, 'Battery source object is not registered in TBL_NMS. Add the TBL_Battery_Head mapping before posting.', 1;

    SELECT TOP (1)
        @cash_mode        = paymode_cash,
        @new_reference    = ref_new,
        @business_account = bus_acc_default,
        @business_dept    = bus_dept_default
    FROM dbo.vw_lgt_constants;

    SET @cash_mode        = ISNULL(NULLIF(@cash_mode,0),268435632);
    SET @new_reference    = ISNULL(NULLIF(@new_reference,0),268435682);
    SET @business_account = ISNULL(NULLIF(@business_account,0),268435457);
    SET @business_dept    = ISNULL(NULLIF(@business_dept,0),268435502);
    SET @purchase_vt      = dbo.lgt_fn_voucher_type('Purchase');

    IF ISNULL(@purchase_vt,0) = 0
        THROW 51308, 'Purchase voucher type is missing.', 1;

    SET @debit_ledger = CASE WHEN @payment_mode = @cash_mode
                             THEN @branch_ledger ELSE @bank_ledger END;

    IF dbo.lgt_fn_ledger_exists(@debit_ledger) = 0
        THROW 51309, 'Battery cash/bank debit ledger is missing or invalid.', 1;

    SET @net_amount = @amount - (@igst + @cgst + @sgst + @ugst);
    IF @net_amount < 0
        THROW 51310, 'Battery tax total exceeds the document grand total.', 1;

    DECLARE @lines dbo.LGT_VoucherLine;

    INSERT INTO @lines
    (
        line_no, ledger_id, dr_cr, amount, narration,
        reference_id, reference_date, reference_type,
        party_id, ref_from_doc
    )
    VALUES
    (
        1,@vendor_ledger,'CR',@amount,'Battery purchase - vendor',
        @battery_no,@invoice_date,@new_reference,@vendor_id,'BATTERY'
    );

    IF @net_amount > 0
        INSERT INTO @lines (line_no,ledger_id,dr_cr,amount,narration)
        VALUES (2,@debit_ledger,'DR',@net_amount,'Battery purchase - cash/bank');

    DECLARE @tax table
    (
        tax_order int PRIMARY KEY,
        tax_code  varchar(10),
        amount    decimal(19,4)
    );

    INSERT INTO @tax (tax_order,tax_code,amount)
    VALUES (1,'@IGS',@igst),(2,'@CGS',@cgst),(3,'@SGS',@sgst),(4,'@UGS',@ugst);

    INSERT INTO @lines (line_no,ledger_id,dr_cr,amount,narration)
    SELECT 2 + ROW_NUMBER() OVER (ORDER BY t.tax_order),
           ch.chrg_expenses2ledger,'DR',t.amount,
           CONCAT('Battery purchase tax ',t.tax_code)
    FROM @tax t
    LEFT JOIN dbo.TBL_CHRG_HEAD ch ON ch.chrg_code = t.tax_code
    WHERE t.amount > 0;

    IF EXISTS (SELECT 1 FROM @lines WHERE ISNULL(ledger_id,0) = 0)
        THROW 51311, 'A battery tax charge is not mapped to an expense ledger.', 1;

    SET @remarks = CONCAT('BATTERY NO.- ',@battery_no,
                          ', VENDOR NAME : ',ISNULL(@vendor_name,''));

    IF EXISTS (SELECT 1 FROM @lines)
    BEGIN
        EXEC dbo.lgt_sp_post_voucher
             @lines             = @lines,
             @source_obj_id     = @source_obj_id,
             @source_row_id     = @Tyre_row_id,
             @voucher_type_id   = @purchase_vt,
             @doc_num           = @battery_no,
             @posting_purpose   = 'PURCHASE',
             @source_detail_id  = 0,
             @branch_id         = @branch_id,
             @dept_id           = @business_dept,
             @bus_acc_id        = @business_account,
             @user_id           = @user_id,
             @vch_date          = @invoice_date,
             @remarks           = @remarks,
             @on_existing       = 'AUTO',
             @caller            = 'LGT_SP_BATTERY_POSTING_AUTHORISED',
             @vmaster_row_id    = @vmaster_row_id OUTPUT;
    END;
END;
GO