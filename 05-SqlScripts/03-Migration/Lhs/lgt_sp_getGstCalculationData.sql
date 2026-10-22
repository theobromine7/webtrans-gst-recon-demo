/* 
	Date			: 16-07-2024
	SP Name		: lgt_sp_getGstCalculationData
	Description	: Get GST calculation data (a) GST% applicable (b) Slot as applicable state wise compare
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getGstCalculationData' and type = 'P')
begin
   drop procedure lgt_sp_getGstCalculationData;
end

go

create procedure lgt_sp_getGstCalculationData(
	@nVendorRowId int,
	@nFromBranchRowId int,
	@nToBranchRowId int
)	
as
begin
	declare @nPurchaseStateGstCompare int = (	
			select cast(def_value as int) from tbl_app_config_var where upper(var_name) = 'PURCHASE_GST_STATE_COMPARE'
		);
		
	declare @nVendorState int = 0, @nFromBranchState int = 0, @nToBranchState int = 0, @nAppVarBillingState int = 0;
	declare @nTypeOfGstTax int = 0;
	
	set @nVendorState = (
		select address.address2state
		from tbl_bus_cust bus_cust, tbl_address address
		where bus_cust.bc2primary_addr = address.row_id
		and   bus_cust.row_id = @nVendorRowId
	);
	set @nVendorState = isnull(@nFromBranchState,-1);
	
	set @nFromBranchState = (
		select address.address2state
		from tbl_branch from_branch, tbl_address address
		where from_branch.br_primary_add2address = address.row_id
		and   from_branch.row_id = @nFromBranchRowId
	);
	set @nFromBranchState = isnull(@nFromBranchState,-1);
	
	set @nToBranchState = (
		select address.address2state
		from tbl_branch to_branch, tbl_address address
		where to_branch.br_primary_add2address = address.row_id
		and   to_branch.row_id = @nToBranchRowId
	);	
	set @nToBranchState = isnull(@nToBranchState,-1);	
	
	set @nAppVarBillingState = (	
			select cast(def_value as int) from tbl_app_config_var where upper(var_name) = 'JWF-BUS-ACC-STATE'
		);	
	set @nAppVarBillingState = isnull(@nAppVarBillingState, -1);
	
	if (@nPurchaseStateGstCompare = 1) 
		select @nTypeOfGstTax = case when @nFromBranchState = @nToBranchState then 1 else 2 end;

	if (@nPurchaseStateGstCompare = 2) 
		select @nTypeOfGstTax = case when @nVendorState = @nFromBranchState then 1 else 2 end;

	if (@nPurchaseStateGstCompare = 3) 
		select @nTypeOfGstTax = case when @nVendorState = @nAppVarBillingState then 1 else 2 end;
	
	select top 1
		row_id, cgst_reg, igst_reg, ugst_reg, sgst_reg, effective_date, active, @nTypeOfGstTax as type_of_gst_tax 
	from tbl_gst_tax_dtls
	where active = 1;
end;

go

/*
	exec lgt_sp_getGstCalculationData 
		@nVendorRowId = 1879175011, @nFromBranchRowId = 805307336, @nToBranchRowId = 805307337;
	go
*/
