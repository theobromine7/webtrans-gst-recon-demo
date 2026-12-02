/*
	JAILAXMI (WEBTRANS_JAILAXMIANGULAR) - LR number generator used by the
	Angular / Ionic CN save (lgt_sp_postSaveLrEntity).

	The legacy app still books LRs through jwf_sp_lr_postInsertLrEntry on this
	database, so both have to consume the SAME series and the SAME counter.

	That legacy procedure, for GC id scheme 1 (LR is isautonum = 1 on this DB),
	does this:

	  * counter row : tbl_num_sch_forlr
	                  src_tbl_id = 20, des_tbl_id = 12,
	                  rel_nm = 'lr_frm2branch', des_row_id = branch
	  * year        : last two digits of the latest TBL_FIN_YEAR
	  * number      : year + branch_id + zero padding to SERIES_LENGTH,
	                  e.g. 26 + BGM + 00009 = 26BGM00009
	  * it USES the counter value as the number, then stores counter + 1
	  * no row yet  : insert one with cntr = 1, row_id from sp_CreateRowID
	                  tbl_id 66

	The previous version of this procedure used the current calendar year and
	used cntr + 1 as the number (storing that same value). That is one number
	out of step with the legacy procedure: after an Angular save the next
	legacy save tried the number that had just been used, and after a legacy
	save Angular skipped a number. It also read the counter with nolock, so two
	saves could take the same number. That is the duplicate LR_ID conflict.

	This version reproduces the legacy procedure exactly, with two safeguards:
	  * the counter row is read with UPDLOCK, HOLDLOCK. The caller runs inside
	    the ORM save transaction, so a concurrent legacy save waits instead of
	    taking the same number.
	  * if a generated number already exists in tbl_lr_head it is skipped (the
	    counter advances) instead of failing the unique index.

	Signature is unchanged: @LoginBrachID is the CN's lr_created_at2branch.
*/
if exists (select 1 from sys.objects where lower(name) = lower('lgt_sp_GetSeriesNumber_LR') and type = 'P')
begin
    drop procedure dbo.lgt_sp_GetSeriesNumber_LR;
end
go

create procedure dbo.lgt_sp_GetSeriesNumber_LR
    @LoginBrachID int,
    @SeriesNumber varchar(15) output
as
begin
    set nocount on;

    declare @nSerLen int,
            @sBranchId varchar(10),
            @sYear varchar(2),
            @nCntr int,
            @sCntr varchar(10),
            @nPad int,
            @sNewLrId varchar(30),
            @nNumSchRowId bigint,
            @nGuard int = 0;

    select @nSerLen = isnull(try_convert(int, def_value), 11)
    from tbl_app_config_var
    where var_name = 'SERIES_LENGTH';

    select @sBranchId = ltrim(rtrim(branch_id))
    from tbl_branch
    where row_id = @LoginBrachID;

    if isnull(@sBranchId, '') = ''
    begin
        raiserror('Branch %d has no branch_id; cannot number the LR.', 16, 1, @LoginBrachID);
        return;
    end;

    -- Same year as jwf_sp_lr_postInsertLrEntry (latest financial year, not the
    -- calendar year). Fall back to the current year if TBL_FIN_YEAR is empty.
    select @sYear = right(cast(year(max(year1)) as varchar(4)), 2)
    from tbl_fin_year;

    if isnull(@sYear, '') = ''
        set @sYear = right(cast(year(getdate()) as varchar(4)), 2);

    -- Lock the branch's number-scheme row until the save transaction commits.
    select @nCntr = cntr
    from tbl_num_sch_forlr with (updlock, holdlock)
    where src_tbl_id = 20
      and des_tbl_id = 12
      and rel_nm = 'lr_frm2branch'
      and des_row_id = @LoginBrachID;

    if @nCntr is null
    begin
        -- The old generator could insert the row without a counter (NULL).
        if exists (select 1 from tbl_num_sch_forlr with (updlock, holdlock)
                   where src_tbl_id = 20
                     and des_tbl_id = 12
                     and rel_nm = 'lr_frm2branch'
                     and des_row_id = @LoginBrachID)
        begin
            update tbl_num_sch_forlr
            set cntr = 1, updatedate = getdate()
            where src_tbl_id = 20
              and des_tbl_id = 12
              and rel_nm = 'lr_frm2branch'
              and des_row_id = @LoginBrachID;
        end
        else
        begin
            exec sp_CreateRowID 1, 66, @nNumSchRowId output;

            insert into tbl_num_sch_forlr
                  (row_id, src_tbl_id, des_tbl_id, rel_nm, des_row_id, cntr, createdate, updatedate)
            values
                  (@nNumSchRowId, 20, 12, 'lr_frm2branch', @LoginBrachID, 1, getdate(), getdate());
        end;

        set @nCntr = 1;
    end;

    if @nCntr < 1
        set @nCntr = 1;

    while 1 = 1
    begin
        set @sCntr = ltrim(cast(@nCntr as varchar(10)));
        set @nPad = @nSerLen - (len(@sYear) + len(@sBranchId) + len(@sCntr));

        if @nPad > 0
            set @sNewLrId = @sYear + @sBranchId + replicate('0', @nPad) + @sCntr;
        else
            set @sNewLrId = @sYear + @sBranchId + @sCntr;

        set @sNewLrId = substring(ltrim(@sNewLrId), 1, 15);

        if not exists (select 1 from tbl_lr_head with (nolock) where lr_id = @sNewLrId)
            break;

        set @nGuard = @nGuard + 1;
        if @nGuard >= 1000
        begin
            raiserror('LR number generation skipped 1000 numbers already in use for branch %d.', 16, 1, @LoginBrachID);
            return;
        end;

        set @nCntr = @nCntr + 1;
    end;

    -- Legacy jwf_sp_lr_postInsertLrEntry stores the NEXT counter after using
    -- this number. Keeping that convention is what keeps both apps in step.
    update tbl_num_sch_forlr
    set cntr = @nCntr + 1, updatedate = getdate()
    where src_tbl_id = 20
      and des_tbl_id = 12
      and rel_nm = 'lr_frm2branch'
      and des_row_id = @LoginBrachID;

    set @SeriesNumber = @sNewLrId;
end;
go
