/* 
   Date         : 8-7-2024
   SP Name      : lgt_sp_getControllingReportingBranches
   Description  : Get controlling branches (to branches from GDM page) and child branches
   Calling 		 : Gets called from GDM combo to get to controlling branches and after got to branch it's associated 
                  child branches
	Usage notes  : @sContext = 'RWF' called from combo framework. = 'GDM' called by GDM UI code
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getcontrollingreportingbranches' and type = 'P')
begin
   drop procedure lgt_sp_getControllingReportingBranches;
end

go

create procedure lgt_sp_getControllingReportingBranches(
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000),
	@sContext varchar(3),
	@sLoginBranchRowId varchar(15),
	@sControllingBranchRowId varchar(15)	
)   
as
begin
	declare @nBranchActiveRowId  int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE'),
			@nControllingBranchTypeRowId int = dbo.rwf_fn_getAppListElmRowId('BRANCH_TYPES','CONTROLLING_BRANCH'); 
   declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int), @nControllingBranchRowId int = cast(@sControllingBranchRowId as int);
   
   -- Called combo framework from GDM page controlling to Branch Combo control
   if (upper(@sContext) = 'RWF') begin
		select 
			a.row_id as Code, a.branch_name as Text, a.branch_id as BranchId, b.name as BranchType
		from tbl_branch a, tbl_app_list_elm b  
		where a.branch_type2app_elm = b.row_id
		and   a.branch_status2app_elm = @nBranchActiveRowId
		and   a.row_id <> @nLoginBranchRowId
		and   b.row_id = @nControllingBranchTypeRowId
		order by a.branch_name;   
   -- Called from GDM page ASAP combo select controlling branch this SP gets called to get child branches
   end else begin
		select 
			a.row_id as Code, a.branch_name as Text, a.branch_id as BranchId, b.name as BranchType
		from tbl_branch a, tbl_app_list_elm b  
		where a.branch_type2app_elm = b.row_id
		and   a.branch_status2app_elm = @nBranchActiveRowId
		and   a.row_id <> @nLoginBranchRowId
		and   a.rep_branch2branch = @nControllingBranchRowId
		order by a.branch_name;
   end;             
end;

go

/*
   exec lgt_sp_getControllingReportingBranches   
		@nTopRows = 10000,
		@sUserSearchText = '%',
		@sUmbrellaSearchText = '%',
		@sExcludeRowIds = '',
		@sContext = 'GDM',
		@sLoginBranchRowId = '268436333',
		@sControllingBranchRowId = '268436224'   
*/