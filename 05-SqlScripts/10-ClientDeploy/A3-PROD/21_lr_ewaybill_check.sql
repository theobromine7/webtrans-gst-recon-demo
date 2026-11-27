/* lgt_sp_lr_ewaybill_check - is an e-way bill number already used on another CN? (2026-10-28)

   Called by the Ionic CN page before it fetches an e-way bill (through LGT_TOOLS / executesp), so the
   operator is told at once that the number is already booked and the external fetch is skipped. The hard
   guarantee is still the save-time guard in lgt_sp_lr_ewaybill_sync; this is the early, friendly check.

   @nExcludeLrHead: the CN being edited (its own rows must not count as a clash); pass -1 for a new CN.
   Returns one row: status (1 = already used elsewhere, 0 = free), ExistingCnId, ReturnMSg.
   Same on every client. Run with sqlcmd -I. */
create or alter procedure dbo.lgt_sp_lr_ewaybill_check
    @sEwayBillNo varchar(50),
    @nExcludeLrHead int = -1
as
begin
    set nocount on;
    declare @sEwb varchar(50) = replace(ltrim(rtrim(isnull(@sEwayBillNo, ''))), ' ', '');
    declare @nLr int = null, @sCn varchar(50) = '';

    if len(@sEwb) > 10
        select top 1 @nLr = b.lr_id2lr_head
        from tbl_lr_ewaybills b with (nolock)
        where b.eway_bill_no = @sEwb
          and isnull(b.lr_id2lr_head, -1) <> isnull(@nExcludeLrHead, -1);

    if @nLr is not null
        select @sCn = isnull(lr_id, '') from tbl_lr_head where row_id = @nLr;

    select
        case when @nLr is null then 0 else 1 end as status,
        @sCn as ExistingCnId,
        case when @nLr is null then ''
             else 'E-Way Bill ' + @sEwb + ' is already used in CN ' + @sCn + '. It cannot be added to another CN.'
        end as ReturnMSg;
end
go
