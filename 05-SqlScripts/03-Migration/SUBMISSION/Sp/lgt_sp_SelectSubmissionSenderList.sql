  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectSubmissionSenderList') and type = 'P')
begin
   drop procedure lgt_sp_SelectSubmissionSenderList;
end

go

  
create procedure [dbo].[lgt_sp_SelectSubmissionSenderList] (    
 @nTopRows int,    
 @sUserSearchText varchar(30),    
 @sUmbrellaSearchText varchar(30),    
 @sExcludeRowIds varchar(2000),    
 @sLoginBranchRowId varchar(15)      
)    
as        
begin try        
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';    
 declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);     
     
  
 select coreqry.* from     
 (    
 select top (@nTopRows)    
   c.salutation + ' ' + c.fname + ' ' + c.lname as Text, c.row_id as Code from tbl_contact c with(nolock)  inner join  TBL_APP_LIST_ELM a with(nolock)   
on a.row_id=c.contact_role2app_elm  
where a.elm_ref='EMPLOYEE'   
 ) coreqry    
 where coreqry.Text like @sUserSearchText    
 order by coreqry.Text    
     
goto Normal_Exit;    
    
Custom_Error_Exit:    
 raiserror (@sCustomErrMsg, 0, 0) with nowait;    
    
Normal_Exit:    
    
end try        
begin catch         
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();    
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;    
end catch;    