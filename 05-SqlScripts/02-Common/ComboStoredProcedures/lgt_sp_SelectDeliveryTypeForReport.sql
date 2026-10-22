

  if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectDeliveryTypeForReport' and type = 'P')
begin
   drop procedure lgt_sp_SelectDeliveryTypeForReport;
end

go

  
CREATE  PROCEDURE [dbo].[lgt_sp_SelectDeliveryTypeForReport]   
(  
    @nTopRows INT = 10,                      
    @sUserSearchText VARCHAR(30) = '',                      
    @sUmbrellaSearchText VARCHAR(30) = '',                      
    @sExcludeRowIds VARCHAR(2000) = NULL   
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
       set @nTopRows =500  
    END;  
    -- Fetch the top rows  
    SELECT distinct TOP (@nTopRows)                      
           
       e.row_id AS Code
		,e.name Text
    FROM   
         TBL_APP_LIST_ELM  e inner join tbl_app_list a on a.row_id=e.list_elm2app_list
    WHERE  a.list_ref='DELIVERY_TYPE' and e.name LIKE '%' + @sUserSearchText + '%';  
       
END TRY                          
BEGIN CATCH                           
    -- Handle errors  
    SELECT @sErrMsg = ERROR_MESSAGE(),   
           @nErrServ = ERROR_SEVERITY(),   
           @nErrState = ERROR_STATE();  
    THROW @nErrServ, @sErrMsg, @nErrState;  
END CATCH;  