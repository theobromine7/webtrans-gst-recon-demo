if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectGdmToCity') and type = 'P')
	drop procedure lgt_sp_SelectGdmToCity;	
	
go	

create procedure [dbo].[lgt_sp_SelectGdmToCity] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';

	select top (@nTopRows)
		a.row_id as Code, a.city_name as Text, b.district_name as District
	from tbl_city a, tbl_district b
	where a.city2district= b.row_id
	and   a.city_name like @sUserSearchText	
	order by a.city_name;
	
goto Normal_Exit;

Custom_Error_Exit:
	raiserror (@sCustomErrMsg, 0, 0) with nowait;

Normal_Exit:

end try    
begin catch     
	select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
	raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;

go

/*
exec lgt_sp_SelectGdmToCity @nTopRows = 100, @sUserSearchText = 'KO%', @sUmbrellaSearchText='',@sExcludeRowIds='';
go
*/