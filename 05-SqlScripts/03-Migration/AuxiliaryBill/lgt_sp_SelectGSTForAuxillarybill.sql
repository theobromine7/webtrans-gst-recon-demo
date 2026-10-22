

      
    if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectGSTForAuxillarybill') and type = 'P')
begin
   drop procedure lgt_sp_SelectGSTForAuxillarybill;
end

go

CREATE PROCEDURE [dbo].[lgt_sp_SelectGSTForAuxillarybill]     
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
    
    
 
select TOP (@nTopRows) cgst_reg AS Text,row_id AS Code ,sgst_reg as SGST_Text,igst_reg as IGST_Text,ugst_reg as UGST_Text from TBL_GST_TAX_DTLS with(nolock)  
   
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