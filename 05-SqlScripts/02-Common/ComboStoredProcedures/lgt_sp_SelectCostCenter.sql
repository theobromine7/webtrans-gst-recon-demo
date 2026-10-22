if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectCostCenter') and type = 'P')
	drop procedure lgt_sp_SelectCostCenter;	
	
go

-- lgt_sp_SelectCostCenter 1000,'%','%%',''
create procedure lgt_sp_SelectCostCenter(
    @nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';
		select top (@nTopRows)
		cc.row_id as Code, cc.name as Text
	from TBL_COST_CENTERS cc
	where 
		cc.name like @sUserSearchText
	order by 
		cc.name;
		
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