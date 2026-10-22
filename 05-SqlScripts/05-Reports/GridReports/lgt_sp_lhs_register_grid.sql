/* 
   Date          : 01-08-2025
   SP Name       : lgt_sp_lhs_register_grid
   Description   : This SP will get LHS register data to display on grid on Angular screen
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_lhs_register_grid' and type = 'P')
begin
   drop procedure lgt_sp_lhs_register_grid;
end

go
-- lgt_sp_lhs_register_grid '2026-06-16','2026-06-23','','-1','-1','-1','-1','268435642'
create procedure lgt_sp_lhs_register_grid(
	@sFromDate varchar(10), 
	@sToDate varchar(10),
	@sUseAllData varchar(1)='0',	
	@sFromBranchRowIds varchar(max)='', 
	@sToBranchRowIds varchar(max)='',
	@sVendorRowIds varchar(max),
	@sVehicleRowIds varchar(max),
	@sVehicleTypeRowIds varchar(max)
)   
as
begin 
	declare @nToPayRowId int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY'),
		 @nPaidRowId int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID'),
		 @nTbbRowId int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TBB');
	declare @nBookingBpRowId int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');
	declare @lSelectAllVehicleVendors bit = (select case when @sVendorRowIds = '-1' then 1 else 0 end); 

--@lSelectAllFromBranchRowIds ,@lSelectAllToBranchRowIds
	declare @lSelectAllVehicleNos bit = (select case when @sVehicleRowIds = '-1' then 1 else 0 end);
	declare @lSelectAllVehicleTypes bit = ( select case when @sVehicleTypeRowIds = '-1' or isnull(@sVehicleTypeRowIds,'') = '' then 1 else 0 end);
	declare @nVehicleAgentRowId int = dbo.rwf_fn_getAppListElmRowId('ACCOUNT_TYPES','VEHICLE_AGENT');
	declare @sToDateWithTime varchar(20) = concat(@sToDate, ' 23:59:59'); 

	declare @nFrtRowId int = (select row_id from tbl_chrg_head where chrg_code = '@FRT'),
		@nAdvRowId int = (select row_id from tbl_chrg_head where chrg_code = '@ADV'),
		@nBalRowId int = (select row_id from tbl_chrg_head where chrg_code = '@BAL');

	declare @aAllBranches table 
		(site_branch_row_id int primary key, site_branch_name varchar(100), cntr_branch_row_id int, cntr_branch_name varchar(100));
	
	declare @aFromBranches table (branch_row_id int primary key);
	declare @aToBranches table (branch_row_id int primary key);
	declare @aVehicleVendors table (vendor_row_id int primary key, vehicle_vendor_name varchar(400));
	declare @aVehicleTypes table (vehicle_type_row_id int primary key);
	
	declare @aLhsGdmRowIds table (lhs_row_id int, gdm_row_id int);
	declare @aLhsLrRowIds table (lhs_row_id int, lr_row_id int);		

	declare @aResultData table (
		lhs_row_id int primary key,
		is_selected bit,
		lhs_no varchar(40),		
		lhs_date datetime2,
		remarks varchar(200),		
		from_cntr_branch_row_id int, 
		from_cntr_branch_name varchar(100),
		from_branch_row_id int, 
		from_branch_name varchar(100),
		to_cntr_branch_row_id int, 
		to_cntr_branch_name varchar(100),
		to_branch_row_id int, 
		to_branch_name varchar(100),
		vehicle_vendor_row_id int,
		vehicle_vendor_name varchar(400),
		rto_no_row_id int,
		rto_no varchar(30),
		vehicle_type_name varchar(30),
		vehicle_carry_capacity float,
		lhs_total_weight float,
		lhs_total_quantity float,
		lhs_tbb_amount float,
		lhs_paid_amount float,
		lhs_to_pay_amount float,
		lhs_total_amount float,
		lhs_freight_amount float,
		lhs_advance_amount float,
		lhs_balance_amount float,
		lhs_crossing_freight_amount float,
		own_booking_amount float,
		freight_percentage float
	);	

	declare @sRwfDateFormat varchar(10) = 'dd/MM/yyyy';

	if exists(select 1 from tbl_app_config_var where upper(var_name) = 'RWF_REPORT_DATE_FORMAT') 
		set @sRwfDateFormat = (select def_value from tbl_app_config_var where var_name = 'RWF_REPORT_DATE_FORMAT');	

	insert into @aAllBranches (site_branch_row_id, site_branch_name, cntr_branch_row_id, cntr_branch_name) 
	select 
		site_branch.row_id as site_branch_row_id, site_branch.branch_name as site_branch_name,
		isnull(site_branch.rep_branch2branch,0) as cntr_branch_row_id,  isnull(cntr_branch.branch_name,'') as cntr_branch_name 
	from tbl_branch site_branch
		left outer join tbl_branch cntr_branch on site_branch.rep_branch2branch = cntr_branch.row_id;	
	
	insert into @aFromBranches (branch_row_id) 
	select a.row_id
	from tbl_branch a
	where exists (
		select cast(val as int) 
		from dbo.fn_String_To_Table(@sFromBranchRowIds, ',', 1) 
		where cast(val as int) = a.row_id
	);	
		
	insert into @aToBranches (branch_row_id) 
	select a.row_id
	from tbl_branch a
	where exists (
		select cast(val as int) 
		from dbo.fn_String_To_Table(@sToBranchRowIds, ',', 1) 
		where cast(val as int) = a.row_id
	);	
	
	insert into @aResultData 
	(
		lhs_row_id, is_selected, lhs_no, lhs_date, remarks,		
		from_cntr_branch_row_id, from_cntr_branch_name, from_branch_row_id, from_branch_name,
		to_cntr_branch_row_id, to_cntr_branch_name, to_branch_row_id, to_branch_name,
		vehicle_vendor_row_id, vehicle_vendor_name,
		rto_no_row_id, rto_no, vehicle_type_name,	vehicle_carry_capacity,
		lhs_total_weight, lhs_total_quantity,
		lhs_tbb_amount, lhs_paid_amount, lhs_to_pay_amount, lhs_total_amount,
		lhs_freight_amount, lhs_advance_amount, lhs_balance_amount,
		lhs_crossing_freight_amount, own_booking_amount, freight_percentage
	) 
	--select distinct  lhs_head.row_id, 1, lhs_head.lhs_no, lhs_head.create_dt, isnull(lhs_head.remarks,''),
	--	site_from.cntr_branch_row_id, site_from.cntr_branch_name, from_branch.branch_row_id, site_from.site_branch_name, 
	--	site_to.cntr_branch_row_id,site_to.cntr_branch_name, to_branch.branch_row_id, site_to.site_branch_name,
	--	lhs_head.lhs_veh_vendor2bus_cust, '',
	--	lhs_head.veh_no2vehicle_master, '', 		
	--	vehicle_type.type_id, vehicle_type.carry_capacity,
	--	0,0,0,0, 0,0,0,0, 0,0,0,0
	--from tbl_lhs_head lhs_head, @aFromBranches from_branch, @aToBranches to_branch, 
	--	@aAllBranches site_from, @aAllBranches site_to,	tbl_vehicle_type vehicle_type
	--where (lhs_head.lhs_org_br2branch = from_branch.branch_row_id or  @sFromBranchRowIds='' or  @sFromBranchRowIds='-1')
	--and   (lhs_head.lhs_final_br2branch = to_branch.branch_row_id or @sToBranchRowIds=''or @sToBranchRowIds='-1')
	--and   (from_branch.branch_row_id = site_from.site_branch_row_id or  @sFromBranchRowIds='' or  @sFromBranchRowIds='-1')
	--and   (to_branch.branch_row_id = site_to.site_branch_row_id or @sToBranchRowIds='' or @sToBranchRowIds='-1')
	--and   lhs_head.lhs_veh_type2vehicle_type = vehicle_type.row_id
	--and   lhs_head.create_dt between @sFromDate and @sToDateWithTime;
	SELECT DISTINCT
       lhs_head.row_id,
       1,
       lhs_head.lhs_no,
       lhs_head.create_dt,
       ISNULL(lhs_head.remarks,''),
       site_from.cntr_branch_row_id,
       site_from.cntr_branch_name,
       from_branch.branch_row_id,
       site_from.site_branch_name,
       site_to.cntr_branch_row_id,
       site_to.cntr_branch_name,
       to_branch.branch_row_id,
       site_to.site_branch_name,
       lhs_head.lhs_veh_vendor2bus_cust,
       '',
       lhs_head.veh_no2vehicle_master,
       '',
       vehicle_type.type_id,
       vehicle_type.carry_capacity,
       0,0,0,0,
       0,0,0,0,
       0,0,0,0
FROM tbl_lhs_head lhs_head
INNER JOIN tbl_vehicle_type vehicle_type
    ON lhs_head.lhs_veh_type2vehicle_type = vehicle_type.row_id
	LEFT JOIN @aFromBranches from_branch
    ON lhs_head.lhs_org_br2branch = from_branch.branch_row_id
LEFT JOIN @aToBranches to_branch
    ON lhs_head.lhs_final_br2branch = to_branch.branch_row_id
LEFT JOIN @aAllBranches site_from
    ON lhs_head.lhs_org_br2branch = site_from.site_branch_row_id
LEFT JOIN @aAllBranches site_to
    ON lhs_head.lhs_final_br2branch = site_to.site_branch_row_id
WHERE lhs_head.create_dt BETWEEN @sFromDate AND @sToDateWithTime

AND (
        @sFromBranchRowIds = ''
        OR @sFromBranchRowIds = '-1'
        OR EXISTS
        (
            SELECT 1
            FROM @aFromBranches fb
            WHERE fb.branch_row_id = lhs_head.lhs_org_br2branch
        )
    )

AND (
        @sToBranchRowIds = ''
        OR @sToBranchRowIds = '-1'
        OR EXISTS
        (
            SELECT 1
            FROM @aToBranches tb
            WHERE tb.branch_row_id = lhs_head.lhs_final_br2branch
        )
    );
	
	/* No of vendors are less so use memory table to update is_selected flag */
	if (@sVendorRowIds = '-1')
		insert into @aVehicleVendors (vendor_row_id, vehicle_vendor_name)	
		select a.row_id, a.cust_name
		from tbl_bus_cust a
		where a.bc_type2app_elm = @nVehicleAgentRowId;
	else 
		insert into @aVehicleVendors (vendor_row_id, vehicle_vendor_name) 
		select a.row_id, a.cust_name
		from tbl_bus_cust a, (
				select cast(val as int) as vendor_row_id from dbo.fn_String_To_Table(@sVendorRowIds, ',', 1) 
			) b
		where a.row_id = b.vendor_row_id;
		
	/* Update is selected flag for vendor filter using memory table (it contains either all or as selected by user) */
	update @aResultData
		set is_selected = case when vehicle_vendor.vendor_row_id is null then 0 else 1 end, 
			vehicle_vendor_name = vehicle_vendor.vehicle_vendor_name
	from @aResultData lhs_result_data
		left outer join @aVehicleVendors vehicle_vendor on lhs_result_data.vehicle_vendor_row_id = vehicle_vendor.vendor_row_id;

		if (@lSelectAllVehicleTypes = 0)
begin
    insert into @aVehicleTypes(vehicle_type_row_id)
    select cast(val as int)
    from dbo.fn_String_To_Table(@sVehicleTypeRowIds, ',', 1);
End

/*---------------------------------------------------------
    Vehicle Type Filter
----------------------------------------------------------*/
if (@lSelectAllVehicleTypes = 0)
begin
    update R
    set is_selected =
        Case
            When VT.vehicle_type_row_id is null then 0
            else R.is_selected
        end
    from @aResultData R
    left join tbl_vehicle_type T
        on R.vehicle_type_name = T.type_id
    left join @aVehicleTypes VT
        on T.row_id = VT.vehicle_type_row_id;
End

	/* Update is selected flag for vehicle filter using direct tbl_vehicle_master only if user has selected specific vehicle nos */	
	if (@lSelectAllVehicleNos > 0)   
		update @aResultData set rto_no = vehicle_master.rto_no
		from @aResultData lhs_result_data
			inner join tbl_vehicle_master vehicle_master on lhs_result_data.rto_no_row_id = vehicle_master.row_id;
	else 
		update @aResultData
			set is_selected = case when selected_vehicles.rto_no_row_id is null then 0 else 1 end, 
				rto_no = vehicle_master.rto_no
		from @aResultData lhs_result_data
			inner join tbl_vehicle_master vehicle_master on lhs_result_data.rto_no_row_id = vehicle_master.row_id
			left outer join 
				(select cast(val as int) as rto_no_row_id from dbo.fn_String_To_Table(@sVehicleRowIds, ',', 1)) selected_vehicles on 
					lhs_result_data.rto_no_row_id = selected_vehicles.rto_no_row_id; 	
	
	insert into @aLhsGdmRowIds (lhs_row_id, gdm_row_id)
	select a.lhs_det2lhs_head, a.lhs_gdm2gdm_head 
	from tbl_lhs_det a, @aResultData b
	where a.lhs_det2lhs_head = b.lhs_row_id;

	insert into @aLhsLrRowIds (lhs_row_id, lr_row_id)
	select subqry.lhs_row_id, subqry.lr_dispatched2lr_head
	from (
		select a.lhs_row_id, b.lr_dispatched2lr_head, count(*) as dummy
		from @aLhsGdmRowIds a, tbl_gdm_details b
		where a.gdm_row_id = b.gdm_det2gdm_head
		group by a.lhs_row_id, b.lr_dispatched2lr_head
	) subqry;

	update @aResultData
	set lhs_to_pay_amount = subqry.ToPayAmount, lhs_paid_amount = subqry.PaidAmount, lhs_tbb_amount = subqry.TbbAmount,
		lhs_total_amount = subqry.ToPayAmount + subqry.PaidAmount + subqry.TbbAmount	
	from @aResultData lhs_result_data
		inner join (
			select 
				lhs_lr_pair.lhs_row_id, 
					sum(case when lr_head.lr_payment_type2app_elm = @nToPayRowId then lr_chrg.amount else 0 end) as ToPayAmount,
					sum(case when lr_head.lr_payment_type2app_elm = @nPaidRowId then lr_chrg.amount else 0 end) as PaidAmount,
					sum(case when lr_head.lr_payment_type2app_elm = @nTbbRowId then lr_chrg.amount else 0 end) as TbbAmount		
			from @aLhsLrRowIds lhs_lr_pair, tbl_lr_charges lr_chrg, tbl_lr_head lr_head 
			where lhs_lr_pair.lr_row_id = lr_chrg.lr_chrg_item2lr_head
			and   lr_chrg.lr_chrg_item2lr_head = lr_head.row_id
			and   lr_chrg.lr_chrg_bp2app_elm = @nBookingBpRowId
			group by lhs_lr_pair.lhs_row_id
		) subqry on lhs_result_data.lhs_row_id = subqry.lhs_row_id;

	update @aResultData
	set lhs_total_weight = subqry.lhs_total_weight, lhs_total_quantity = subqry.lhs_total_quantity
	from @aResultData lhs_result_data
		inner join (
			select 
				lhs_lr_pair.lhs_row_id, 
					sum(item_qty) as lhs_total_quantity,
					sum(item_act_wt) as lhs_total_weight
			from @aLhsLrRowIds lhs_lr_pair, tbl_lr_details lr_dtl
			where lhs_lr_pair.lr_row_id = lr_dtl.lr_details2lr_head
			group by lhs_lr_pair.lhs_row_id
		) subqry on lhs_result_data.lhs_row_id = subqry.lhs_row_id;

	update @aResultData
	set lhs_freight_amount = lhs_data.frt_amount, lhs_advance_amount = lhs_data.adv_amount, lhs_balance_amount = lhs_data.bal_amount	
	from @aResultData lhs_result_data
		inner join (
				select lhs_charge.lhs_chrg_det2lhs_head, 
					sum(case when lhs_charge.lhs_chrg_hd2chrg_hd = @nFrtRowId then lhs_charge.amount else 0 end) as frt_amount,
					sum(case when lhs_charge.lhs_chrg_hd2chrg_hd = @nAdvRowId then lhs_charge.amount else 0 end) as adv_amount,
					sum(case when lhs_charge.lhs_chrg_hd2chrg_hd = @nBalRowId then lhs_charge.amount else 0 end) as bal_amount		
				from tbl_lhs_charges lhs_charge
				group by lhs_charge.lhs_chrg_det2lhs_head	
			) lhs_data on lhs_result_data.lhs_row_id = lhs_data.lhs_chrg_det2lhs_head;

	select 
		lhs_row_id, is_selected, lhs_no, isnull(format(lhs_date, @sRwfDateFormat),'') as lhs_date, remarks, 
		from_cntr_branch_row_id, from_cntr_branch_name, from_branch_row_id, from_branch_name, 
		to_cntr_branch_row_id, to_cntr_branch_name, to_branch_row_id, to_branch_name, 
		vehicle_vendor_row_id, vehicle_vendor_name, rto_no_row_id, rto_no, vehicle_type_name, vehicle_carry_capacity, 
		lhs_total_weight, lhs_total_quantity, lhs_tbb_amount, lhs_paid_amount, lhs_to_pay_amount, lhs_total_amount, lhs_freight_amount, 
		lhs_advance_amount, lhs_balance_amount, lhs_crossing_freight_amount, own_booking_amount, freight_percentage 	
	from @aResultData where is_selected = 1;
normal_exit:
	
end;

go

/*
	exec lgt_sp_lhs_register_grid 
		@sFromDate = '2025-06-01', @sToDate = '2025-06-10', 
		@sUseAllData ='0',
		
		@sVendorRowIds = '-1', @sVehicleRowIds = '-1';
*/

