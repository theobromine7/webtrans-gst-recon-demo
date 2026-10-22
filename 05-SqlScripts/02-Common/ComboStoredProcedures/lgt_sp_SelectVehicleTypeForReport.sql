

  if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectVehicleTypeForReport' and type = 'P')
begin
   drop procedure lgt_sp_SelectVehicleTypeForReport;
end

go

  
CREATE  PROCEDURE [dbo].[lgt_sp_SelectVehicleTypeForReport]   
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
           
       v.row_id AS Code
		,v.type_id Text
    FROM   
         TBL_VEHICLE_TYPE  v  where v.type_id LIKE '%' + @sUserSearchText + '%';  
       
END TRY                          
BEGIN CATCH                           
    -- Handle errors  
    SELECT @sErrMsg = ERROR_MESSAGE(),   
           @nErrServ = ERROR_SEVERITY(),   
           @nErrState = ERROR_STATE();  
    THROW @nErrServ, @sErrMsg, @nErrState;  
END CATCH;  