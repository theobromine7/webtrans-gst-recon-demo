if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectCommonPkgList') and type = 'P')
begin
   drop procedure lgt_sp_SelectCommonPkgList;
end

go

          
      
                
      
                
CREATE procedure [dbo].[lgt_sp_SelectCommonPkgList] (                
 @nTopRows int,                
 @sUserSearchText varchar(30),                
 @sUmbrellaSearchText varchar(30),                
 @sExcludeRowIds varchar(2000),            
 @sLoginBranchRowId int            
)                
as                    
begin try                    
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                
      declare @tStatus int;          
           
      
          
          
select top(@nTopRows) a.name as Text,a.row_id as Code from TBL_APP_LIST_ELM a inner join TBL_APP_LIST b on a.list_elm2app_list=b.row_id    
where b.list_ref='PACKAGING_TYPES' and     
a.name like @sUserSearchText                 
                 
goto Normal_Exit;                
                
Custom_Error_Exit:                
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                
                
Normal_Exit:                
                
end try                    
begin catch                     
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                
end catch; 


