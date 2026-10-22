if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectBuyer') and type = 'P')
begin
   drop procedure lgt_sp_SelectBuyer;
end

go   
  
CREATE procedure [dbo].[lgt_sp_SelectBuyer]    
(    
@nTopRows int,                     
@sUserSearchText varchar(30),                      
@sUmbrellaSearchText varchar(30),                  
@sExcludeRowIds varchar(2000)          
,@sLoginBranchRowId int   =0              
)                    
as                        
begin try        
             
declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                 
select top (@nTopRows) row_id as Code, (fname +' '+ mname + ' ' + Lname) as [Text]      
   from tbl_contact     
   where contact_role2app_elm=268435775 and other_role='BUYER'    
   and (fname +' '+ mname + ' ' + Lname) like @sUserSearchText     
        
order by Text         
goto Normal_Exit;                                           
Custom_Error_Exit:              
raiserror (@sCustomErrMsg, 0, 0) with nowait;                                      
Normal_Exit:                          
end try                           
begin catch                     
select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();         
raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;         
end catch;