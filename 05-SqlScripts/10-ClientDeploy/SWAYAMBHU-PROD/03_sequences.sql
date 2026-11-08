/* WEBTRANS_SWAYAMBHU (production, 103.117.50.169,1044) - 03 row-id sequences for the Ionic / Angular CN save (decided 2026-10-27).
   The legacy web app keeps saving here and numbers its rows from tbl_rowids offsets
   (lr_head tbl_id 20, lr_details 25, bus_cust 101, address 8); Insert_LR_SP is NOT changed for now.
   Each sequence therefore starts 200,000 above the highest row id in use - the larger of the
   table's max(row_id) and the legacy counter's next value (2^28 + offset) - computed when this
   runs, so the legacy counter needs 200,000 more rows before it can reach an id the app issued.
   No DEFAULT is attached to row_id (the ORM passes it). An existing sequence is left unchanged.
   Run with sqlcmd -I. */
set nocount on;
declare @aSeq table (seq sysname, tbl sysname, tbl_id int);
insert into @aSeq values
    ('seq_lr_head',  'tbl_lr_head',    20),
    ('seq_lr_det',   'tbl_lr_details', 25),
    ('seq_bus_cust', 'tbl_bus_cust',   101),
    ('seq_address',  'tbl_address',    8);
declare @sSeq sysname, @sTbl sysname, @nTblId int, @nMax bigint, @nLegacy bigint, @nFirst bigint, @sSql nvarchar(max);
declare c cursor local fast_forward for select seq, tbl, tbl_id from @aSeq;
open c; fetch next from c into @sSeq, @sTbl, @nTblId;
while @@fetch_status = 0
begin
    set @sSql = N'select @n = isnull(max(row_id), 0) from dbo.' + quotename(@sTbl);
    exec sp_executesql @sSql, N'@n bigint output', @n = @nMax output;
    set @nLegacy = (select power(cast(2 as bigint), 28) + offset from tbl_rowids where tbl_id = @nTblId);
    set @nFirst = (case when isnull(@nLegacy, 0) > @nMax then @nLegacy else @nMax end) + 200000;
    if not exists (select 1 from sys.sequences where name = @sSeq)
    begin
        set @sSql = N'create sequence dbo.' + quotename(@sSeq) + N' as int start with ' + cast(@nFirst as nvarchar(20)) + N' increment by 1 no cache;';
        exec sp_executesql @sSql;
        set @sSql = N'grant update on object::dbo.' + quotename(@sSeq) + N' to public;';
        exec sp_executesql @sSql;
        print 'created ' + @sSeq + ' starting at ' + cast(@nFirst as varchar(20)) + ' (max row_id ' + cast(@nMax as varchar(20)) + ', legacy next ' + isnull(cast(@nLegacy as varchar(20)), '-') + ')';
    end
    else print @sSeq + ' already exists - left unchanged';
    fetch next from c into @sSeq, @sTbl, @nTblId;
end
close c; deallocate c;
go
