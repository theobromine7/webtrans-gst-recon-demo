if exists(select 1 from sys.objects where lower(name) = 'rwf_sp_create_seq_for_table' and type = 'P')
begin
   drop procedure rwf_sp_create_seq_for_table;
end   

go

create procedure rwf_sp_create_seq_for_table(@sTableName varchar(500), @sSeqName varchar(500))
as
begin
	declare @sSqlQry nvarchar(500) = '',@nMaxRowId int = 0;
	declare @sMaxRowIdParam nvarchar(100) = '@nMaxRowId int output';
	
	set @sTableName = lower(@sTableName);
	
	if exists(select 1 from sys.objects where upper(type) = 'SO' and lower(name) = lower(@sSeqName)) begin
		print replace('Sequence object ''{0}'' already exists', '{0}', @sSeqName);
		goto Normal_Exit;
	end;
	
	set @sSqlQry = concat('select @nMaxRowId = isnull(max(row_id), 0) + 2000 from ',@sTableName,';');
	exec sp_executesql @sSqlQry, @sMaxRowIdParam, @nMaxRowId = @nMaxRowId output;
	
	select @nMaxRowId;
	
	set @sSqlQry = 'create sequence {0} as int start with {1} increment by 1;';
	set @sSqlQry = replace(@sSqlQry, '{0}', @sSeqName);
	set @sSqlQry = replace(@sSqlQry, '{1}', cast(@nMaxRowId as varchar));
	
	print @sSqlQry;
	
	execute sp_executesql @sSqlQry;

Normal_Exit:

end;

go 


