if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectCommonBankName') and type = 'P')
	drop procedure lgt_sp_SelectCommonBankName;	
	
go	

create procedure [dbo].[lgt_sp_SelectCommonBankName] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)
as    
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';

	--select * from vw_getledgerswithpayreconlyselectedbanks
	--ledgers2maingroup	grp_ref	Ledger_row_Id	sub_name	ledger2bus_acc

	select
		top (@nTopRows)
		a.ledger_row_id as Code, a.sub_name as Text
	from (select distinct ledger_row_id, sub_name from vw_getledgerswithpayreconlyselectedbanks) a
	where a.sub_name like @sUserSearchText	
	order by a.sub_name;
	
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
exec lgt_sp_SelectCommonBankName @nTopRows = 100, @sUserSearchText = 'KO%', @sUmbrellaSearchText='',@sExcludeRowIds='';
go
*/