/* 
   Date          : 06-01-2026
   SP Name       : lgt_sp_gdm_register_detail
   Description   : Made copy of old SP as detail SP to display GDM detail (expanding LR wise rows) data to display on 
	                grid on Angular screen
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_gdm_register_detail' and type = 'P')
begin
   drop procedure lgt_sp_gdm_register_detail;
end;

go
-- lgt_sp_gdm_register_detail '2026-06-01','2026-06-23','','','','','',''
create procedure lgt_sp_gdm_register_detail(
	@sFromDate varchar(10), 
	@sToDate varchar(10),
	@sUseAllData varchar(1),	
	@sFromBranches varchar(max)='', 
	@sToBranches varchar(max)='',
	@sVendorRowIds varchar(max)='-1',
	@sVehicleRowIds varchar(max)='-1',
	@sLoaderRowIds varchar(max)	='-1'
)   
as
begin 
	declare @aFromBranches table (branch_row_id int primary key);
	declare @aToBranches table (branch_row_id int primary key);
	
	declare @nToPayRowId int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY'),
		 @nPaidRowId int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID'),
		 @nTbbRowId int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TBB');
	declare @nBookingBpRowId int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');
	
	declare @nFrtRowId int = (select row_id from tbl_chrg_head where chrg_code = '@FRT'),
		@nAdvRowId int = (select row_id from tbl_chrg_head where chrg_code = '@ADV'),
		@nBalRowId int = (select row_id from tbl_chrg_head where chrg_code = '@BAL');
	
	declare @aGdmDetailsReport table (
		gdm_row_id int primary key,
		gdm_id varchar(50),
		create_date varchar(10),
		gdm_weight float,
		rto_no varchar(30),
		from_branch_row_id int,
		from_branch_name varchar(100),
		to_branch_row_id int,
		to_branch_name varchar(100),
		account_row_id int,
		account_name varchar(100),
		vm_type varchar(50),
		gdm_quantity float,
		gc_count int,
		to_pay_amount float,
		paid_amount float,
		tbb_amount float,
		total_amount float,
		lhs_freight float,
		lhs_advance float,
		lhs_balance float,
		lhs_to_branch_name varchar(50),
		lhs_row_id int, 
		lhs_no varchar(30)
	);
	
	declare @sRwfDateFormat varchar(10) = 'dd/MM/yyyy';

	if exists(select 1 from tbl_app_config_var where upper(var_name) = 'RWF_REPORT_DATE_FORMAT') 
	set @sRwfDateFormat = (select def_value from tbl_app_config_var where var_name = 'RWF_REPORT_DATE_FORMAT');	
	
	insert into @aFromBranches (branch_row_id) 
	select a.row_id
	from tbl_branch a
	where exists (
		select cast(val as int) 
		from dbo.fn_String_To_Table(@sFromBranches, ',', 1) 
		where cast(val as int) = a.row_id
	);
	
	insert into @aToBranches (branch_row_id) 
	select a.row_id
	from tbl_branch a
	where exists (
		select cast(val as int) 
		from dbo.fn_String_To_Table(@sToBranches, ',', 1) 
		where cast(val as int) = a.row_id
	);	
	
	insert into @aGdmDetailsReport
	select gdm_head.row_id as gdm_row_id, gdm_head.gdm_id, 
		isnull(format(gdm_head.create_date, @sRwfDateFormat),'') as create_date, gdm_head.gdm_weight,	vehicle.rto_no,
		from_branch.row_id as from_branch_row_id, from_branch.branch_name as from_branch_name,
		to_branch.row_id as to_branch_row_id, to_branch.branch_name as to_branch_name,
		bus_acc.row_id as account_row_id, bus_acc.name as account_name, 'vm_type' as vm_type,
		0.0 as gdm_quantity, 0 as gc_count, 0.0 as to_pay_amount, 0.0 as paid_amount, 0.0 as	tbb_amount, 0.0 as total_amount,
		0.0 as lhs_freight, 0.0 as lhs_advance, 0.0 as lhs_balance, '' as lhs_to_branch_name,null as lhs_row_id, '' as lhs_no				
	from tbl_gdm_head gdm_head
		inner join tbl_vehicle_master vehicle on gdm_head.gdm_vehicle2vehicle = vehicle.row_id
		inner join tbl_branch from_branch on gdm_head.gdm_from_br2branch = from_branch.row_id
		inner join tbl_branch to_branch on gdm_head.gdm_to_br2branch = to_branch.row_id
		inner join tbl_bus_acc bus_acc on gdm_head.gdm_created2bus_acc = bus_acc.row_id
		--inner join tbl_app_list_elm app_list_elm on gdm_head.gdm_vm_type2app_elm = app_list_elm.row_id
		left join @aFromBranches b on gdm_head.gdm_from_br2branch = b.branch_row_id 
		left join @aToBranches c on gdm_head.gdm_to_br2branch = c.branch_row_id 
	where gdm_head.create_date between @sFromDate and @sToDate
	AND (
        @sFromBranches = ''
        OR @sFromBranches = '-1'
        OR EXISTS
        (
            SELECT 1
            FROM @aFromBranches b
            WHERE b.branch_row_id = gdm_head.gdm_from_br2branch
        )
    )

AND (
        @sToBranches = ''
        OR @sToBranches = '-1'
        OR EXISTS
        (
            SELECT 1
            FROM @aToBranches c
            WHERE c.branch_row_id = gdm_head.gdm_to_br2branch
        )
    );;

	print 'Gdm Summary Report 01 ' + cast(@@rowcount as varchar);

	update @aGdmDetailsReport
	set gdm_weight = lr_data.gdm_charged_weight, 
		gc_count = gdm_gc_count.gc_count
	from @aGdmDetailsReport gdm_report_data
		inner join (
				select gdm_dtl.gdm_det2gdm_head as gdm_head_row_id, sum(lr_dtl.item_charged_wt) as gdm_charged_weight
				from tbl_gdm_details gdm_dtl, tbl_lr_details lr_dtl 
				where gdm_dtl.gdm_ref2lr_details = lr_dtl.row_id
				group by gdm_dtl.gdm_det2gdm_head
			) lr_data on gdm_report_data.gdm_row_id = lr_data.gdm_head_row_id
		inner join (
				select gdm_det2gdm_head as gdm_row_id, count(lr_dispatched2lr_head) as gc_count from tbl_gdm_details group by gdm_det2gdm_head
			) gdm_gc_count on gdm_report_data.gdm_row_id = gdm_gc_count.gdm_row_id;

	update @aGdmDetailsReport
	set to_pay_amount = subqry.ToPayAmount, paid_amount = subqry.PaidAmount, tbb_amount = subqry.TbbAmount,
		total_amount = subqry.ToPayAmount + subqry.PaidAmount + subqry.TbbAmount	
	from @aGdmDetailsReport gdm_report_data
		inner join (
			select 
				gdm_dtl.gdm_det2gdm_head as gdm_head_row_id, 
					sum(case when lr_head.lr_payment_type2app_elm = @nToPayRowId then lr_chrg.amount else 0 end) as ToPayAmount,
					sum(case when lr_head.lr_payment_type2app_elm = @nPaidRowId then lr_chrg.amount else 0 end) as PaidAmount,
					sum(case when lr_head.lr_payment_type2app_elm = @nTbbRowId then lr_chrg.amount else 0 end) as TbbAmount		
			from tbl_gdm_details gdm_dtl, tbl_lr_charges lr_chrg, tbl_lr_head lr_head 
			where gdm_dtl.lr_dispatched2lr_head = lr_chrg.lr_chrg_item2lr_head
			and   lr_chrg.lr_chrg_item2lr_head = lr_head.row_id
			and   lr_chrg.lr_chrg_bp2app_elm = @nBookingBpRowId
			group by gdm_dtl.gdm_det2gdm_head
		) subqry on gdm_report_data.gdm_row_id = subqry.gdm_head_row_id;
	
	/* Query 1 for lhs data - as LHS charges may not contain records sometimes two updates needed */
	update @aGdmDetailsReport
	set lhs_freight = subqry.frt_amount, lhs_advance = subqry.adv_amount, lhs_balance = subqry.bal_amount
	from @aGdmDetailsReport gdm_report_data
		inner join (
				select gdm_head.row_id as gdm_head_row_id, 
					sum(case when lhs_charge.lhs_chrg_hd2chrg_hd = @nFrtRowId then lhs_charge.amount else 0 end) as frt_amount,
					sum(case when lhs_charge.lhs_chrg_hd2chrg_hd = @nAdvRowId then lhs_charge.amount else 0 end) as adv_amount,
					sum(case when lhs_charge.lhs_chrg_hd2chrg_hd = @nBalRowId then lhs_charge.amount else 0 end) as bal_amount		
				from tbl_gdm_head gdm_head, tbl_lhs_det lhs_dtl, tbl_lhs_head lhs_head, tbl_lhs_charges lhs_charge
				where lhs_dtl.lhs_gdm2gdm_head = gdm_head.row_id
				and   lhs_dtl.lhs_det2lhs_head = lhs_head.row_id
				and   lhs_charge.lhs_chrg_det2lhs_head = lhs_head.row_id
				group by gdm_head.row_id
			) subqry on gdm_report_data.gdm_row_id = subqry.gdm_head_row_id;

	/* Query 2 for lhs data - as LHS charges may not contain records sometimes two updates needed */
	update @aGdmDetailsReport
	set lhs_row_id = lhs_data.lhs_row_id, 
	lhs_no = lhs_data.lhs_no, lhs_to_branch_name = lhs_data.lhs_branch_name
	from @aGdmDetailsReport gdm_report_data
		inner join (
				select lhs_dtl.lhs_gdm2gdm_head as gdm_row_id, lhs_head.row_id as lhs_row_id,
					lhs_head.lhs_no, lhs_head.lhs_final_br2branch as lhs_branch_row_id, lhs_branch.branch_name as lhs_branch_name
				from tbl_lhs_head lhs_head, tbl_lhs_det lhs_dtl, tbl_branch lhs_branch 
				where lhs_dtl.lhs_det2lhs_head = lhs_head.row_id
				and   lhs_head.lhs_final_br2branch = lhs_branch.row_id
			) lhs_data on gdm_report_data.gdm_row_id = lhs_data.gdm_row_id;

	select 	
		gdm_row_id as GdmRowId,	gdm_id as GdmNo,	create_date as GdmDate,	gdm_weight as GdmWeight, rto_no as VehicleRtoNo,
		from_branch_row_id as FromBranchRowId,	from_branch_name as FromBranchName,	to_branch_row_id as ToBranchRowId,
		to_branch_name as ToBranchName,	account_row_id as GdmCreatedForAccRowId,	account_name as GdmCreatedForAccName,
		vm_type as VmType,	gdm_quantity as GdmQuantity,	gc_count as GCCount,	
		to_pay_amount as ToPayAmount,	paid_amount as PaidAmount,	tbb_amount as TbbAmount,	total_amount as Total,
		lhs_freight as LhsFreight,	lhs_advance as LhsAdvance,	lhs_balance as LhsBalance,lhs_row_id as lhs_row_id,	lhs_to_branch_name as LhsToBranch, lhs_no as LhsNo
	from @aGdmDetailsReport
	order by create_date; 

end;

go

/*
	exec lgt_sp_gdm_register_detail 
		@sFromDate = '2025-04-01', @sToDate = '2025-07-31', 
		@sUseAllData ='0',
		@sFromBranches = '100001077,100001756,268436227', @sToBranches = '368437135,100001077,268436502',
		@sVendorRowIds = '-1', @sVehicleRowIds = '-1', @sLoaderRowIds = '-1';		
*/	