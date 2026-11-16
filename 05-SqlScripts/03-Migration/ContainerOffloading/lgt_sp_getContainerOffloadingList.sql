if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getContainerOffloadingList') and type = 'P')
begin
   drop procedure lgt_sp_getContainerOffloadingList;
end
go

create procedure lgt_sp_getContainerOffloadingList
(
 @sFromDate nvarchar(20),     -- yyyy-MM-dd
 @sToDate   nvarchar(20)      -- yyyy-MM-dd
)
as
begin try
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint;
 declare @dFrom date = try_convert(date, @sFromDate, 23);
 declare @dTo   date = try_convert(date, @sToDate, 23);

 select  h.row_id                                    as RowId,
         h.filename                                  as File_Name,
         stuff((select distinct N', ' + convert(nvarchar(50), l.lr_id)
                from   tbl_container_document d
                inner join tbl_lr_head l on l.row_id = d.lr_no2lr_head
                where  d.containerdocument2_container = h.row_id
                for xml path(N''), type).value(N'.', N'nvarchar(max)'), 1, 2, N'')   as LR_Nos,
         stuff((select distinct N', ' + convert(nvarchar(100), d.container_no)
                from   tbl_container_document d
                where  d.containerdocument2_container = h.row_id
                  and  nullif(ltrim(rtrim(d.container_no)), N'') is not null
                for xml path(N''), type).value(N'.', N'nvarchar(max)'), 1, 2, N'')   as Container_Nos,
         stuff((select distinct N', ' + convert(nvarchar(50), d.driver_mobile_no)
                from   tbl_container_document d
                where  d.containerdocument2_container = h.row_id
                  and  nullif(ltrim(rtrim(d.driver_mobile_no)), N'') is not null
                for xml path(N''), type).value(N'.', N'nvarchar(max)'), 1, 2, N'')   as Driver_Mobile_Nos,
         convert(varchar(10), h.create_dt, 23)       as [Date]
 from    tbl_container_head h
 where   h.status = 1                                -- Closed = saved entries
   and   (@dFrom is null or cast(h.create_dt as date) >= @dFrom)
   and   (@dTo   is null or cast(h.create_dt as date) <= @dTo)
 order by h.create_dt desc, h.row_id desc;

end try
begin catch
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;
go