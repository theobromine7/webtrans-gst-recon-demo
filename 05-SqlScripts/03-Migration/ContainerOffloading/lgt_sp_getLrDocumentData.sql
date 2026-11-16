if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getLrDocumentData') and type = 'P')
begin
   drop procedure lgt_sp_getLrDocumentData;
end
go
-- lgt_sp_getLrDocumentData '57735'
create procedure lgt_sp_getLrDocumentData
(
 @sLrNos nvarchar(max)
)
as
begin try
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint;

 select  h.row_id                                  as RowId,
         h.lr_id                                   as LR_No,
         convert(varchar(10), h.creation_dt, 23)   as [Date],
         h.container_no                            as Container_No,
         lhs.Driver_Mobile_No                      as Driver_Mobile_No
 from    tbl_lr_head h
 outer apply
 (
    select top (1)
           nullif(ltrim(rtrim(convert(nvarchar(50), lh.driver_contact))), N'') as Driver_Mobile_No
    from   tbl_gdm_details gd
    inner join tbl_lhs_det ld
            on ld.lhs_gdm2gdm_head = gd.gdm_det2gdm_head
    inner join tbl_lhs_head lh
            on lh.row_id = ld.lhs_det2lhs_head
    where  gd.lr_dispatched2lr_head = h.row_id
      and  lh.cancelled_on is null                                   -- ignore cancelled LHS
      and  nullif(ltrim(rtrim(convert(nvarchar(50), lh.driver_contact))), N'') is not null
    order by lh.create_dt desc, lh.row_id desc                       -- latest LHS wins
 ) lhs
 where   convert(nvarchar(100), h.lr_id) in
         (
            select ltrim(rtrim(value))
            from   string_split(isnull(@sLrNos, N''), N',')
            where  ltrim(rtrim(value)) <> N''
         )
 order by h.creation_dt desc, h.lr_id;

end try
begin catch
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;
go