/* 
   Date          : 08-08-2025
   SP Name       : lgt_sp_getSiteBranchesForControllingBranches
   Description   : This SP will get all site branches for passed row ids of controlling branches, optionally filters on 
	                user assigned row id (which will be normally logged in user row id)
	                22-08-2025 Updated quick way to limit site branches to user assigned branches only	                
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getSiteBranchesForControllingBranches' and type = 'P')
begin
   drop procedure lgt_sp_getSiteBranchesForControllingBranches;
end

go

create procedure lgt_sp_getSiteBranchesForControllingBranches(
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000),
	@sReturnAllSiteBranches varchar(1), 
	@sControllingBranchRowIds varchar(max),
	@sLoginUserRowId varchar(15),
	@sFilterUserAssignedBranches varchar(1),
	@sUserAssignedBranchesModelStatus varchar(1)
)   
as
begin 
	declare @nBranchActiveRowId  int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE'),
		@nControllingBranchTypeRowId int = dbo.rwf_fn_getAppListElmRowId('BRANCH_TYPES','CONTROLLING_BRANCH'),
		@lReturnAllSiteBranches bit = cast(@sReturnAllSiteBranches as bit),
		@lFilterUserAssignedBranches bit = cast(@sFilterUserAssignedBranches as bit);
	declare @aControllingBranches table (branch_row_id int primary key);	
	
	declare @aUserBranches table (branch_row_id int primary key, user_row_id int);

	insert into @aUserBranches
	select distinct coreqry.branch_row_id, coreqry.row_id 
	from (
		select site_branch.row_id as branch_row_id, login_user.row_id
		from tbl_user login_user 
			inner join tbl_contact contact on contact.contact_user2user = login_user.row_id 
			inner join tbl_cntct_wrkng_brnch workingbranch on workingbranch.wrkng_cntact2contact = contact.row_id  
			inner join tbl_branch site_branch on site_branch.row_id = workingbranch.wrk_branch2branch 
		where login_user.row_id = cast(@sLoginUserRowId as int)
		and   site_branch.branch_type2app_elm <> @nControllingBranchTypeRowId
	) coreqry;
	
	/* Scenario 1 - Called from page load of report criteria forms, so select all branches but also send is user assigned flag for client side filtering */
	if (@lReturnAllSiteBranches > 0) begin
		select cast(coreqry.branch_row_id as varchar) as Code, coreqry.Text,
			coreqry.BranchId, coreqry.ActiveStatus,	coreqry.BranchType,	coreqry.ControllingBranchCode, coreqry.ControllingBranchText,
			case when isnull(user_branches.branch_row_id,0) = 0 then 0 else 1 end as IsLoginUserAssigned
		from (
			select 
				a.row_id as branch_row_id, a.branch_name as Text, a.branch_id as BranchId, 
				case when a.branch_status2app_elm = @nBranchActiveRowId then 1 else 0 end as ActiveStatus,		
					b.elm_ref as BranchType, cast(a.rep_branch2branch as varchar) as ControllingBranchCode, cb.branch_name as ControllingBranchText
			from tbl_branch a, tbl_app_list_elm b, tbl_branch cb
			where a.branch_type2app_elm = b.row_id
			and   a.rep_branch2branch = cb.row_id
			and   a.branch_type2app_elm <> @nControllingBranchTypeRowId
		) coreqry
		left outer join @aUserBranches user_branches on coreqry.branch_row_id = user_branches.branch_row_id
		order by coreqry.Text;		
	end else begin
		insert into @aControllingBranches (branch_row_id)
		select cast(val as int) 
		from dbo.fn_String_To_Table(@sControllingBranchRowIds, ',', 1); 
		
		/* Scenario 2 - Called from page load of report criteria forms, from branch dialog icon click - filter on logged in user */
		if (@lFilterUserAssignedBranches = 1)
			select top (@nTopRows)
				cast(a.row_id as varchar) as Code, a.branch_name as Text, a.branch_id as BranchId, 
				case when a.branch_status2app_elm = @nBranchActiveRowId then 1 else 0 end as ActiveStatus,		
					b.elm_ref as BranchType, cast(a.rep_branch2branch as varchar) as ControllingBranchCode, cb.branch_name as ControllingBranchText,
					0 as IsLoginUserAssigned
			from tbl_branch a, tbl_app_list_elm b, tbl_branch cb, @aUserBranches user_branches, @aControllingBranches cntr_branch
			where a.branch_type2app_elm = b.row_id
			and   a.rep_branch2branch = cb.row_id
			and   a.row_id = user_branches.branch_row_id
			and   a.rep_branch2branch = cntr_branch.branch_row_id
			and   a.branch_type2app_elm <> @nControllingBranchTypeRowId
			order by a.branch_name;
		
		/* Scenario 3 - Called from page load of report criteria forms, to branch dialog icon click - do not filter on logged in user */
		else 
			select top (@nTopRows)
				cast(a.row_id as varchar) as Code, a.branch_name as Text, a.branch_id as BranchId, 
				case when a.branch_status2app_elm = @nBranchActiveRowId then 1 else 0 end as ActiveStatus,		
					b.elm_ref as BranchType, cast(a.rep_branch2branch as varchar) as ControllingBranchCode, cb.branch_name as ControllingBranchText,
					0 as IsLoginUserAssigned
			from tbl_branch a, tbl_app_list_elm b, tbl_branch cb, @aControllingBranches cntr_branch
			where a.branch_type2app_elm = b.row_id
			and   a.rep_branch2branch = cb.row_id
			and   a.rep_branch2branch = cntr_branch.branch_row_id
			and   a.branch_type2app_elm <> @nControllingBranchTypeRowId
			order by a.branch_name;		
	end;	
end;

go

/*
	-- @sControllingBranchRowIds = contains all controlling branches as of 22-08-2025. BATCO
	exec lgt_sp_getSiteBranchesForControllingBranches
		@nTopRows = 3000,
		@sUserSearchText = '%',
		@sUmbrellaSearchText ='',
		@sExcludeRowIds = '',
		@sReturnAllSiteBranches = '0',
		@sControllingBranchRowIds = '368437132,268437135,268437120,368436922,368436854,100002007,368437113,100002006,368437125,100002018,100002005,100002011,100002009,368436904,100002016,100002014,100002013,268437137,268437138,268437139,100002022,100002002,100002021,100002020,100002038,368436816,100002040,100002032,100002030,100002027,100002031,100002275,368437127,100002033,100002045,1000,268436516,1001,268436786,268436712,1002,1003,100002029,100002028,100002053,1004,368436884,368436886,100002047,100002036,268436222,536872864,536872869,536872870,268437203,268436246,268436224,268437132,268436970,268436298,268436809,268437136,268436884,536872866,268437133,268436582,268436238,268436226,536872868,268436600,268436885,268436312,268437152,268436240,268436603,268436900,536872867,268436282,268436512,268436325,268436386,536872862,268436509,268436385,268437153,268436250,268437162,268436350,268436883,536872865,268436259,536872863,268436382,268436223,268436225,268436830,268436454,268436383,368436984,100002044,368436892,100002274,368437087,100002156,100002062,100002057,100002069,100002064,368436882,368436238,368436911,100002055,100002059,100002082,368436818,100002083,368437071,100002077,100002076,100002080,1005,368437107,100002090,100002091,100002085,368436815,1006,100002093,268436693,100002097,368437006,100002101,100002094,100002104,100002106,100002107,368436924,100002110,100002111,1007,268437143,100002112,1008,100002118,100002115,100002120,100002119,100002117,100002121,1009,100002129,368436998,100002139,368437115,100002140,368437012,100002131,100002133,100002137,368437069,100002148,100002145,100002146,100002154,100002152,368436908,100002149,100002161,100002159,368437000,100002163,268437150,100002166,100002173,100002171,100002172,100002170,1011,368437134,368436862,100002180,100002179,100002175,100002184,100002183,368436902,100002188,100002181,100002189,100002178,100002190,100002191,1012,368436900,1013,368437081,368436890,368436888,100002202,100002193,1014,100002197,100002200,368437129,100002196,368436996,368437002,368436920,100002204,100002203,368436898,100002207,100002211,368436820,1015,368437004,100002227,368436915,100002226,100002219,1016,100002234,100002215,100002222,100002220,368436822,100002221,368436992,1017,100002232,100002216,368436880,100002228,100002225,268437146,368436852,368437073,368436894,368436906,368436913,1018,100002252,100002249,368437131,100002251,368437119,100002242,100002243,368437075,368437117,368436909,100002261,100002260,368437023,368437025,368436917,100002269,100002268,100002271,368436919,100002272',
		@sLoginUserRowId = '268435925',
		@sFilterUserAssignedBranches = '0',
		@sUserAssignedBranchesModelStatus = '0';
*/