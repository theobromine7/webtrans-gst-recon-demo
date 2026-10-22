if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_UpdateCashMemoReceiptDetailsForApproval') and type = 'P')
begin
   drop procedure lgt_sp_UpdateCashMemoReceiptDetailsForApproval;
end
go





CREATE procedure [dbo].[lgt_sp_UpdateCashMemoReceiptDetailsForApproval]
(
    @nCashMemoRowId int,
    @nReceiptMode int,
    @sTransactionNo varchar(100) = '',
    @dTransactionDate date = null,
    @nBankLedger int = -1,
    @nTds float = 0,
    @nDeduction float = 0,
    @nDoorDeliveryAmount float = 0,
    @nHamaliAmount float = 0,
    @nTotalReceivedAmount float = 0,
    @LoginBranchID int = 0,
    @finYearID int = 0,
    @LoginGodownId int = null,
    @isNew int = 0
)
as
begin
    set nocount on;

    declare @nApproveStatus int = dbo.rwf_fn_getAppListElmRowId('CS_APPROVE_STATUS','APPROVE');
    declare @nCredit int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');
    declare @nCash int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH');
    declare @nTotalAmount float = 0;
    declare @nCalculatedTotalReceivedAmount float = 0;
    declare @settHead int = null;

    if not exists(select 1 from TBL_CHALLEN_HEAD_SALES with(nolock) where row_id = @nCashMemoRowId)
    begin
        raiserror('Cash Memo record not found.', 16, 1);
        return;
    end

    if exists(
        select 1
        from TBL_CHALLEN_HEAD_SALES with(nolock)
        where row_id = @nCashMemoRowId
          and approvestatus2applist = @nApproveStatus
    )
    begin
        raiserror('Approved Cash Memo receipt details cannot be changed from approval list.', 16, 1);
        return;
    end

    select @nTotalAmount = isnull(total_amount, 0)
    from TBL_CHALLEN_HEAD_SALES with(nolock)
    where row_id = @nCashMemoRowId;

    set @nTds = isnull(@nTds, 0);
    set @nDeduction = isnull(@nDeduction, 0);
    set @nDoorDeliveryAmount = isnull(@nDoorDeliveryAmount, 0);
    set @nHamaliAmount = isnull(@nHamaliAmount, 0);
    set @nCalculatedTotalReceivedAmount = round(@nTotalAmount - (@nTds + @nDeduction), 2);

    if (@nTds < 0 or @nDeduction < 0 or @nDoorDeliveryAmount < 0 or @nHamaliAmount < 0)
    begin
        raiserror('TDS, Deduction, Door Delivery and Hamali cannot be negative.', 16, 1);
        return;
    end

    if (@nCalculatedTotalReceivedAmount < 0)
    begin
        raiserror('TDS and Deduction should not be greater than Total Amount.', 16, 1);
        return;
    end

    begin try
        begin transaction;

        select top 1 @settHead = SD.set_for2st_head
        from TBL_settlement_detail SD
        where SD.challen2challen_head = @nCashMemoRowId
          and isnull(SD.payment_status2app_elm, 0) not in (@nCredit, @nCash);

        update TBL_CHALLEN_HEAD_SALES
           set receiptmode2AppElm = @nReceiptMode,
               transaction_id = nullif(@sTransactionNo, ''),
               transaction_date = @dTransactionDate,
               bank2ledger = case when isnull(@nBankLedger, -1) > 0 then @nBankLedger else null end,
               TDS = @nTds,
               Deduction = @nDeduction,
               Total_Received_Amount = @nCalculatedTotalReceivedAmount
         where row_id = @nCashMemoRowId;

        update SD
           set SD.TDS = @nTds,
               SD.Deduction = @nDeduction,
               SD.Total_Received_Amount = @nCalculatedTotalReceivedAmount,
               SD.ddr_amount = @nDoorDeliveryAmount,
               SD.hamali_amount = @nHamaliAmount,
               SD.payment_status2app_elm = @nReceiptMode,
               SD.transaction_id = nullif(@sTransactionNo, ''),
               SD.transaction_date = @dTransactionDate,
               SD.bank2Ledger = case when isnull(@nBankLedger, -1) > 0 then @nBankLedger else null end
        from TBL_settlement_detail SD
        inner join TBL_CHALLEN_HEAD_SALES CHS on SD.challen2challen_head = CHS.row_id
        where CHS.row_id = @nCashMemoRowId
          and isnull(SD.payment_status2app_elm, 0) not in (@nCredit, @nCash);

        update CDS
           set CDS.TDS = SD.TDS,
               CDS.Deduction = SD.Deduction
        from TBL_settlement_detail SD
        inner join TBL_CHALLEN_HEAD_SALES CHS on SD.challen2challen_head = CHS.row_id
        inner join TBL_CHALLEN_DETAILS_SALES CDS on CHS.row_id = CDS.chal_for2chal_head
        where CHS.row_id = @nCashMemoRowId
          and isnull(SD.payment_status2app_elm, 0) not in (@nCredit, @nCash);

        if col_length('dbo.TBL_Settlement_Head', 'TDS') is not null
           and col_length('dbo.TBL_Settlement_Head', 'Deduction') is not null
           and col_length('dbo.TBL_Settlement_Head', 'Total_Received_Amount') is not null
        begin
            exec sp_executesql
                N'update SH
                     set SH.TDS = @pTds,
                         SH.Deduction = @pDeduction,
                         SH.Total_Received_Amount = @pTotalReceivedAmount
                  from TBL_Settlement_Head SH
                  where exists
                  (
                      select 1
                      from TBL_settlement_detail SD
                      where SD.set_for2st_head = SH.row_id
                        and SD.challen2challen_head = @pCashMemoRowId
                  );',
                N'@pTds float, @pDeduction float, @pTotalReceivedAmount float, @pCashMemoRowId int',
                @pTds = @nTds,
                @pDeduction = @nDeduction,
                @pTotalReceivedAmount = @nCalculatedTotalReceivedAmount,
                @pCashMemoRowId = @nCashMemoRowId;
        end

        if isnull(@settHead, 0) > 0
        begin
            exec lgt_sp_account_posting_settlement_purchase
                 @settHead = @settHead,
                 @isNew = @isNew,
                 @LoginBranchID = @LoginBranchID,
                 @finYearID = @finYearID,
                 @sJsonEntity = '',
                 @LoginGodownId = @LoginGodownId;
        end

        commit transaction;
    end try
    begin catch
        if @@trancount > 0
            rollback transaction;

        declare @sErrorMsg nvarchar(4000) = error_message();
        raiserror(@sErrorMsg, 16, 1);
        return;
    end catch

    select
        a.row_id AS RowId,
        isnull(a.total_amount, 0) AS TotalAmount,
        isnull(a.TDS, 0) AS TDS,
        isnull(a.Deduction, 0) AS Deduction,
        isnull(settlementAmounts.DoorDeliveryAmount, 0) AS DoorDeliveryAmount,
        isnull(settlementAmounts.HamaliAmount, 0) AS HamaliAmount,
        isnull(a.Total_Received_Amount, 0) AS TotalReceivedAmount,
        ISNULL(b.name,'') AS ModeofReceipt,
        ISNULL(a.receiptmode2AppElm, -1) AS ModeofReceiptCode,
        ISNULL(a.transaction_id, '') AS ChequeTransactionNo,
        FORMAT(a.transaction_date, 'yyyy-MM-dd') AS ChequeTransactionDate,
        ISNULL(a.bank2ledger, -1) AS BankLedgerCode,
        ISNULL(ledger.sub_name, '') AS BankLedger
    from TBL_CHALLEN_HEAD_SALES a with(nolock)
    left join tbl_app_list_elm b with(nolock) on a.receiptmode2AppElm = b.row_id
    left join TBL_LEDGERS ledger with(nolock) on ledger.row_id = a.bank2ledger
    outer apply (
        select
            sum(isnull(sd.ddr_amount, 0)) AS DoorDeliveryAmount,
            sum(isnull(sd.hamali_amount, 0)) AS HamaliAmount
        from TBL_settlement_detail sd with(nolock)
        where sd.challen2challen_head = a.row_id
          and isnull(sd.payment_status2app_elm, 0) not in (@nCredit, @nCash)
    ) settlementAmounts
    where a.row_id = @nCashMemoRowId;
end
GO