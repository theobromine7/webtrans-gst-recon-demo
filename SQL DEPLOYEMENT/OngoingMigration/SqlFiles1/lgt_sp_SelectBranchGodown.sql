if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectBranchGodown') and type = 'P')
begin
   drop procedure lgt_sp_SelectBranchGodown;
end

go

          
      
                
      
                
CREATE procedure [dbo].[lgt_sp_SelectBranchGodown] (                
 @nTopRows int,                
 @sUserSearchText varchar(30),                
 @sUmbrellaSearchText varchar(30),                
 @sExcludeRowIds varchar(2000),            
 @sLoginBranchRowId int            
)                
as                    
begin try                    
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                
      declare @branch_type2app_elm int;          
           
   select @branch_type2app_elm=a.row_id from TBL_APP_LIST_ELM a with(nolock)        
inner join TBL_APP_LIST b with(nolock) on a.list_elm2app_list=b.row_id        
where b.list_ref='BRANCH_TYPES' and a.elm_ref='GODOWN_ONLY'        
          
          
    
 select top (@nTopRows)                
  row_id as Code, branch_name as Text  from TBL_BRANCH     
  where branch_type2app_elm=@branch_type2app_elm     
  and rep_branch2branch = @sLoginBranchRowId    
  and   branch_name like @sUserSearchText      
  order by branch_name    
goto Normal_Exit;                
                
Custom_Error_Exit:                
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                
                
Normal_Exit:                
                
end try                    
begin catch                     
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                
end catch; 
