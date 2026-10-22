      
    if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectCreditInvoiceBillingStateList') and type = 'P')
begin
   drop procedure lgt_sp_SelectCreditInvoiceBillingStateList;
end

go

CREATE PROCEDURE [dbo].[lgt_sp_SelectCreditInvoiceBillingStateList]     
(    
    @nTopRows INT,    
    @sUserSearchText VARCHAR(30),    
    @sUmbrellaSearchText VARCHAR(30),    
    @sExcludeRowIds VARCHAR(2000),    
    @sLoginBranchRowId INT    
)                      
AS                          
BEGIN TRY    
    DECLARE @sErrMsg AS NVARCHAR(1000),     
            @nErrServ AS SMALLINT,     
            @nErrState AS SMALLINT,     
            @sCustomErrMsg VARCHAR(255) = '';                      
    DECLARE @tStatus INT;    
    
    
SELECT TOP (@nTopRows) state_name AS Text, row_id AS Code  FROM TBL_STATE WITH (NOLOCK)     
where   state_name like @sUserSearchText    
 order by state_name;      
goto Normal_Exit;             
    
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