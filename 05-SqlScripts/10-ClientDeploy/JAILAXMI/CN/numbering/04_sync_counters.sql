/*
	JAILAXMI - bring every branch's LR counter to the next unused number.

	The legacy jwf_sp_lr_postInsertLrEntry uses tbl_num_sch_forlr.cntr as the
	number and stores cntr + 1. If cntr points at a number that already exists
	in tbl_lr_head, the legacy save fails with the unique LR_ID violation.

	This was true for VIJ / BGM / BNG because the old Angular generator had used
	the same number and left the counter on it. The fixed Angular generator
	(01_lgt_sp_GetSeriesNumber_LR.sql) skips used numbers, but the legacy
	procedure does not, so the counter itself has to be moved forward.

	The script is idempotent: it leaves the counter at the first unused number.
	Run it once after 01/02 and again if a counter is ever restored from an old
	backup. It does not create an LR or consume a number.
*/
set nocount on;

declare @serlen int,
        @sYear varchar(2),
        @nBranchRowId int,
        @sBranchId varchar(10),
        @nCntr int,
        @sCntr varchar(10),
        @nPad int,
        @sCandidate varchar(30),
        @nGuard int;

select @serlen = isnull(try_convert(int, def_value), 11)
from tbl_app_config_var
where var_name = 'SERIES_LENGTH';

select @sYear = right(cast(year(max(year1)) as varchar(4)), 2)
from tbl_fin_year;

if isnull(@sYear, '') = ''
    set @sYear = right(cast(year(getdate()) as varchar(4)), 2);

declare branches cursor local fast_forward for
    select n.des_row_id, b.branch_id, isnull(n.cntr, 1)
    from tbl_num_sch_forlr n
    join tbl_branch b on b.row_id = n.des_row_id
    where n.src_tbl_id = 20
      and n.des_tbl_id = 12
      and n.rel_nm = 'lr_frm2branch'
    order by n.des_row_id;

open branches;
fetch next from branches into @nBranchRowId, @sBranchId, @nCntr;

while @@fetch_status = 0
begin
    set @nGuard = 0;

    while 1 = 1
    begin
        set @sCntr = ltrim(cast(@nCntr as varchar(10)));
        set @nPad = @serlen - (len(@sYear) + len(@sBranchId) + len(@sCntr));

        if @nPad > 0
            set @sCandidate = @sYear + @sBranchId + replicate('0', @nPad) + @sCntr;
        else
            set @sCandidate = @sYear + @sBranchId + @sCntr;

        set @sCandidate = substring(ltrim(@sCandidate), 1, 15);

        if not exists (select 1 from tbl_lr_head with (nolock) where lr_id = @sCandidate)
            break;

        set @nCntr = @nCntr + 1;
        set @nGuard = @nGuard + 1;

        if @nGuard >= 1000
        begin
            raiserror('Counter for branch %s skipped 1000 used LR numbers; check tbl_lr_head.', 16, 1, @sBranchId);
            break;
        end;
    end;

    update tbl_num_sch_forlr
    set cntr = @nCntr, updatedate = getdate()
    where src_tbl_id = 20
      and des_tbl_id = 12
      and rel_nm = 'lr_frm2branch'
      and des_row_id = @nBranchRowId;

    print 'Branch ' + @sBranchId + ': counter set to ' + cast(@nCntr as varchar(10)) + ' (next ' + @sCandidate + ')';

    fetch next from branches into @nBranchRowId, @sBranchId, @nCntr;
end;

close branches;
deallocate branches;
go
