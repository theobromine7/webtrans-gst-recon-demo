  
create procedure [dbo].[lgt_sp_SelectCommonVehicleType_PreCntr] (  
 @nTopRows int,  
 @sUserSearchText varchar(30),  
 @sUmbrellaSearchText varchar(30),  
 @sExcludeRowIds varchar(2000) ,  
 @sLoginBranchRowId varchar(15) 
)  
as      
begin try      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';  
  
 select top (@nTopRows)  a.row_id as Code, a.type_id as Text, carry_capacity as Capacity  
 from tbl_vehicle_type a, tbl_app_list_elm b  
 where a.vehicle_status2app_elm = b.row_id  
 and   b.elm_ref = 'ACTIVE'   
 and   a.type_id like @sUserSearchText  
 order by a.type_id;  
   
goto Normal_Exit;  
  
Custom_Error_Exit:  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;  
  
Normal_Exit:  
  
end try      
begin catch       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;  
end catch;  
  