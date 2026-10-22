IF EXISTS
(
    SELECT 1
    FROM sys.objects
    Where LOWER(name) = LOWER('lgt_sp_bank_recOnciliatiOn_grid')
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE dbo.lgt_sp_bank_recOnciliatiOn_grid;
END
GO

CREATE PROCEDURE dbo.lgt_sp_bank_recOnciliatiOn_grid
(
    @dFromDate          date,
    @dToDate            date,
    @nBankLedgerRowId   Int
)
as
BEGIN
    SET NOCOUNT On;


    IF @dFromDate IS NULL
    BEGIN
        RAISERROR('From Date is required.', 16, 1);
        RETURN;
    END;

    IF @dToDate IS NULL
    BEGIN
        RAISERROR('To Date is required.', 16, 1);
        RETURN;
    END;

    IF @dFromDate > @dToDate
    BEGIN
        RAISERROR('From Date cannot be greater than To Date.', 16, 1);
        RETURN;
    END;

    IF @nBankLedgerRowId IS NULL
    BEGIN
        RAISERROR('Bank Ledger is required.', 16, 1);
        RETURN;
    END;


    /*---------------------------------------------------------------
        Validate selected Bank Ledger
    ----------------------------------------------------------------*/
    IF NOT EXISTS
    (
        Select 1
        From TBL_LEDGERS led
        Where led.row_id = @nBankLedgerRowId And led.ledgers2maingroup = 268435495
    )
    BEGIN
        RAISERROR('Selected Bank Ledger is not a valid Bank Account.', 16, 1);
        RETURN;
    END;


    /*---------------------------------------------------------------
        Main Report
    ----------------------------------------------------------------*/
    Select
        vm.vch_date as [Date],
        COALESCE
        (
            NullIf(ltrim(rtrim(Convert(varchar(100), vm.voucher_no))), ''),
            NullIf(ltrim(rtrim(Convert(varchar(100), vm.doc_num))), '')
        ) as [Vch No],
        Max(vtype.name) as [Type],
        vm.infavour as [In favor],
        vm.chqno as [Chq No],
        vm.chqdate as [Chq Date],
        Sum
        (
            Case
                When upper(ltrim(rtrim(isnull(amtType.elm_ref, '')))) = 'DEBIT'
                Then isnull(vd.amount, 0)
                ELSE 0
            END
        ) as [Debit],
        Sum
        (
            Case
                When upper(ltrim(rtrim(isnull(amtType.elm_ref, '')))) = 'CREDIT'
                Then isnull(vd.amount, 0)
                Else 0
            End
        ) as [Credit],

        vm.vch_remarks as [Particular]

    From TBL_VMasTER vm

    Inner Join TBL_VOUCHER_DETAIL vd On vd.voucherdetail2vmaster = vm.row_id
    Inner Join TBL_LEDGERS led On led.row_id = vd.voucherdetail2ledgers AND led.row_id = @nBankLedgerRowId
    Inner Join TBL_APP_LIST_ELM amtType On amtType.row_id = vd.vch_amt_type2app_elm
    left Join TBL_APP_LIST_ELM vtype On vtype.row_id = vm.vch_doc_type2app_elm

    Where vm.vch_date >= @dFromDate
      And vm.vch_date < DateAdd(Day, 1, @dToDate)
      And upper(ltrim(rtrim(isnull(amtType.elm_ref, '')))) IN ('DEBIT', 'CREDIT')

    Group By
        vm.row_id,
        vm.vch_date,
        vm.voucher_no,
        vm.doc_num,
        vm.infavour,
        vm.chqno,
        vm.chqdate,
        vm.vch_remarks

    Order By
        vm.vch_date,
        [Vch No];

END
GO