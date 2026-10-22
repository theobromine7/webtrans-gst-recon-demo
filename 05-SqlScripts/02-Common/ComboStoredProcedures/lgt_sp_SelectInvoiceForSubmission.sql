--   if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectInvoiceForSubmission') and type = 'P')
--begin
--   drop procedure lgt_sp_SelectInvoiceForSubmission;
--end

--go
        
--		--lgt_sp_SelectInvoiceForSubmission 20,'%','','',268436333, 268913911
        
--CREATE procedure [dbo].[lgt_sp_SelectInvoiceForSubmission] (          
-- @nTopRows int,          
-- @sUserSearchText varchar(30),          
-- @sUmbrellaSearchText varchar(30),          
-- @sExcludeRowIds varchar(2000),          
-- @sLoginBranchRowId varchar(15),        
-- @sCustRowId varchar(30)        
--)          
--as              
--begin try              
-- declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';           
-- declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);          
         
--  declare @Revert_Row_ID int,@Cancel_Row_ID int, @CREDITINVOICE_Row_ID int      
-- select @Revert_Row_ID=dbo.rwf_fn_getAppListElmRowId( 'LR_BILLING_STATUS','REVERT')        
-- select @Cancel_Row_ID=dbo.rwf_fn_getAppListElmRowId( 'LR_BILLING_STATUS','CANCEL_BILL')        
--  select @CREDITINVOICE_Row_ID=dbo.rwf_fn_getAppListElmRowId( 'CHALLEN_TYPE','CREDITINVOICE')        
        
--select top (@nTopRows) row_id as Code,challen_id as Text,create_dt as InvoiceDate,grand_Total as InvoiceAmount         
--from TBL_CHALLEN_HEAD_SALES with(nolock) where chal_type2app_elm=@CREDITINVOICE_Row_ID and chal_sale_sub_type='CR'        
--and chal_createdby2branch=@sLoginBranchRowId and ISNULL(chal_status,0) not in (@Revert_Row_ID,@Cancel_Row_ID)        
--and chal_for2bus_cust=@sCustRowId and ISNULL(isSubmitted,0)<>1  and ISNULL(isFinal,0)=1     
        
--goto Normal_Exit;          
          
--Custom_Error_Exit:          
-- raiserror (@sCustomErrMsg, 0, 0) with nowait;          
          
--Normal_Exit:          
          
--end try              
--begin catch               
-- select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();          
-- raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;          
--end catch; 

--==================================New SP to handle bulk logic ==================

IF EXISTS (SELECT 1 
           FROM sys.objects 
           WHERE LOWER(name) = LOWER('lgt_sp_SelectInvoiceForSubmission') 
           AND type = 'P')
BEGIN
   DROP PROCEDURE lgt_sp_SelectInvoiceForSubmission;
END
GO
-- lgt_sp_SelectInvoiceForSubmission 200,'%','%','','268436206',''
CREATE PROCEDURE [dbo].[lgt_sp_SelectInvoiceForSubmission] 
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
        row_id AS Code,
        challen_id AS Text,
        create_dt AS InvoiceDate,
        grand_Total AS InvoiceAmount         
    FROM TBL_CHALLEN_HEAD_SALES WITH(NOLOCK) 
    WHERE 
        --chal_type2app_elm = @CREDITINVOICE_Row_ID 
          chal_sale_sub_type = 'CR'        
        --AND chal_createdby2branch = @nLoginBranchRowId 
     AND  ISNULL(chal_status,0) NOT IN (@Revert_Row_ID,@Cancel_Row_ID)        

        -- PARTY / BULK LOGIC
        AND (
        @sCustRowId IS NULL 
        OR @sCustRowId = '' 
        OR chal_for2bus_cust = CAST(@sCustRowId AS INT)
    )

        --  Exclude already selected invoices
        AND row_id NOT IN (SELECT RowId FROM @ExcludeTable)

        --  Search filter
        AND (
                ISNULL(@sUserSearchText,'') = '' 
                OR challen_id LIKE '%' + @sUserSearchText + '%'
            )

        --  Only valid invoices
        AND ISNULL(isSubmitted,0) <> 1  
        AND ISNULL(isFinal,0) = 1 
		AND bill_fwd_status2app_list = @RECEIVED_Row_ID
		AND bill_currunt_branch = @nLoginBranchRowId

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
GO