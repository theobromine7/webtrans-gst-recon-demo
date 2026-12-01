/* lgt_sp_lr_ewaybill_sync - keep tbl_lr_ewaybills in step with an LR's item details, and stop the
   same e-way bill being used on two CNs (2026-10-28).

   tbl_lr_ewaybills holds one row per (e-way bill number, lr_detail, lr_head). The legacy web app fills
   it from Insert_LR_SP via jwf_sp_lr_ewaybill_inser_update; the Ionic / Angular save
   (lgt_sp_postSaveLrEntity) did not, so app-saved CNs had no rows here. This SP is called from
   lgt_sp_postSaveLrEntity after the details are saved, so:
     - add an e-way bill to a detail  -> a row is inserted here,
     - remove it (clear it, or delete the item line) -> the row is gone on the next save (delete + reinsert),
     - a number already used on a different CN -> RAISERROR, which rolls the whole save back (postSave runs
       inside the save transaction), so two CNs can never share an e-way bill.

   tbl_lr_details.eway_bill_no may be a single number (app) or a comma list (legacy); it is split inline
   with a recursive CTE, NOT dbo.Split, whose result column name differs by client (Data on CTS, Items on
   Swayambhu). Same script on every client. Run with sqlcmd -I. */
create or alter procedure dbo.lgt_sp_lr_ewaybill_sync
    @lr_row_id int
as
begin
    set nocount on;

    -- Every e-way bill number on this LR's current details: split on comma, de-space, keep real
    -- numbers (> 10 chars).
    declare @aEwb table (eway_bill_no varchar(50), lr_detail_id int);
    ;with cte as (
        select d.row_id as det, cast(null as nvarchar(50)) as token,
               cast(ltrim(rtrim(d.eway_bill_no)) + ',' as nvarchar(max)) as rest
        from tbl_lr_details d with (nolock)
        where d.lr_details2lr_head = @lr_row_id and isnull(ltrim(rtrim(d.eway_bill_no)), '') <> ''
        union all
        select det,
               cast(left(rest, charindex(',', rest) - 1) as nvarchar(50)),
               stuff(rest, 1, charindex(',', rest), '')
        from cte
        where charindex(',', rest) > 0
    )
    insert into @aEwb (eway_bill_no, lr_detail_id)
    select distinct replace(ltrim(rtrim(token)), ' ', ''), det
    from cte
    where token is not null
      and len(replace(ltrim(rtrim(token)), ' ', '')) > 10
    option (maxrecursion 0);

    -- Duplicate guard: is any of these numbers already recorded against a different CN?
    declare @dupEwb varchar(50), @dupLr int;
    select top 1 @dupEwb = e.eway_bill_no, @dupLr = b.lr_id2lr_head
    from @aEwb e
    join tbl_lr_ewaybills b with (nolock)
      on b.eway_bill_no = e.eway_bill_no
     and isnull(b.lr_id2lr_head, -1) <> @lr_row_id;
    if @dupEwb is not null
    begin
        declare @dupCn varchar(50) = (select top 1 lr_id from tbl_lr_head where row_id = @dupLr);
        raiserror('E-Way Bill %s is already used in CN %s. The same e-way bill cannot be added to another CN.', 16, 1, @dupEwb, @dupCn);
        return;
    end;

    -- Re-sync this LR's rows to exactly what the details now hold.
    delete from tbl_lr_ewaybills where lr_id2lr_head = @lr_row_id;
    insert into tbl_lr_ewaybills (eway_bill_no, lr_detail_id2lr_details, lr_id2lr_head)
    select eway_bill_no, lr_detail_id, @lr_row_id from @aEwb;
end
go
