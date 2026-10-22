

  
Alter procedure [dbo].[lgt_sp_SelectCommonAppUnit] (  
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

  
 select   
  top (@nTopRows)  ILE.row_id as Code ,ILE.name as Text,ILE.elm_ref as ElmRef
from TBL_APP_LIST_ELM ILE
Inner join  TBL_APP_LIST IL on IL.row_id=ILE.list_elm2app_list And ltrim(rtrim(IL.list_ref))='CONTRACT_CHARGE_APPLY'
Where --ILE.active=1  And
 ILE.name like @sUserSearchText
Order by ILE.name

goto Normal_Exit;  
  
Custom_Error_Exit:  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;  
  
Normal_Exit:  
  
end try      
begin catch       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;  
end catch;  
  