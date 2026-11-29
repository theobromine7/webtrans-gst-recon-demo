if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetSeriesNumber_LR') and type = 'P')
begin
   drop procedure lgt_sp_GetSeriesNumber_LR;
end

go
/*
	A3UAT version of lgt_sp_GetSeriesNumber_LR (decided 2026-10-15).

	A3 branches book on PREPRINTED stationery: users key a 6-digit LR number and
	tbl_num_sch had no LR counters. In the app, a CN number the user types is used
	as is (lgt_sp_postSaveLrEntity, IsManualCN). Only when no number is typed does
	this SP run, and it reproduces the 'autonum' branch of A3's legacy Insert_LR_SP:

	  * counter row : tbl_num_sch where src_tbl_id = 20 and des_row_id = branch
	                  and rel_nm = 'lr_frm2branch' (des_tbl_id = 12)
	  * number      : YY + branch_id + zero padding to 10 + cntr, e.g. 2600100001
	                  (YY + branch_id + cntr when it no longer fits), cut to 10 chars
	  * then        : cntr = cntr + 1 for that branch's src 20 rows
	  * no row yet  : one is added with cntr = 1, row_id from sp_CreateRowID tbl_id 66

	One deliberate difference: legacy declares @branch_id char(2), which cuts
	'001' and '003' (PUNE, KOLKATA) to the same '00' and would give two branches the
	same numbers. The full branch_id is used here. These 10-char numbers cannot
	collide with the 6-digit pre-printed ones; a number already in tbl_lr_head is
	skipped anyway.

	The counter row is read with updlock, holdlock inside the ORM save transaction,
	so a concurrent save on the same branch waits for this one to commit.
	Signature unchanged: @LoginBrachID is the CN's lr_created_at2branch.
*/
create procedure dbo.lgt_sp_GetSeriesNumber_LR
	@LoginBrachID int,
	@SeriesNumber varchar(15) output
as
begin
	set nocount on;

	declare @nSerLen int = 10,             -- A3 legacy Insert_LR_SP: set @serLen = 10
	        @sYear char(2) = right(year(getdate()), 2),
	        @sBranchId varchar(10),
	        @nCntr int,
	        @sCntr varchar(10),
	        @nPad int,
	        @nNumSchRowId bigint,
	        @nGuard int = 0;

	select @sBranchId = rtrim(ltrim(branch_id)) from tbl_branch with (nolock) where row_id = @LoginBrachID;
	if isnull(@sBranchId, '') = ''
	begin
		raiserror('Branch %d has no branch_id; cannot number the LR.', 16, 1, @LoginBrachID);
		return;
	end;

	select @nCntr = cntr
	from tbl_num_sch with (updlock, holdlock)
	where src_tbl_id = 20 and des_row_id = @LoginBrachID and rel_nm = 'lr_frm2branch';

	if isnull(@nCntr, 0) = 0
	begin
		if not exists (select 1 from tbl_num_sch with (updlock, holdlock)
		               where src_tbl_id = 20 and des_tbl_id = 12 and rel_nm = 'lr_frm2branch'
		                 and des_row_id = @LoginBrachID)
		begin
			exec sp_CreateRowID 1, 66, @nNumSchRowId output;
			insert into tbl_num_sch (row_id, src_tbl_id, des_tbl_id, rel_nm, des_row_id, cntr, createdate, updatedate)
			values (@nNumSchRowId, 20, 12, 'lr_frm2branch', @LoginBrachID, 1, getdate(), getdate());
		end;
		set @nCntr = 1;
	end;

	while 1 = 1
	begin
		set @sCntr = ltrim(cast(@nCntr as varchar(10)));
		set @nPad = @nSerLen - (len(@sYear) + len(@sBranchId) + len(@sCntr));

		if @nPad > 0
			set @SeriesNumber = @sYear + @sBranchId + replicate('0', @nPad) + @sCntr;
		else
			set @SeriesNumber = @sYear + @sBranchId + @sCntr;
		set @SeriesNumber = substring(ltrim(@SeriesNumber), 1, 10);

		-- consume this number exactly as the legacy code does
		update tbl_num_sch set cntr = cntr + 1, updatedate = getdate()
		where src_tbl_id = 20 and des_row_id = @LoginBrachID;

		if not exists (select 1 from tbl_lr_head with (nolock) where lr_id = @SeriesNumber)
			break;

		set @nGuard = @nGuard + 1;
		if @nGuard >= 1000
		begin
			raiserror('LR number generation skipped 1000 numbers already in use for branch %d.', 16, 1, @LoginBrachID);
			return;
		end;
		set @nCntr = @nCntr + 1;
	end;
end;
go
