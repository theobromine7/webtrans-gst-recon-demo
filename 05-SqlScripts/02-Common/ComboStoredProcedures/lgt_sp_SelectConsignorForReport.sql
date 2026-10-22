

  if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectConsignorForReport' and type = 'P')
begin
   drop procedure lgt_sp_SelectConsignorForReport;
end

go

  
CREATE  PROCEDURE [dbo].[lgt_sp_SelectConsignorForReport]   
(  
    @nTopRows INT = 10,                      
    @sUserSearchText VARCHAR(30) = '',                      
    @sUmbrellaSearchText VARCHAR(30) = '',                      
    @sExcludeRowIds VARCHAR(2000) = NULL,                 
    @sLoginBranchRowId INT = 0               
)                      
AS                          
BEGIN TRY      
    -- Declare error handling variables  
    DECLARE @sErrMsg NVARCHAR(1000),   
            @nErrServ SMALLINT,   
            @nErrState SMALLINT;  
  
    -- Validate input  
    IF @nTopRows <= 0  
    BEGIN  
       set @nTopRows =5000  
    END;  
    -- Fetch the top rows  
    SELECT distinct TOP (@nTopRows)                      
           
       h.row_id AS Code
		,h.cust_name Text
    FROM   
         tbl_bus_cust h 
    WHERE  h.cust_name LIKE '%' + @sUserSearchText + '%';  
       
END TRY                          
BEGIN CATCH                           
    -- Handle errors  
    SELECT @sErrMsg = ERROR_MESSAGE(),   
           @nErrServ = ERROR_SEVERITY(),   
           @nErrState = ERROR_STATE();  
    THROW @nErrServ, @sErrMsg, @nErrState;  
END CATCH;  