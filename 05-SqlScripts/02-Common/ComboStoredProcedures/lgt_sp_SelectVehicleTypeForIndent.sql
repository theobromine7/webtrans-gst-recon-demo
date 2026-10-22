

IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectVehicleTypeForIndent') AND type = 'P')
BEGIN
    DROP PROCEDURE	lgt_sp_SelectVehicleTypeForIndent;
END;
GO

create procedure [dbo].[lgt_sp_SelectVehicleTypeForIndent] (                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000),              
 @sLoginBranchRowId int   =0           
)  
--exec  lgt_sp_SelectVehicleType
-- @nTopRows=100,                  
-- @sUserSearchText ='%%',                  
-- @sUmbrellaSearchText ='%%',                  
-- @sExcludeRowIds =0,              
-- @sLoginBranchRowId    =0 

as                      
begin try  
               
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
      declare @vehicle_status2app_elm int;  
 select top (@nTopRows)                  
  row_id as Code, type_id as Text  from TBL_VEHICLE_TYPE     
  where       
     type_id like @sUserSearchText        
  order by type_id      
goto Normal_Exit;                  
                  
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                  
Normal_Exit:                  
                  
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;   