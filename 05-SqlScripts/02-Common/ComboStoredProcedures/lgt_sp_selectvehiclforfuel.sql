-- lgt_sp_selectvehiclforfuel 200,'%','%%',''
--  lgt_sp_selectvehiclforfuel 200,'%','%5911%',''
-- select * from TBL_VEHICLE_MASTER order by createdate desc

 if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_selectvehiclforfuel') and type = 'P')
begin
   drop procedure lgt_sp_selectvehiclforfuel;
end

go
  
CREATE procedure [dbo].lgt_sp_selectvehiclforfuel (                    
 @nTopRows int,                    
 @sUserSearchText varchar(30),                    
 @sUmbrellaSearchText varchar(30) ,  
 @sExcludeRowIds varchar(2000)    
)                    
as                        
begin try                        
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                    
         
 select top 200--(@nTopRows)                    
   vm.row_id as Code, 
   vm.rto_no as Text,
   fd.closedoldodo_meter as OLDOdometerClosing

   from TBL_VEHICLE_MASTER vm  with (nolock)
         left JOIN tbl_fuel_details fd with (nolock) on vm.row_id =fd.vehicle2vehicle  
		 left JOIN TBL_APP_LIST_ELM ELM with (nolock) on ELM.row_id =vm.vehicle_ownership2app_elm 
  --where         
  --   rto_no like @sUserSearchText
	 	WHERE 
		ELM.name ='Owned'

  AND	(
		vm.rto_no LIKE '%' + @sUserSearchText + '%'
		OR RIGHT(vm.rto_no, LEN(@sUserSearchText)) = @sUserSearchText
		)
  order by vm.rto_no  
  

goto Normal_Exit;                    
                    
Custom_Error_Exit:                    
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                    
                    
Normal_Exit:                    
                    
end try                        
begin catch                         
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                    
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                    
end catch;     
-------------------------------------------------------------------------------------  
--select  vehicle_ownership2app_elm,  * from TBL_VEHICLE_MASTER where rto_no='mh12pq1239'
--select * from TBL_APP_LIST where row_id =268435472
--select * from TBL_APP_LIST_ELM where list_elm2app_list=268435472
