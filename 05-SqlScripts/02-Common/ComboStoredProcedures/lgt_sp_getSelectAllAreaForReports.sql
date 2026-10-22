/* 
   Date          : 08-08-2025
   SP Name       : lgt_sp_getSiteBranchesForControllingBranches
   Description   : This SP will get all site branches for passed row ids of controlling branches, optionally filters on 
	                user assigned row id (which will be normally logged in user row id)
	                22-08-2025 Updated quick way to limit site branches to user assigned branches only	                
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getSelectAllAreaForReports' and type = 'P')
begin
   drop procedure lgt_sp_getSelectAllAreaForReports;
end

go

create procedure lgt_sp_getSelectAllAreaForReports(
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)   
--lgt_sp_getSelectAllAreaForReports 5000 ,'' , '',''
as
begin 
	declare @nBranchActiveRowId  int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE'),
		@nControllingBranchTypeRowId int = dbo.rwf_fn_getAppListElmRowId('BRANCH_TYPES','CONTROLLING_BRANCH')
		
			select top (@nTopRows)
				cast(a.row_id as varchar) as Code, a.name as Text
				--a.branch_id as BranchId 
				--case when a.branch_status2app_elm = @nBranchActiveRowId then 1 else 0 end as ActiveStatus,		
					--b.elm_ref as BranchType, cast(a.rep_branch2branch as varchar) as ControllingBranchCode, cb.branch_name as ControllingBranchText,
					--0 as IsLoginUserAssigned
			from TBL_AREA a
			--, tbl_app_list_elm b, tbl_branch cb
			--where a.branch_type2app_elm = b.row_id
			--and   a.rep_branch2branch = cb.row_id
			
			--and   a.branch_type2app_elm <> @nControllingBranchTypeRowId
			--order by a.branch_name;		
		
end;

go

