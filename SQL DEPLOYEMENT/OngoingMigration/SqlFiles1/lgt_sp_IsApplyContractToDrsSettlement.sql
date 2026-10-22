if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_IsApplyContractToDrsSettlement') and type = 'P')
	drop procedure lgt_sp_IsApplyContractToDrsSettlement;	
	
go	

create procedure lgt_sp_IsApplyContractToDrsSettlement (
	@nDrsRowId int
)
as    
begin
	declare @dFreightAmount float = 0.0, @lRetValue bit = 0;
	declare @lApplyContractAsPerAppVar bit = (
		select cast(def_value as bit) from tbl_app_config_var where upper(var_name) = 'ISCOMPUSORYTSHAMALIANDDOORDEL'
		);
	set @lApplyContractAsPerAppVar = isnull(@lApplyContractAsPerAppVar,1);

	set @dFreightAmount = (
	select top 1 b.amount
	from tbl_ts_purchase_charges b, tbl_temposheet_head a, tbl_chrg_head c
	where ts_purchase_chrg2ts_head = a.row_id
	and   b.ts_purchase_chrg2chrg_head = c.row_id
	and   a.row_id = @nDrsRowId
	and   c.chrg_code = '@FRT'
	);

	set @dFreightAmount = isnull(@dFreightAmount,0);
	set @lRetValue = (select case when @dFreightAmount = 0 then 1 when @dFreightAmount > 0 then @lApplyContractAsPerAppVar else 1 end);

	select case when @lRetValue = 1 then 'true' else 'false' end as ApplySettlementContract;
end;

go

/*
	exec lgt_sp_IsApplyContractToDrsSettlement @nDrsRowId = 268444043;
	go
*/