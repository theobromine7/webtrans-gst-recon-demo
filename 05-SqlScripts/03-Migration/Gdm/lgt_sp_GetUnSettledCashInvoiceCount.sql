IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_GetUnSettledCashInvoiceCount') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_GetUnSettledCashInvoiceCount;
END
GO
-- lgt_sp_GetUnSettledCashInvoiceCount 268436333
CREATE PROCEDURE [dbo].[lgt_sp_GetUnSettledCashInvoiceCount]
    
	@nLoginBranch INT
AS
BEGIN

DECLARE @isApplycndtn INT=0;
SELECT @isApplycndtn = ISNULL(def_value, 0)
FROM TBL_APP_CONFIG_VAR
WHERE var_name = 'GDM_TS_SET_BALANCELRLOCK';
    DECLARE @nUnsettledCashInvoiceCount INT = 0,@PaymentType int ;
	declare @nSettled int;
	select @nSettled = dbo.rwf_fn_getAppListElmRowId('TEMPO_SHEET_STATUS','SETTLED') 
	 
 select @PaymentType = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH')
    -- Count unsettled cash invoices created by this branch, yesterday or earlier
    SELECT @nUnsettledCashInvoiceCount = COUNT(1)
    FROM TBL_CHALLEN_HEAD_SALES
    WHERE chal_createdby2branch = @nLoginBranch
      --AND chal_status <> @nSettled  
      AND isFinal <> 1
      AND create_dt < CAST(GETDATE() AS DATE)  
      AND create_dt > '2025-01-01'
	 and @isApplycndtn=1  
	  and  receiptmode2AppElm=@PaymentType ;
    -- Return the result
    SELECT @nUnsettledCashInvoiceCount AS unsettled_cash_invoice_count;
END
