IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_sp_extended_postsave_repair_receive') 
      AND type = 'P'
)
DROP PROCEDURE lgt_sp_extended_postsave_repair_receive;
GO

CREATE OR ALTER PROCEDURE dbo.lgt_sp_extended_postsave_repair_receive
(
    @Tyre_row_id int
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @amount             decimal(19,4),
        @discount           decimal(19,4),
        @voucher_date       datetime2,
        @document_no        varchar(100),
        @branch_id          int,
        @user_id            int,
        @vendor_id          int,
        @vendor_name        nvarchar(1000),
        @payment_mode       int,
        @bank_ledger        int,
        @vendor_ledger      int,
        @branch_ledger      int,
        @credit_ledger      int,
        @discount_ledger    int,
        @cash_mode          int,
        @credit_mode        int,
        @new_reference      int,
        @source_obj_id      int,
        @purchase_vt        int,
        @business_account   int,
        @business_dept      int,
        @approval_status    int,
        @cheque_no          varchar(100),
        @cheque_date        datetime2,
        @vmaster_row_id     int,
        @remarks            varchar(500)
		

    SELECT
        @amount        = CONVERT(decimal(19,4),ISNULL(final_grand_amount,0)),
        @discount      = CONVERT(decimal(19,4),ISNULL(total_discount,0)),
        @voucher_date  = reprec_date,
        @document_no   = reprec_id,
        @branch_id     = createdByBranch,
        @user_id       = ISNULL(updatedByUser,createdByUser),
        @vendor_id     = repair_rec_head2bus_cust,
        @payment_mode  = ISNULL(payment_mode2app_elm,0),
        @bank_ledger   = chq_bank2ledgers,
        @cheque_no     = trans_no,
        @cheque_date   = chq_dt,
		@business_account  =  ISNULL(createdAccount,0),
		@business_dept  =  ISNULL(createdDept,0)
    FROM dbo.TBL_REPAIR_RECEIVE_HEAD
    WHERE row_id = @Tyre_row_id;

    IF @@ROWCOUNT = 0
        THROW 51401, 'Repair Receive document was not found.', 1;
    IF @amount <= 0
        THROW 51402, 'Repair Receive amount must be greater than zero.', 1;
    IF @voucher_date IS NULL
        THROW 51403, 'Repair Receive date is missing.', 1;
    IF NULLIF(LTRIM(RTRIM(ISNULL(@document_no,''))),'') IS NULL
        THROW 51404, 'Repair Receive document number is missing.', 1;

    SELECT @vendor_ledger = bus_cust_ledger2ledgers,
           @vendor_name = cust_name
    FROM dbo.TBL_BUS_CUST
    WHERE row_id = @vendor_id;

    SET @branch_ledger = dbo.lgt_fn_branch_ledger(@branch_id);
    IF dbo.lgt_fn_ledger_exists(@branch_ledger) = 0
        THROW 51405, 'Repair Receive branch is not linked to a valid ledger.', 1;

    SELECT TOP (1) @source_obj_id = tbl_id
    FROM dbo.TBL_NMS
    WHERE LOWER(LTRIM(RTRIM(name))) IN
          ('repair_receive_head','tbl_repair_receive_head')
    ORDER BY CASE WHEN LOWER(LTRIM(RTRIM(name)))='repair_receive_head' THEN 0 ELSE 1 END;

    SET @source_obj_id = ISNULL(@source_obj_id,444);

    SELECT TOP (1)
        @cash_mode        = paymode_cash,
        @new_reference    = ref_new,
        @business_account = bus_acc_default,
        @business_dept    = bus_dept_default
    FROM dbo.vw_lgt_constants;

    SET @cash_mode        = ISNULL(NULLIF(@cash_mode,0),268435632);
    SET @credit_mode      = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');
    SET @new_reference    = ISNULL(NULLIF(@new_reference,0),268435682);
    SET @business_account = ISNULL(NULLIF(@business_account,0),268435457);
    SET @business_dept    = ISNULL(NULLIF(@business_dept,0),268435502);
    SET @purchase_vt      = dbo.lgt_fn_voucher_type('Purchase');
    SET @approval_status  = dbo.rwf_fn_getAppListElmRowId('APPROVAL_STATUS','VCH_APPROVAL_L2');

    IF ISNULL(@purchase_vt,0) = 0
        THROW 51406, 'Purchase voucher type is missing.', 1;

    SET @credit_ledger = CASE WHEN @payment_mode = @cash_mode THEN @branch_ledger
                              WHEN @payment_mode = @credit_mode THEN @vendor_ledger
                              ELSE @bank_ledger END;

    IF dbo.lgt_fn_ledger_exists(@credit_ledger) = 0
        THROW 51407, 'Repair Receive vendor/cash/bank credit ledger is missing or invalid.', 1;

    IF @payment_mode = @credit_mode AND dbo.lgt_fn_ledger_exists(@vendor_ledger) = 0
        THROW 51408, 'Repair Receive vendor is not linked to a valid ledger.', 1;

    DECLARE @category_amount table
    (
        ledger_id int,
        amount    decimal(19,4)
    );

    INSERT INTO @category_amount (ledger_id,amount)
    SELECT cm.category2ledger,
           CONVERT(decimal(19,4),SUM(ISNULL(d.grand_amount,0)) + SUM(ISNULL(d.discount,0)))
    FROM dbo.TBL_REPAIR_RECEIVE_Detail d
    LEFT JOIN dbo.tbl_item_purchase ip ON ip.row_id = d.row_id2item_master
    LEFT JOIN dbo.tbl_category_master cm ON cm.row_id = ip.ITEM_CATEGORY_ID
    WHERE d.row_id2rpr_rcv_head = @Tyre_row_id
    GROUP BY cm.category2ledger
    HAVING SUM(ISNULL(d.grand_amount,0)) + SUM(ISNULL(d.discount,0)) > 0;

    IF NOT EXISTS (SELECT 1 FROM @category_amount)
        THROW 51409, 'Repair Receive has no positive category-ledger amount to post.', 1;

    IF EXISTS
       (SELECT 1 FROM @category_amount ca
        WHERE dbo.lgt_fn_ledger_exists(ca.ledger_id) = 0)
        THROW 51410, 'A Repair Receive item category is not linked to a valid ledger.', 1;

    IF EXISTS
       (SELECT 1 FROM @category_amount ca
        JOIN dbo.TBL_BUS_CUST bc ON bc.bus_cust_ledger2ledgers = ca.ledger_id)
        THROW 51411, 'A Repair Receive category ledger is also linked to a party. Correct the category ledger mapping before posting.', 1;

    DECLARE @lines dbo.LGT_VoucherLine;

    IF @payment_mode = @credit_mode
    BEGIN
        INSERT INTO @lines
        (
            line_no,ledger_id,dr_cr,amount,narration,
            reference_id,reference_date,reference_type,party_id,ref_from_doc
        )
        VALUES
        (
            1,@credit_ledger,'CR',@amount,'Repair Receive - vendor',
            @document_no,@voucher_date,@new_reference,@vendor_id,'REPAIR_RECEIVE'
        );
    END
    ELSE
    BEGIN
        INSERT INTO @lines (line_no,ledger_id,dr_cr,amount,narration)
        VALUES (1,@credit_ledger,'CR',@amount,'Repair Receive - cash/bank');
    END;

    IF @discount > 0
    BEGIN
        SET @discount_ledger = dbo.lgt_fn_app_var_int('LGT_DISCOUNT_LEDGER');
        IF dbo.lgt_fn_ledger_exists(@discount_ledger) = 0
            THROW 51412, 'LGT_DISCOUNT_LEDGER is missing or does not identify a valid ledger.', 1;

        INSERT INTO @lines (line_no,ledger_id,dr_cr,amount,narration)
        VALUES (2,@discount_ledger,'CR',@discount,'Repair Receive discount');
    END;

    DECLARE @base_line int = ISNULL((SELECT MAX(line_no) FROM @lines),0);
    INSERT INTO @lines (line_no,ledger_id,dr_cr,amount,narration)
    SELECT @base_line + ROW_NUMBER() OVER (ORDER BY ledger_id),
           ledger_id,'DR',amount,'Repair Receive category'
    FROM @category_amount;

    DECLARE @debit_total decimal(19,4), @credit_total decimal(19,4);
    SELECT @debit_total = SUM(CASE WHEN dr_cr='DR' THEN amount ELSE 0 END),
           @credit_total = SUM(CASE WHEN dr_cr='CR' THEN amount ELSE 0 END)
    FROM @lines;

    IF ABS(ISNULL(@debit_total,0)-ISNULL(@credit_total,0)) > 0.0001
    BEGIN
        DECLARE @balance_error varchar(500) = CONCAT(
            'Repair Receive entry does not balance. Debit=',ISNULL(@debit_total,0),
            ', Credit=',ISNULL(@credit_total,0),
            '. Check final amount, discount, and category totals.');
        THROW 51413, @balance_error, 1;
    END;

    SET @remarks = CONCAT('Repair Rec NO.- ',@document_no,
                          ', VENDOR NAME : ',ISNULL(@vendor_name,''));

    DECLARE @own_transaction bit = 0;
    IF @@TRANCOUNT = 0
    BEGIN
        BEGIN TRANSACTION;
        SET @own_transaction = 1;
    END;

    BEGIN TRY
        IF EXISTS (SELECT 1 FROM @lines)
        BEGIN
            EXEC dbo.lgt_sp_post_voucher
                 @lines             = @lines,
                 @source_obj_id     = @source_obj_id,
                 @source_row_id     = @Tyre_row_id,
                 @voucher_type_id   = @purchase_vt,
                 @doc_num           = @document_no,
                 @posting_purpose   = 'PURCHASE',
                 @source_detail_id  = 0,
                 @branch_id         = @branch_id,
                 @dept_id           = @business_dept,
                 @bus_acc_id        = @business_account,
                 @user_id           = @user_id,
                 @vch_date          = @voucher_date,
                 @remarks           = @remarks,
                 @chq_no            = @cheque_no,
                 @chq_date          = @cheque_date,
                 @on_existing       = 'AUTO',
                 @caller            = 'lgt_sp_extended_postsave_repair_receive',
                 @vmaster_row_id    = @vmaster_row_id OUTPUT;
        END;

        UPDATE dbo.TBL_VMASTER
           SET vmaster_Approval2user     = @user_id,
               Vmaster_Approval2app_elm = @approval_status,
               Approval_dt               = SYSDATETIME()
        WHERE row_id = @vmaster_row_id;

        IF @own_transaction = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @own_transaction = 1 AND XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO