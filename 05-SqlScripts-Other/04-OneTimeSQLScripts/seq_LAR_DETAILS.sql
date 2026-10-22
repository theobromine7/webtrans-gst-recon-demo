/* seq_LAR_DETAILS */
declare @start_value int;
DECLARE @seq_name NVARCHAR(128) = 'seq_LAR_DETAILS'; -- Sequence name

if not exists (
	select 1	from sys.objects where type = 'SO' and lower(name) = lower(@seq_name)	
) begin

select @start_value = (max(row_id) +2000) from TBL_LAR_DETAILS

DECLARE @sql NVARCHAR(MAX);

SET @sql = N'CREATE SEQUENCE ' + QUOTENAME(@seq_name) + ' START WITH ' + CAST(@start_value AS NVARCHAR(20)) + 'INCREMENT BY 1 MINVALUE -2147483648 MAXVALUE 2147483647 CACHE;';

EXEC sp_executesql @sql;


	print 'new Seq '+@seq_name+' created';
end else
	print 'new Seq '+@seq_name+'  already exists';
		
go
