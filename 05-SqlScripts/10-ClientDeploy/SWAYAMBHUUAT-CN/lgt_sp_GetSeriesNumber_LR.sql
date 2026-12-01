if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetSeriesNumber_LR') and type = 'P')
begin
   drop procedure lgt_sp_GetSeriesNumber_LR;
end

go
/*
	SWAYAMBHUUAT version of lgt_sp_GetSeriesNumber_LR.

	The legacy app is still booking LRs on this database, so CNs saved from the
	Angular / Ionic app must come out of the SAME series, not a second one.
	This reproduces the 'autonum' branch of the legacy Insert_LR_SP exactly:

	  * counter row : tbl_num_sch where src_tbl_id = 20 and des_row_id = branch
	                  and rel_nm = 'lr_frm2branch' (des_tbl_id = 12)
	  * number      : branch_id (3 chars) + zero padding to 12 + current cntr,
	                  e.g. BWD000117922; year + branch_id + cntr once the
	                  counter no longer fits (legacy quirk: year - 1)
	  * then        : cntr = cntr + 1 for that branch's src 20 rows
	  * no row yet  : one is added with cntr = 1, row_id from sp_CreateRowID
	                  tbl_id 66, as the legacy code does

	The counter row is read with updlock, holdlock. The caller
	(lgt_sp_postSaveLrEntity) runs inside the ORM save transaction, so the lock
	is held until commit and a legacy save on the same branch waits instead of
	taking the same number. A number that already exists in tbl_lr_head is
	skipped, never reused.

	Signature unchanged: @LoginBrachID is the CN's lr_created_at2branch.
*/
create procedure dbo.lgt_sp_GetSeriesNumber_LR
	@LoginBrachID int,
	@SeriesNumber varchar(15) output
as
begin
	set nocount on;

	declare @nSerLen int = 12,             -- legacy Insert_LR_SP: set @serLen = 12
	        @sBranchId varchar(3),
	        @nCntr int,
	        @sCntr varchar(10),
	        @nPad int,
	        @sYear char(2),
	        @nNumSchRowId bigint,
	        @nGuard int = 0;

	select @sBranchId = branch_id from tbl_branch with (nolock) where row_id = @LoginBrachID;
	if isnull(ltrim(rtrim(@sBranchId)), '') = ''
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
		set @nPad = @nSerLen - (len(@sBranchId) + len(@sCntr));

		if @nPad > 0
			set @SeriesNumber = @sBranchId + replicate('0', @nPad) + @sCntr;
		else
		begin
			set @sYear = cast(right(year(getdate()), 2) - 1 as varchar(2));
			set @SeriesNumber = @sYear + @sBranchId + @sCntr;
		end;
		set @SeriesNumber = substring(ltrim(@SeriesNumber), 1, 12);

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
