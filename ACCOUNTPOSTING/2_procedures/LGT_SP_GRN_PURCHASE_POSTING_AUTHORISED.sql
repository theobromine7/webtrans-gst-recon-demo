/*=============================================================================
  MIGRATED: dbo.LGT_SP_GRN_PURCHASE_POSTING_AUTHORISED

  Accounting rows are created only through dbo.lgt_sp_post_voucher.
  Business calculations and approval metadata remain in this business SP.
=============================================================================*/
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
GO

IF TYPE_ID('dbo.LGT_VoucherLine') IS NULL
   OR OBJECT_ID('dbo.lgt_sp_post_voucher') IS NULL
BEGIN
    PRINT 'LGT_SP_GRN_PURCHASE_POSTING_AUTHORISED was not deployed: posting framework is missing.';
    SET NOEXEC ON;
END
GO

CREATE OR ALTER PROCEDURE dbo.LGT_SP_GRN_PURCHASE_POSTING_AUTHORISED
    @stock_row_id int
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @CASH_MODE       int = 268435632,
            @CREDIT_MODE     int = 268435634,
            @NEW_REFERENCE   int = 268435682,
            @VTYPE_PURCHASE  int = 268435461,
            @SOURCE_OBJ_ID   int = 431,
            @own_tran        bit = 0;

    DECLARE @approval_status int,
            @amount          decimal(19,4),
            @discount        decimal(19,4),
            @tds             decimal(19,4),
            @igst            decimal(19,4),
            @ugst            decimal(19,4),
            @cgst            decimal(19,4),
            @sgst            decimal(19,4),
            @tcs             decimal(19,4),
            @branch_id       int,
            @ledger_branch_id int,
            @business_acc_id int,
            @dept_id         int,
            @user_id         int,
            @vendor_id       int,
            @vendor_name     nvarchar(1000),
            @vendor_ledger   int,
            @branch_ledger   int,
            @bank_ledger     int,
            @credit_ledger   int,
            @payment_mode    int,
            @grn_no          varchar(100),
            @invoice_no      varchar(100),
            @voucher_date    datetime2,
            @cheque_no       varchar(100),
            @cheque_date     datetime2,
            @remarks         varchar(max),
            @vmaster_row_id  int,
            @line_no         int = 0;

    SELECT @approval_status = dbo.rwf_fn_getAppListElmRowId(
                                      'APPROVAL_STATUS', 'VCH_APPROVAL_L2');

    BEGIN TRY
        IF @@TRANCOUNT = 0
        BEGIN
            BEGIN TRANSACTION;
            SET @own_tran = 1;
        END

        /*------------------------------ source document and posting context */
        SELECT @amount           = CONVERT(decimal(19,4), ISNULL(grand_amount,0)),
               @discount         = CONVERT(decimal(19,4), ISNULL(total_discount,0)),
               @tds              = CONVERT(decimal(19,4), ISNULL(total_tds,0)),
               @igst             = CONVERT(decimal(19,4), ISNULL(total_igst,0)),
               @ugst             = CONVERT(decimal(19,4), ISNULL(total_ugst,0)),
               @cgst             = CONVERT(decimal(19,4), ISNULL(total_cgst,0)),
               @sgst             = CONVERT(decimal(19,4), ISNULL(total_sgst,0)),
               @tcs              = CONVERT(decimal(19,4), ISNULL(total_tcs,0)),
               @business_acc_id  = ISNULL(createdAccount,0),
               @dept_id          = ISNULL(createdDept,0),
               @grn_no           = grn_no,
               @invoice_no       = COALESCE(NULLIF(LTRIM(RTRIM(bill_no)),''), grn_no),
               @branch_id        = stock2createdbranch,
               @ledger_branch_id = createdBranch,
               @user_id          = ISNULL(updatedBy,createdBy),
               @vendor_id        = stock2bus_cust,
               @voucher_date     = bill_date,
               @payment_mode     = ISNULL(payment_mode2app_elm,0),
               @bank_ledger      = chq_bank2ledgers,
               @cheque_date      = chq_dt,
               @cheque_no        = trans_no
        FROM dbo.TBL_GRN_HEAD
        WHERE row_id = @stock_row_id;

        IF @@ROWCOUNT = 0
            THROW 51001, 'GRN not found.', 1;
        IF @amount <= 0
            THROW 51002, 'Invalid GRN amount.', 1;
        IF @voucher_date IS NULL
            THROW 51003, 'GRN bill date is missing.', 1;
        IF @branch_id IS NULL
            THROW 51004, 'GRN posting branch is missing.', 1;
        IF NULLIF(LTRIM(RTRIM(@grn_no)),'') IS NULL
            THROW 51017, 'GRN number is missing.', 1;
        IF @discount < 0 OR @tds < 0 OR @igst < 0 OR @ugst < 0
           OR @cgst < 0 OR @sgst < 0 OR @tcs < 0
            THROW 51018, 'GRN discount and tax posting amounts cannot be negative.', 1;

        SELECT @vendor_name = cust_name,
               @vendor_ledger = ISNULL(bus_cust_ledger2ledgers,0)
        FROM dbo.tbl_bus_cust
        WHERE row_id = @vendor_id;

        IF ISNULL(@vendor_ledger,0) = 0
            THROW 51005, 'Supplier ledger not linked.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.tbl_ledgers WHERE row_id = @vendor_ledger)
            THROW 51006, 'Supplier ledger not found.', 1;

        SELECT @branch_ledger = ISNULL(branches2ledgers,0)
        FROM dbo.TBL_BRANCH
        WHERE row_id = @ledger_branch_id;

        -- Retained from the supplied procedure: branch mapping is mandatory.
        IF ISNULL(@branch_ledger,0) = 0
            THROW 51007, 'Branch ledger not linked.', 1;
        IF NOT EXISTS (SELECT 1 FROM dbo.tbl_ledgers WHERE row_id = @branch_ledger)
            THROW 51008, 'Branch ledger not found.', 1;

        IF @payment_mode = @CASH_MODE
            SET @credit_ledger = @branch_ledger;
        ELSE IF @payment_mode = @CREDIT_MODE
            SET @credit_ledger = @vendor_ledger;
        ELSE
            SET @credit_ledger = @bank_ledger;

        IF ISNULL(@credit_ledger,0) = 0
           OR NOT EXISTS (SELECT 1 FROM dbo.tbl_ledgers WHERE row_id = @credit_ledger)
            THROW 51009, 'Credit ledger not available for the selected payment mode.', 1;

        /*------------------------------------------------ business line data */
        DECLARE @category_lines TABLE
        (
            ledger_id int NULL,
            amount decimal(19,4) NOT NULL
        );

        INSERT INTO @category_lines (ledger_id, amount)
        SELECT cm.category2ledger,
               CONVERT(decimal(19,4), SUM(ISNULL(gd.amount,0)))
        FROM dbo.TBL_GRN_DETAIL gd
        JOIN dbo.tbl_item_purchase ip
          ON ip.row_id = gd.stock_det2item_master
        JOIN dbo.tbl_category_master cm
          ON cm.row_id = ip.ITEM_CATEGORY_ID
        WHERE gd.stock_det2stock_head = @stock_row_id
        GROUP BY cm.category2ledger
        HAVING SUM(ISNULL(gd.amount,0)) > 0;

        IF EXISTS
        (
            SELECT 1
            FROM dbo.TBL_GRN_DETAIL gd
            JOIN dbo.tbl_item_purchase ip ON ip.row_id = gd.stock_det2item_master
            JOIN dbo.tbl_category_master cm ON cm.row_id = ip.ITEM_CATEGORY_ID
            WHERE gd.stock_det2stock_head = @stock_row_id
            GROUP BY cm.category2ledger
            HAVING SUM(ISNULL(gd.amount,0)) < 0
        )
            THROW 51019, 'GRN item-category posting amount cannot be negative.', 1;

        IF EXISTS (SELECT 1 FROM @category_lines c
                   WHERE ISNULL(c.ledger_id,0) = 0
                      OR NOT EXISTS (SELECT 1 FROM dbo.tbl_ledgers l WHERE l.row_id = c.ledger_id))
            THROW 51010, 'Item category ledger not found.', 1;

        DECLARE @charge_lines TABLE
        (
            ledger_id int NULL,
            amount decimal(19,4) NOT NULL
        );

        INSERT INTO @charge_lines (ledger_id, amount)
        SELECT ch.chrg_expenses2ledger,
               CONVERT(decimal(19,4), SUM(ISNULL(gc.amount,0)))
        FROM dbo.TBL_GRN_CHARGES gc
        JOIN dbo.TBL_CHRG_HEAD ch
          ON ch.row_id = gc.grn_chrg_hd2chrg_hd
        WHERE gc.grn_chrg_det2grn_head = @stock_row_id
        GROUP BY ch.chrg_expenses2ledger
        HAVING SUM(ISNULL(gc.amount,0)) > 0;

        IF EXISTS (SELECT 1 FROM @charge_lines c
                   WHERE ISNULL(c.ledger_id,0) = 0
                      OR NOT EXISTS (SELECT 1 FROM dbo.tbl_ledgers l WHERE l.row_id = c.ledger_id))
            THROW 51011, 'Charge ledger not found.', 1;

        DECLARE @tax_lines TABLE
        (
            tax_code varchar(20) NOT NULL,
            dr_cr char(2) NOT NULL,
            amount decimal(19,4) NOT NULL,
            ledger_id int NULL
        );

        INSERT INTO @tax_lines (tax_code, dr_cr, amount, ledger_id)
        SELECT x.tax_code, x.dr_cr, x.amount, ch.chrg_expenses2ledger
        FROM (VALUES
                 ('@IGS','DR',@igst),
                 ('@UGS','DR',@ugst),
                 ('@CGS','DR',@cgst),
                 ('@SGS','DR',@sgst),
                 ('@TDS','CR',@tds)
             ) x(tax_code, dr_cr, amount)
        LEFT JOIN dbo.TBL_CHRG_HEAD ch ON ch.chrg_code = x.tax_code
        WHERE x.amount > 0;

        IF EXISTS (SELECT 1 FROM @tax_lines t
                   WHERE ISNULL(t.ledger_id,0) = 0
                      OR NOT EXISTS (SELECT 1 FROM dbo.tbl_ledgers l WHERE l.row_id = t.ledger_id))
            THROW 51012, 'GST/TDS ledger is missing or invalid for a configured charge code.', 1;

        /*------------------------------------------- framework voucher lines */
        DECLARE @lines dbo.LGT_VoucherLine;

        -- Main credit and its supplier/invoice reference.
        SET @line_no += 1;
        INSERT INTO @lines
              (line_no, ledger_id, dr_cr, amount, narration,
               reference_id, reference_date, reference_type,
               reference_amount, party_id, ref_from_doc)
        VALUES(@line_no, @credit_ledger, 'CR', @amount, 'GRN purchase credit',
               @invoice_no, @voucher_date, @NEW_REFERENCE,
               @amount, @vendor_id, @grn_no);

        /* Discount is a separate credit. TBL_GRN_DETAIL.amount already holds
           the category value before this discount effect; adding GD.discount
           to the category debit double-counts the discount and unbalances the
           voucher by exactly total_discount. */
        IF @discount > 0
        BEGIN
            DECLARE @discount_ledger int = dbo.lgt_fn_app_var_int('LGT_DISCOUNT_LEDGER');
            IF ISNULL(@discount_ledger,0) = 0
                THROW 51013, 'LGT_DISCOUNT_LEDGER app variable not found.', 1;
            IF NOT EXISTS (SELECT 1 FROM dbo.tbl_ledgers WHERE row_id = @discount_ledger)
                THROW 51014, 'LGT_DISCOUNT_LEDGER value not present in ledger master.', 1;

            SET @line_no += 1;
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            VALUES (@line_no, @discount_ledger, 'CR', @discount, 'GRN discount');
        END

        INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
        SELECT @line_no + ROW_NUMBER() OVER (ORDER BY ledger_id),
               ledger_id, 'DR', amount, 'GRN item category'
        FROM @category_lines;
        SET @line_no += @@ROWCOUNT;

        INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
        SELECT @line_no + ROW_NUMBER() OVER (ORDER BY ledger_id),
               ledger_id, 'DR', amount, 'GRN charge'
        FROM @charge_lines;
        SET @line_no += @@ROWCOUNT;

        -- Retained from the supplied procedure: total_tcs uses this tax ledger as DR.
        IF @tcs > 0
        BEGIN
            DECLARE @tcs_ledger int = dbo.lgt_fn_app_var_int('LGT_TAX_LEDGER_VAL');
            IF ISNULL(@tcs_ledger,0) = 0
                THROW 51015, 'Tax ledger is not configured in LGT_TAX_LEDGER_VAL.', 1;
            IF NOT EXISTS (SELECT 1 FROM dbo.tbl_ledgers WHERE row_id = @tcs_ledger)
                THROW 51016, 'LGT_TAX_LEDGER_VAL ledger not found.', 1;

            SET @line_no += 1;
            INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
            VALUES (@line_no, @tcs_ledger, 'DR', @tcs, 'GRN tax amount');
        END

        INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
        SELECT @line_no + ROW_NUMBER() OVER (ORDER BY tax_code),
               ledger_id, dr_cr, amount, 'GRN tax ' + tax_code
        FROM @tax_lines;
        SET @line_no += @@ROWCOUNT;

        /* Purchase vouchers require a reference on EVERY party-ledger line.
           The main supplier credit already carries one. Some installations
           also map an item category, charge, discount or tax ledger to a
           tbl_bus_cust party; enrich those lines here as well. */
        IF EXISTS
        (
            SELECT 1
            FROM @lines l
            JOIN dbo.tbl_bus_cust bc
              ON bc.bus_cust_ledger2ledgers = l.ledger_id
            WHERE NULLIF(LTRIM(RTRIM(l.reference_id)),'') IS NULL
            GROUP BY l.line_no
            HAVING COUNT(DISTINCT bc.row_id) > 1
        )
            THROW 51020, 'A voucher ledger is mapped to multiple parties; reference party is ambiguous.', 1;

        UPDATE l
           SET reference_id     = @invoice_no,
               reference_date   = @voucher_date,
               reference_type   = @NEW_REFERENCE,
               reference_amount = l.amount,
               party_id         = p.party_id,
               ref_from_doc     = @grn_no
        FROM @lines l
        CROSS APPLY
        (
            SELECT MIN(bc.row_id) AS party_id
            FROM dbo.tbl_bus_cust bc
            WHERE bc.bus_cust_ledger2ledgers = l.ledger_id
        ) p
        WHERE p.party_id IS NOT NULL
          AND NULLIF(LTRIM(RTRIM(l.reference_id)),'') IS NULL;

        SET @remarks = 'GRN NO.- ' + ISNULL(@grn_no,'')
                     + ', VENDOR NAME : ' + ISNULL(CONVERT(varchar(1000),@vendor_name),'');

        IF EXISTS (SELECT 1 FROM @lines)
        BEGIN
            EXEC dbo.lgt_sp_post_voucher @lines            = @lines,
             @source_obj_id    = @SOURCE_OBJ_ID,
             @source_row_id    = @stock_row_id,
             @voucher_type_id  = @VTYPE_PURCHASE,
             @doc_num          = @grn_no,
             @posting_purpose  = 'GRN_PURCHASE',
             @source_detail_id = 0,
             @branch_id        = @branch_id,
             @dept_id          = @dept_id,
             @bus_acc_id       = @business_acc_id,
             @user_id          = @user_id,
             @fin_year_id      = NULL, -- framework resolves this from bill date
             @vch_date         = @voucher_date,
             @remarks          = @remarks,
             @chq_no           = @cheque_no,
             @chq_date         = @cheque_date,
             @on_existing      = 'AUTO',
             @caller           = 'LGT_SP_GRN_PURCHASE_POSTING_AUTHORISED',
             @vmaster_row_id   = @vmaster_row_id OUTPUT;
        END;

        /* Approval fields are business metadata and are not gateway inputs.
           Apply them to the framework-created master within this transaction. */
        UPDATE dbo.TBL_VMASTER
           SET vmaster_Approval2user    = @user_id,
               Vmaster_Approval2app_elm = @approval_status,
               Approval_dt              = SYSDATETIME()
         WHERE row_id = @vmaster_row_id;

        IF @own_tran = 1 COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @own_tran = 1 AND @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

SET NOEXEC OFF;
GO
