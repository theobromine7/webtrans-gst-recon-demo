if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectFleetArea') and type = 'P')
	drop procedure lgt_sp_SelectFleetArea;	
	
go	

create procedure [dbo].[lgt_sp_SelectFleetArea] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';
	
	select top (@nTopRows) 
		row_id as Code, name as Text, pincode As Pincode, city_id as City_Code, city_name as City_Text, state_name as State
	from vw_view_area 
	where len(ltrim(rtrim(name))) > 0
	and   name like @sUserSearchText
	order by name, pincode, city_name;

end try    
begin catch     
	select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
	raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;

go

/*
exec lgt_sp_SelectFleetArea @nTopRows = 100, @sUserSearchText = 'KO%', @sUmbrellaSearchText='',@sExcludeRowIds='';
go
*/