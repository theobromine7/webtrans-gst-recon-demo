if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectPreCntrToBranch') and type = 'P')
begin
   drop procedure [lgt_sp_SelectPreCntrToBranch];
end

go
  -- lgt_sp_SelectPreCntrToBranch 1500,'%','%%','',268436333
create procedure [dbo].[lgt_sp_SelectPreCntrToBranch] (  
 @nTopRows int,  
 @sUserSearchText varchar(30),  
 @sUmbrellaSearchText varchar(30),  
 @sExcludeRowIds varchar(2000),  
 @sLoginBranchRowId varchar(15)
 --@sCntBranchRowId varchar(15)  

)  
as      
begin try      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';  
 declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);  

 --declare @nBranchActiveRowId int = (  
 --  select b.row_id   
 --  from tbl_app_list_elm b, tbl_app_list a   
 --  where b.list_elm2app_list = a.row_id  
 --  and   a.list_ref = 'OBJECT_STATUS'  
 --  and   upper(b.elm_ref) = 'ACTIVE'  
 -- );  
  
 select   
  top (@nTopRows)  
  a.row_id as Code, a.branch_name as Text  
 from tbl_branch a   
 --where a.branch_type2app_elm = b.row_id  
 --and   a.branch_status2app_elm = @nBranchActiveRowId  
 --and   a.row_id <> @nLoginBranchRowId  
 --and   b.elm_ref in ('LOCATION', 'OWN_FRIANCHISE', 'THIRD_PARTY_FRIANCHISE')  
 --and   a.branch_name like @sUserSearchText 
 --And A.rep_branch2branch =@sCntBranchRowId
   
 order by a.branch_name;  
   
goto Normal_Exit;  
  
Custom_Error_Exit:  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;  
  
Normal_Exit:  
  
end try      
begin catch       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;  
end catch;  
  