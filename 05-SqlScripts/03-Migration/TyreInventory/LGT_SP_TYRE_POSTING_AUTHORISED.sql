IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE name = 'LGT_SP_TYRE_POSTING_AUTHORISED' 
      AND type = 'P'
)
DROP PROCEDURE LGT_SP_TYRE_POSTING_AUTHORISED;
GO

CREATE OR ALTER PROCEDURE dbo.LGT_SP_TYRE_POSTING_AUTHORISED
(
    @Tyre_row_id int
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF TYPE_ID('dbo.LGT_VoucherLine') IS NULL
       OR OBJECT_ID('dbo.lgt_sp_post_voucher','P') IS NULL
        THROW 51000, 'Account-posting framework is not installed. Deploy dbo.LGT_VoucherLine and dbo.lgt_sp_post_voucher first.', 1;

    DECLARE
        @amount            decimal(19,4),
        @invoice_date      datetime2,
        @tyre_invoice_no   varchar(100),
        @branch_id         int,
        @user_id           int,
        @vendor_id         int,
        @vendor_name       nvarchar(1000),
        @payment_mode      int,
        @bank_ledger       int,
        @vendor_ledger     int,
        @branch_ledger     int,
        @debit_ledger      int,
        @source_obj_id     int,
        @voucher_type_id   int,
        @document_type_id  int,
        @cash_mode_id      int,
        @new_reference_id  int,
        @business_account  int,
        @business_dept     int,
        @vmaster_row_id    int,
        @remarks           varchar(500)
		

    SELECT
        @amount          = CONVERT(decimal(19,4),ISNULL(grand_total,0)),
        @invoice_date    = invoice_date,
        @tyre_invoice_no = tyre_inv_number,
        @branch_id       = createdby_branch,
        @user_id         = ISNULL(create_user,modify_user),
        @vendor_id       = vendor,
        @payment_mode    = ISNULL(payment_mode2app_elm,0),
        @bank_ledger     = tyre2ledgers,
		
		@business_account  =  ISNULL(createdAccount,0),
		@business_dept  =  ISNULL(created2bus_dept,0)

    FROM dbo.TBL_Tyre_Inventory_Head
    WHERE row_id = @Tyre_row_id;

    IF @@ROWCOUNT = 0
        THROW 51001, 'Tyre invoice was not found.', 1;

    IF @amount <= 0
        THROW 51002, 'Tyre invoice amount must be greater than zero.', 1;

    IF @invoice_date IS NULL
        THROW 51003, 'Tyre invoice date is missing.', 1;

    IF NULLIF(LTRIM(RTRIM(ISNULL(@tyre_invoice_no,''))),'') IS NULL
        THROW 51004, 'Tyre invoice number is missing.', 1;

    IF ISNULL(@branch_id,0) = 0
        THROW 51005, 'Tyre invoice branch is missing.', 1;

    IF ISNULL(@vendor_id,0) = 0
        THROW 51006, 'Tyre invoice vendor is missing.', 1;

    SELECT
        @vendor_ledger = bus_cust_ledger2ledgers,
        @vendor_name   = cust_name
    FROM dbo.TBL_BUS_CUST
    WHERE row_id = @vendor_id;

    IF dbo.lgt_fn_ledger_exists(@vendor_ledger) = 0
        THROW 51007, 'Tyre vendor is not linked to a valid ledger.', 1;

    SET @branch_ledger = dbo.lgt_fn_branch_ledger(@branch_id);

    IF dbo.lgt_fn_ledger_exists(@branch_ledger) = 0
        THROW 51008, 'Tyre invoice branch is not linked to a valid ledger.', 1;

    SELECT TOP (1)
        @source_obj_id = tbl_id
    FROM dbo.TBL_NMS
    WHERE LOWER(LTRIM(RTRIM(name))) IN
          ('tyre_inventory_head','tbl_tyre_inventory_head')
    ORDER BY CASE WHEN LOWER(LTRIM(RTRIM(name))) = 'tyre_inventory_head' THEN 0 ELSE 1 END;

    -- Existing installations identify this source object as 431.
    SET @source_obj_id = ISNULL(@source_obj_id,431);

    SET @voucher_type_id  = dbo.lgt_fn_voucher_type('Purchase');
    SET @cash_mode_id     = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH');
    SET @new_reference_id = dbo.rwf_fn_getAppListElmRowId('REFERNCE_TYPE','NEWREFERENCE');
    SET @document_type_id = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','TYRE');

    SELECT TOP (1)
        @business_account = bus_acc_default,
        @business_dept    = bus_dept_default,
        @cash_mode_id     = paymode_cash
    FROM dbo.vw_lgt_constants;

    -- Preserve the identifiers used by the earlier authorised posting SP if
    -- the corresponding configurable values are unavailable in this database.
    SET @business_account = ISNULL(NULLIF(@business_account,0),268435457);
    SET @business_dept    = ISNULL(NULLIF(@business_dept,0),268435502);
    SET @document_type_id = ISNULL(NULLIF(@document_type_id,0),268435547);
    SET @cash_mode_id     = ISNULL(NULLIF(@cash_mode_id,0),268435632);
    SET @new_reference_id = ISNULL(NULLIF(@new_reference_id,0),268435682);

    IF ISNULL(@voucher_type_id,0) = 0
        THROW 51009, 'Purchase voucher type is missing.', 1;

    SET @debit_ledger =
        CASE WHEN @payment_mode = @cash_mode_id
             THEN @branch_ledger
             ELSE @bank_ledger
        END;

    IF dbo.lgt_fn_ledger_exists(@debit_ledger) = 0
        THROW 51010, 'Cash/bank debit ledger is missing or invalid for the selected payment mode.', 1;

    SET @remarks = CONCAT('TYRE NO.- ',@tyre_invoice_no,
                          ', VENDOR NAME : ',ISNULL(@vendor_name,''));

    DECLARE @lines dbo.LGT_VoucherLine;

    -- Vendor payable: the party line alone carries the NEW reference.
    INSERT INTO @lines
    (
        line_no, ledger_id, dr_cr, amount, narration,
        reference_id, reference_date, reference_type,
        party_id, ref_from_doc
    )
    VALUES
    (
        1, @vendor_ledger, 'CR', @amount, 'Tyre purchase - vendor',
        @tyre_invoice_no, @invoice_date, @new_reference_id,
        @vendor_id, 'TYRE'
    );

    -- Offset line. No second party reference is created on this line.
    INSERT INTO @lines
        (line_no, ledger_id, dr_cr, amount, narration)
    VALUES
        (2, @debit_ledger, 'DR', @amount, 'Tyre purchase - cash/bank');

    IF EXISTS (SELECT 1 FROM @lines)
    BEGIN
        EXEC dbo.lgt_sp_post_voucher
             @lines             = @lines,
             @source_obj_id     = @source_obj_id,
             @source_row_id     = @Tyre_row_id,
             @voucher_type_id   = @voucher_type_id,
             @doc_num           = @tyre_invoice_no,
             @posting_purpose   = 'TYRE_PURCHASE',
             @source_detail_id  = 0,
             @branch_id         = @branch_id,
             @dept_id           = @business_dept,
             @bus_acc_id        = @business_account,
             @user_id           = @user_id,
             @vch_date          = @invoice_date,
             @vch_doc_type_id   = @document_type_id,
             @remarks           = @remarks,
             @on_existing       = 'AUTO',
             @caller            = 'LGT_SP_TYRE_POSTING_AUTHORISED',
             @vmaster_row_id    = @vmaster_row_id OUTPUT;
    END;
END;
GO