SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.lgt_sp_account_posting_auxiliary_bill
(
    @ChHDID         int,
    @LoginBranchID  int,
    @LoginAccountID int,
    @LoginUserID    int,
    @LoginDeptID    int,
    @finYearID      int
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @OBJ_ID int = 1001;

    DECLARE
        @NEW_REF          int,
        @grand_total      decimal(19,4),
        @discount         decimal(19,4),
        @cgst             decimal(19,4),
        @sgst             decimal(19,4),
        @igst             decimal(19,4),
        @ugst             decimal(19,4),
        @invoice_no       varchar(50),
        @invoice_date     datetime2,
        @is_final         int,
        @cust_id          int,
        @party_name       varchar(200),
        @cust_ledger      int,
        @vt_sales         int,
        @doc_type         int,
        @series_id        varchar(150),
        @vmaster_id       int,
        @line             int = 0,
        @own_tran         bit = 0,
        @msg              varchar(1000);

    EXEC dbo.Usp_Getapp_list_elm
         'NEWREFERENCE', 'REFERNCE_TYPE', @NEW_REF OUTPUT;

    SELECT TOP (1) @vt_sales = row_id
    FROM dbo.TBL_VOUCHERTYPE
    WHERE vt_name = 'Sales';

    SELECT TOP (1) @doc_type = e.row_id
    FROM dbo.TBL_APP_LIST_ELM e
    INNER JOIN dbo.TBL_APP_LIST l
        ON l.row_id = e.list_elm2app_list
    WHERE l.list_ref = 'CHALLEN_TYPE'
      AND e.elm_ref = 'AUXILIARYBILL';

    SELECT
        @grand_total  = CONVERT(decimal(19,4), ISNULL(h.grand_Total, 0)),
        @discount     = CONVERT(decimal(19,4), ISNULL(h.Discount, 0)),
        @cgst         = CONVERT(decimal(19,4), ISNULL(h.CGST, 0)),
        @sgst         = CONVERT(decimal(19,4), ISNULL(h.SGST, 0)),
        @igst         = CONVERT(decimal(19,4), ISNULL(h.IGST, 0)),
        @ugst         = CONVERT(decimal(19,4), ISNULL(h.UGST, 0)),
        @invoice_date = ISNULL(h.create_dt, SYSDATETIME()),
        @invoice_no   = ISNULL(h.challen_id, ''),
        @is_final     = ISNULL(h.isFinal, 0),
        @cust_id      = ISNULL(h.chal_for2bus_cust, 0)
    FROM dbo.TBL_CHALLEN_HEAD_SALES h
    WHERE h.row_id = @ChHDID;

    IF @@ROWCOUNT = 0
        THROW 51301, 'Auxiliary bill not found.', 1;

    IF @is_final <> 1
        RETURN 0;

    IF @cust_id = 0
        THROW 51302, 'Please select the billing party before finalising the auxiliary bill.', 1;

    SELECT TOP (1)
        @party_name  = ISNULL(bc.cust_name, ''),
        @cust_ledger = ISNULL(bc.bus_cust_ledger2ledgers, 0)
    FROM dbo.TBL_BUS_CUST bc
    WHERE bc.row_id = @cust_id;

    IF ISNULL(@cust_ledger, 0) = 0
        THROW 51303, 'Ledger is not linked to the selected billing party.', 1;

    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.TBL_LEDGERS
        WHERE row_id = @cust_ledger
    )
        THROW 51304, 'The selected billing party ledger is not available in Ledger Master.', 1;

    IF ISNULL(@vt_sales, 0) = 0
        THROW 51305, 'Sales voucher type is not configured.', 1;

    IF ISNULL(@doc_type, 0) = 0
        THROW 51306, 'AUXILIARYBILL is not configured in the CHALLEN_TYPE app list.', 1;

    IF ISNULL(@grand_total, 0) <= 0
        THROW 51307, 'Auxiliary bill grand total must be greater than zero for posting.', 1;

    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.TBL_CHALLEN_DETAILS_SALES d
        WHERE d.chal_for2chal_head = @ChHDID
          AND ISNULL(d.grand_Total, 0) > 0
    )
        THROW 51308, 'Auxiliary bill has no positive detail amount to post.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM dbo.TBL_CHALLEN_DETAILS_SALES d
        LEFT JOIN dbo.TBL_CHRG_HEAD ch
          ON ch.row_id = d.cha_det2chrg_hd
        LEFT JOIN dbo.TBL_LEDGERS g
          ON g.row_id = ch.chrg_income2ledger
        WHERE d.chal_for2chal_head = @ChHDID
          AND ISNULL(d.grand_Total, 0) > 0
          AND (ch.row_id IS NULL
               OR ISNULL(ch.chrg_income2ledger, 0) = 0
               OR g.row_id IS NULL)
    )
    BEGIN
        SELECT TOP (1)
            @msg = 'Income ledger is missing or invalid for auxiliary detail row '
                 + CONVERT(varchar(20), d.row_id)
                 + ', charge head '
                 + ISNULL(CONVERT(varchar(20), d.cha_det2chrg_hd), 'NULL') + '.'
        FROM dbo.TBL_CHALLEN_DETAILS_SALES d
        LEFT JOIN dbo.TBL_CHRG_HEAD ch
          ON ch.row_id = d.cha_det2chrg_hd
        LEFT JOIN dbo.TBL_LEDGERS g
          ON g.row_id = ch.chrg_income2ledger
        WHERE d.chal_for2chal_head = @ChHDID
          AND ISNULL(d.grand_Total, 0) > 0
          AND (ch.row_id IS NULL
               OR ISNULL(ch.chrg_income2ledger, 0) = 0
               OR g.row_id IS NULL)
        ORDER BY d.row_id;

        THROW 51309, @msg, 1;
    END;

    DECLARE @lines dbo.LGT_VoucherLine;

    -- Debit the billing party. The reference is mandatory for a Sales voucher.
    SET @line += 1;
    INSERT INTO @lines
    (
        line_no, ledger_id, dr_cr, amount, narration,
        reference_id, reference_date, reference_type, party_id, ref_from_doc
    )
    VALUES
    (
        @line, @cust_ledger, 'DR', @grand_total, 'Auxiliary bill',
        @invoice_no, @invoice_date, @NEW_REF, @cust_id, 'CR'
    );

    -- Discount is a debit, matching the current credit-invoice framework flow.
    IF ISNULL(@discount, 0) > 0
    BEGIN
        DECLARE @discount_ledger int;

        SELECT TOP (1) @discount_ledger = chrg_expenses2ledger
        FROM dbo.TBL_CHRG_HEAD
        WHERE chrg_code = '@DSC';

        IF ISNULL(@discount_ledger, 0) = 0
           OR NOT EXISTS
              (SELECT 1 FROM dbo.TBL_LEDGERS WHERE row_id = @discount_ledger)
            THROW 51310, 'Discount charge head does not have a valid expense ledger.', 1;

        SET @line += 1;
        INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
        VALUES (@line, @discount_ledger, 'DR', @discount, 'Discount');
    END;

    DECLARE @tax table
    (
        tax_order int NOT NULL,
        amount    decimal(19,4) NOT NULL,
        code      varchar(10) NOT NULL,
        narration varchar(50) NOT NULL
    );

    INSERT INTO @tax (tax_order, amount, code, narration)
    VALUES (1, @cgst, '@CGS', 'CGST'),
           (2, @sgst, '@SGS', 'SGST'),
           (3, @igst, '@IGS', 'IGST'),
           (4, @ugst, '@UGS', 'UGST');

    IF EXISTS
    (
        SELECT 1
        FROM @tax t
        LEFT JOIN dbo.TBL_CHRG_HEAD ch
          ON ch.chrg_code = t.code
        LEFT JOIN dbo.TBL_LEDGERS g
          ON g.row_id = ch.chrg_income2ledger
        WHERE t.amount > 0
          AND (ch.row_id IS NULL
               OR ISNULL(ch.chrg_income2ledger, 0) = 0
               OR g.row_id IS NULL)
    )
        THROW 51311, 'A GST charge head does not have a valid income ledger.', 1;

    INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
    SELECT
        @line + ROW_NUMBER() OVER (ORDER BY t.tax_order),
        ch.chrg_income2ledger,
        'CR',
        t.amount,
        t.narration
    FROM @tax t
    INNER JOIN dbo.TBL_CHRG_HEAD ch
        ON ch.chrg_code = t.code
    WHERE t.amount > 0;

    SELECT @line = ISNULL(MAX(line_no), @line)
    FROM @lines;

    -- Credit the configured income ledger for every auxiliary detail.
    INSERT INTO @lines (line_no, ledger_id, dr_cr, amount, narration)
    SELECT
        @line + ROW_NUMBER() OVER (ORDER BY ch.chrg_income2ledger),
        ch.chrg_income2ledger,
        'CR',
        CONVERT(decimal(19,4), SUM(ISNULL(d.grand_Total, 0))),
        'Auxiliary bill charges'
    FROM dbo.TBL_CHALLEN_DETAILS_SALES d
    INNER JOIN dbo.TBL_CHRG_HEAD ch
        ON ch.row_id = d.cha_det2chrg_hd
    WHERE d.chal_for2chal_head = @ChHDID
    GROUP BY ch.chrg_income2ledger
    HAVING SUM(ISNULL(d.grand_Total, 0)) > 0;

    DECLARE @series table (InvoiceNumber varchar(50));
    INSERT INTO @series (InvoiceNumber)
    EXEC dbo.lgt_sp_GetCashSeriesNumber @LoginBranchID;

    SELECT TOP (1) @series_id = InvoiceNumber
    FROM @series;

    IF NULLIF(LTRIM(RTRIM(@series_id)), '') IS NULL
        THROW 51312, 'Series number generation failed for auxiliary bill posting.', 1;

    DECLARE @remarks varchar(max) =
        'AuxInv. Number: ' + ISNULL(@invoice_no, '')
        + ' ; Billing party : ' + ISNULL(@party_name, '');

    IF @@TRANCOUNT = 0
    BEGIN
        BEGIN TRANSACTION;
        SET @own_tran = 1;
    END;

    BEGIN TRY
        IF EXISTS (SELECT 1 FROM @lines)
        BEGIN
            EXEC dbo.lgt_sp_post_voucher
                 @lines            = @lines,
                 @source_obj_id    = @OBJ_ID,
                 @source_row_id    = @ChHDID,
                 @voucher_type_id  = @vt_sales,
                 @doc_num          = @invoice_no,
                 @posting_purpose  = 'SALES',
                 @source_detail_id = 0,
                 @branch_id        = @LoginBranchID,
                 @dept_id          = @LoginDeptID,
                 @bus_acc_id       = @LoginAccountID,
                 @user_id          = @LoginUserID,
                 @fin_year_id      = @finYearID,
                 @vch_date         = @invoice_date,
                 @vch_doc_type_id  = @doc_type,
                 @remarks          = @remarks,
                 @series_id        = @series_id,
                 @on_existing      = 'AUTO',
                 @caller           = 'lgt_sp_account_posting_auxiliary_bill',
                 @vmaster_row_id   = @vmaster_id OUTPUT;

            UPDATE dbo.TBL_VMASTER
            SET APIEntry = 0
            WHERE row_id = @vmaster_id;
        END;

        IF @own_tran = 1
            COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @own_tran = 1 AND @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
