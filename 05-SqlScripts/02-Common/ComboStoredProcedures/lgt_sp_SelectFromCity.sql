 
 if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectFromCity' and type = 'P')
begin
   drop procedure lgt_sp_SelectFromCity;
end

go      
-- lgt_sp_SelectFromCity 500,'%','%','',100001144,'10029'
create procedure [dbo].[lgt_sp_SelectFromCity] (                        
 @nTopRows int,                        
 @sUserSearchText varchar(30),                        
 @sUmbrellaSearchText varchar(30),                        
 @sExcludeRowIds varchar(2000),
 @sLoginBranchRowId int   =0  ,
 @StateRowId VARCHAR(50) = ''
)                        
as                            
begin try        
--select * from TBL_city    
                     
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                        
    --  declare @vehicle_status2app_elm int;     
   
    
 select top (@nTopRows)                        
  row_id as Code, city_name as Text  from TBL_city           
  where  city_name like @sUserSearchText  
  and( isnull(@StateRowId,'') = '' or city2state = try_cast(@StateRowId as int))
  order by city_name            
goto Normal_Exit;                        
                        
Custom_Error_Exit:                        
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                        
                        
Normal_Exit:                        
                        
end try                            
begin catch                             
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                        
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                        
end catch; 