/*
	JAILAXMI - read-only check of the LR series.

	The cursor part calls lgt_sp_GetSeriesNumber_LR for every branch that has an
	LR counter row and then ROLLS BACK, so no number is consumed. Run it after
	the two deploy scripts to confirm the generated numbers.
*/
set nocount on;

select b.row_id, b.branch_id, b.branch_name, n.cntr,
       (select max(lh.lr_id) from tbl_lr_head lh where lh.lr_created_at2branch = b.row_id) as last_lr_id,
       (select count(*) from tbl_lr_head lh where lh.lr_created_at2branch = b.row_id) as lr_count
from tbl_branch b
left join tbl_num_sch_forlr n
       on n.des_row_id = b.row_id
      and n.src_tbl_id = 20
      and n.des_tbl_id = 12
      and n.rel_nm = 'lr_frm2branch'
order by b.row_id;

begin tran;

declare @nBranch int, @sNumber varchar(15);
declare branches cursor local fast_forward for
    select des_row_id
    from tbl_num_sch_forlr
    where src_tbl_id = 20
      and des_tbl_id = 12
      and rel_nm = 'lr_frm2branch'
      and des_row_id in (select row_id from tbl_branch)
    order by des_row_id;

open branches;
fetch next from branches into @nBranch;
while @@fetch_status = 0
begin
    set @sNumber = null;
    exec lgt_sp_GetSeriesNumber_LR @nBranch, @sNumber output;
    select @nBranch as branch_row_id, @sNumber as next_lr_id;
    fetch next from branches into @nBranch;
end;
close branches;
deallocate branches;

rollback;
print 'Verification rolled back - no numbers consumed.';
go
