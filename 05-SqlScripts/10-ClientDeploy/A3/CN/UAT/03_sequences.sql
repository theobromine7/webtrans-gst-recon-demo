/* A3UAT (copied from SWAYAMBHUUAT-CN/02_sequences.sql) - row-id sequences for the Angular/Ionic CN save.

   The legacy app numbers these tables itself: row_id = 2^28 + tbl_rowids.offset
   (sp_CreateRowID; lr_head = tbl_id 20, lr_charges 21, lr_details 25,
   address 8, bus_cust 101). It keeps writing here, so the sequences must never
   hand out a number the legacy counter can reach.

   Each sequence therefore starts in its own block at 2^28 + 100,000,000
   (368,435,456) - about 100 million rows above where the legacy counters are
   today (largest A3 offset ~0.55M) - instead of at max(row_id) + 1, which would
   collide with the very next legacy insert. 368,435,456 / 2^28 is still 1, so
   anything that decodes the site from a row_id keeps reading site 1.

   No DEFAULT is attached to row_id: the ORM and lgt_sp_* pass row_id
   explicitly, and the legacy app's inserts stay exactly as they are.
   lr_charges is not here - the ORM gets its id via jwf_sp_getNewRowId, i.e.
   the same tbl_rowids counter the legacy app uses.
   Safe to re-run. */
set nocount on;

declare @nStart bigint = 368435456;
declare @aSeq table (seq sysname, tbl sysname);
insert into @aSeq values
	('seq_lr_head', 'tbl_lr_head'),
	('seq_lr_det',  'tbl_lr_details'),
	('seq_bus_cust','tbl_bus_cust'),
	('seq_address', 'tbl_address');

declare @sSeq sysname, @sTbl sysname, @nMax bigint, @sSql nvarchar(max);
declare c cursor local fast_forward for select seq, tbl from @aSeq;
open c;
fetch next from c into @sSeq, @sTbl;
while @@fetch_status = 0
begin
	set @sSql = N'select @n = isnull(max(row_id), 0) from dbo.' + quotename(@sTbl);
	exec sp_executesql @sSql, N'@n bigint output', @n = @nMax output;

	if not exists (select 1 from sys.sequences where name = @sSeq)
	begin
		declare @nFirst bigint = case when @nMax >= @nStart then @nMax + 1 else @nStart end;
		set @sSql = N'create sequence dbo.' + quotename(@sSeq) + N' as int start with '
			+ cast(@nFirst as nvarchar(20)) + N' increment by 1 no cache;';
		exec sp_executesql @sSql;
		set @sSql = N'grant update on object::dbo.' + quotename(@sSeq) + N' to public;';
		exec sp_executesql @sSql;
		print 'created ' + @sSeq + ' starting at ' + cast(@nFirst as varchar(20));
	end
	else
		print @sSeq + ' already exists - left unchanged';

	fetch next from c into @sSeq, @sTbl;
end
close c;
deallocate c;
go

