IF EXISTS (SELECT 1 
           FROM sys.objects 
           WHERE LOWER(name) = LOWER('lgt_sp_SelectInvoiceForSubmission') 
           AND type = 'P')
BEGIN
   DROP PROCEDURE lgt_sp_SelectInvoiceForSubmission;
END
GO-- lgt_sp_SelectInvoiceForSubmission 200,'%','%','','',''  
CREATE PROCEDURE lgt_sp_SelectInvoiceForSubmission  
(            
    @nTopRows INT,            
    @sUserSearchText VARCHAR(30),            
    @sUmbrellaSearchText VARCHAR(30),            
    @sExcludeRowIds VARCHAR(2000),            
    @sLoginBranchRowId VARCHAR(15),          
    @sCustRowId VARCHAR(30)          
)            
AS                
BEGIN TRY                
  
    DECLARE @sErrMsg NVARCHAR(1000),   
            @nErrServ SMALLINT,   
            @nErrState SMALLINT,   
            @sCustomErrMsg VARCHAR(255) = '';             
  
    DECLARE @nLoginBranchRowId INT = CAST(@sLoginBranchRowId AS INT);            
  
    DECLARE @Revert_Row_ID INT,  
            @Cancel_Row_ID INT,   
            @CREDITINVOICE_Row_ID INT ,  
   @RECEIVED_Row_ID INT;  
  
    SELECT @Revert_Row_ID = dbo.rwf_fn_getAppListElmRowId('LR_BILLING_STATUS','REVERT')          
    SELECT @Cancel_Row_ID = dbo.rwf_fn_getAppListElmRowId('LR_BILLING_STATUS','CANCEL_BILL')          
    SELECT @CREDITINVOICE_Row_ID = dbo.rwf_fn_getAppListElmRowId('CHALLEN_TYPE','CREDITINVOICE')  
 SELECT @RECEIVED_Row_ID = dbo.rwf_fn_getAppListElmRowId('BILLFORWARDING','RECEIVED');  
  
    ------------------------------------------------------------  
    --  Exclude Table (avoid duplicates)  
    ------------------------------------------------------------  
    DECLARE @ExcludeTable TABLE (RowId INT);  
  
    IF(ISNULL(@sExcludeRowIds,'') <> '')  
    BEGIN  
        INSERT INTO @ExcludeTable(RowId)  
        SELECT TRY_CAST(value AS INT)   
        FROM STRING_SPLIT(@sExcludeRowIds, ',');  
    END  
  
    ------------------------------------------------------------  
    --  MAIN QUERY  
    ------------------------------------------------------------  
    SELECT TOP (@nTopRows)   
        ch.row_id AS Code,  
        challen_id AS Text,  
        create_dt AS InvoiceDate,  
        grand_Total AS InvoiceAmount  ,  
 cust.cust_name AS Partyname,     cust.row_id AS PartyCode  
    FROM TBL_CHALLEN_HEAD_SALES ch WITH(NOLOCK)   
   LEFT JOIN TBL_BUS_CUST cust WITH(NOLOCK)     ON cust.row_id = ch.chal_for2bus_cust  
WHERE   
      chal_sale_sub_type = 'CR'          
 
  AND ISNULL(chal_status,0) NOT IN (@Revert_Row_ID,@Cancel_Row_ID)  
  
  -- PARTY / BULK LOGIC  
  AND (  
        @sCustRowId IS NULL   
        OR @sCustRowId = ''   
        OR chal_for2bus_cust = CAST(@sCustRowId AS INT)  
      )  
  
  -- Exclude already selected invoices  
  AND ch.row_id NOT IN (SELECT RowId FROM @ExcludeTable)  
  
  -- Search filter  
  AND (  
        ISNULL(@sUserSearchText,'') = ''   
        OR challen_id LIKE '%' + @sUserSearchText + '%'  
      )  
  
  -- Not submitted  
  AND (isSubmitted IS NULL OR isSubmitted = 0)  
  
  -- Final invoices only  
  --AND ISNULL(isFinal,0) <> 1  
  
  -- Branch filter  
  AND isnull(bill_currunt_branch,chal_createdby2branch) = @nLoginBranchRowId  
 
    ORDER BY create_dt DESC;  
  
    GOTO Normal_Exit;            
  
Custom_Error_Exit:            
    RAISERROR (@sCustomErrMsg, 0, 0) WITH NOWAIT;            
  
Normal_Exit:            
  
END TRY                
  
BEGIN CATCH                 
    SELECT @sErrMsg = ERROR_MESSAGE(),   
           @nErrServ = ERROR_SEVERITY(),   
           @nErrState = ERROR_STATE();            
  
    RAISERROR (@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;            
END CATCH;  