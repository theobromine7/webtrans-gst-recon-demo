IF EXISTS (SELECT 1 FROM sys.objects WHERE name = 'lgt_sp_SelectOnAccountRefForPaymentReciept' AND type = 'P')
    DROP PROCEDURE lgt_sp_SelectOnAccountRefForPaymentReciept;
GO

CREATE PROCEDURE [dbo].[lgt_sp_SelectOnAccountRefForPaymentReciept]  -- lgt_sp_SelectOnAccountRefForPaymentReciept 200,'%%','','',537677372,269575480
(                    
    @nTopRows INT,                    
    @sUserSearchText VARCHAR(30),                    
    @sUmbrellaSearchText VARCHAR(30),                    
    @sExcludeRowIds VARCHAR(2000),
    @nCustRowId INT ,
	@ExcludeCode VARCHAR(max) = '' --added for exclude combo Id

)                    
AS                        
BEGIN TRY                        
    DECLARE 
        @sErrMsg NVARCHAR(1000), 
        @nErrServ SMALLINT, 
        @nErrState SMALLINT, 
        @sCustomErrMsg VARCHAR(255) = '';                    

    SELECT  distinct TOP (@nTopRows)
  --      a.row_id AS Code,
  --      a.bill_number AS BillNumber,
		--a.OnAccountAmt,
  --     a.OnAccountAmt - isnull(a.on_account_settled_amount,0) as OnAccountAmount,
	 --  a.OnAccountAmt - isnull(a.on_account_settled_amount,0) as BalanceAmountOnAcc,
  --     a.billdate AS BillReceiptDate
   a.row_id AS Code,
        a.bill_number AS BillNumber,
       -- a.OnAccountAmt ,
		a.OnAccountAmt - isnull(a.on_account_settled_amount,0) as OnAccountAmt,
	    a.OnAccountAmt - isnull(a.on_account_settled_amount,0) as BalanceAmountOnAcc,
        a.billdate AS BillReceiptDate
    FROM TBL_PAYMENT_RECEIPTS a
    WHERE 
        a.OnAccount = 1
        AND ISNULL(a.OnAccountAmt, 0) > ISNULL(a.on_account_settled_amount, 0)
        AND a.bill_for2bus_cust = @nCustRowId         
        AND (
            @sUserSearchText IS NULL OR
            a.bill_number LIKE @sUserSearchText
            OR EXISTS (
                SELECT 1 
                FROM tbl_bus_cust c 
                WHERE c.row_id = a.bill_for2bus_cust 
                AND c.cust_name LIKE @sUserSearchText
            )
        )
        AND (
            @sExcludeRowIds IS NULL 
            OR a.row_id NOT IN (
                SELECT TRY_CAST(value AS INT) 
                FROM STRING_SPLIT(@sExcludeRowIds, ',')
            )
        )
		and (
            ISNULL(@ExcludeCode, '') = ''
            OR A.row_id NOT IN (
                SELECT TRY_CAST(items AS INT) FROM dbo.Split_01(@ExcludeCode, ',')
                WHERE ISNUMERIC(items) = 1
            )
        ) --added for exclude combo Id
		and isnull(a.not_allow,0)=0
		and isnull(a.isFinal,0)=1
    ORDER BY a.bill_number;

    GOTO Normal_Exit;                    

Custom_Error_Exit:                    
    RAISERROR (@sCustomErrMsg, 0, 0) WITH NOWAIT;                    

Normal_Exit:                    

END TRY                        
BEGIN CATCH                         
    SELECT 
        @sErrMsg = ERROR_MESSAGE(), 
        @nErrServ = ERROR_SEVERITY(), 
        @nErrState = ERROR_STATE();                    
    RAISERROR (@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;                    
END CATCH;