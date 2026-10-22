/* 
   Date          : 16-10-2025
   SP Name       : lgt_sp_booking_register_grid_custom3
   Description   : This SP will get booking data to display on grid on Angular screen
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_booking_register_grid_custom3' and type = 'P')
begin
   drop procedure lgt_sp_booking_register_grid_custom3;
end

go

create procedure lgt_sp_booking_register_grid_custom3(
	@sFromDate varchar(10), 
	@sToDate varchar(10), 
	@sPayType varchar(200),
	@sUseAllData varchar(1),
	@sFromBranches varchar(max), 
	@sToBranches varchar(max),
	 @sConsignor varchar(max)='',
 @sConsignee varchar(max)='',
 @sDeliveryType varchar(max)='',
 @sGcType varchar(max)='',
  @sSalesExecutive varchar(max)=''
)   
as
begin 
	declare @nActiveStatusRowId int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');
	
	declare @nToPayRowId int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');
	declare @nPaidRowId int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID');
	declare @nTbbRowId int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TBB');
	
	declare @nBookingBpRowId int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');
	declare @nTempSheetBpRowId int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','TEMPOSHEET');
	declare @nBillingBpRowId int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BILLING_BP');
	
	declare @aFromBranches table (branch_row_id int primary key);
	declare @aToBranches table (branch_row_id int primary key);
	declare @aPayTypeRowIds table (app_elm_row_id int primary key);	
	
	declare @aCntrBranches table (site_row_id int primary key, cntr_row_id int, cntr_branch_name varchar(100));	
	
	declare @aGcData table (
		gc_row_id int primary key,		
		lr_id varchar(25),		
		creation_dt datetime2,
		from_cntr_branch_name varchar(100),
		from_branch_row_id int,
		to_branch_row_id int,			
		from_branch_name varchar(100),
		to_cntr_branch_name varchar(100),
		to_branch_name varchar(100),
		consignor_row_id int,
		consignee_row_id int,
		billing_party_row_id int,
		consignor varchar(400),
		consignee varchar(400),
		billing_party varchar(400),
		delivery_type_row_id int,
		pay_type_row_id int,
		delivery_type varchar(50),
		gc_type_row_id int,
		gc_type varchar(50),
		pay_type varchar(50),
		invoice_nos varchar(400),
		invoice_value varchar(400),
		item_descriptions varchar(max),
		item_rate float,
		total_quantity float,
		total_actual_weight float,		
		total_charged_weight float,
		eway_bill_no varchar(max),
		user_row_id int,
		user_name varchar(75),
		quotation_no varchar(100),
		sales_executive varchar(500) 
	);

	declare @aBilledGcData table (gc_row_id int primary key, challan_id varchar(30), challan_date datetime2);
	
	declare @sRwfDateFormat varchar(10) = 'dd/MM/yyyy';

	if exists(select * from tbl_app_config_var where upper(var_name) = 'RWF_REPORT_DATE_FORMAT') 
	set @sRwfDateFormat = (select def_value from tbl_app_config_var where var_name = 'RWF_REPORT_DATE_FORMAT');		
	
	insert into @aCntrBranches
	select a.row_id as site_row_id, isnull(b.row_id,0) as cntr_row_id, isnull(b.branch_name,'') as cntr_branch_name
	from tbl_branch a
	left outer join tbl_branch b on a.rep_branch2branch = b.row_id;

	/* Get all master data in temp tables */
	if (@sUseAllData = '1') 
		insert into @aFromBranches (branch_row_id) 
		select row_id from tbl_branch;	
	else		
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

	insert into @aPayTypeRowIds (app_elm_row_id) 
	select b.row_id 
	from tbl_app_list a, tbl_app_list_elm b
	where b.list_elm2app_list = a.row_id
	and   a.list_ref = 'LR_PAYMENT_TYPES'
	and   b.elm_ref in (select val from dbo.fn_String_To_Table(@sPayType, ',', 1));

	insert into @aGcData 
		(
			gc_row_id, from_branch_row_id, to_branch_row_id, 
			consignor_row_id, consignee_row_id, billing_party_row_id,
			delivery_type_row_id, pay_type_row_id, user_row_id	,gc_type_row_id 	
		)
	select a.row_id, a.lr_frm2branch, a.lr_to2branch,
		a.lr_cor2bc_cust, a.lr_con2bc_cust, a.lr_billingparty2bc_cust,
		a.lr_del_typ2app_elm, a.lr_payment_type2app_elm, a.lr_create2user,a.lr_type2app_elm
	from tbl_lr_head a, @aFromBranches b, @aToBranches c, @aPayTypeRowIds d
	where a.lr_frm2branch = b.branch_row_id
	and   a.lr_to2branch = c.branch_row_id
	and   a.lr_payment_type2app_elm = d.app_elm_row_id
	and 	a.creation_dt between @sFromDate and @sToDate
	;
	--and   a.creation_dt <> '2025-01-26';
	
	update @aGcData set 
		from_cntr_branch_name = from_cntr_branch.cntr_branch_name, to_cntr_branch_name = to_cntr_branch.cntr_branch_name
	from @aGcData gc_data
		inner join @aCntrBranches from_cntr_branch on gc_data.from_branch_row_id = from_cntr_branch.site_row_id
		inner join @aCntrBranches to_cntr_branch on gc_data.to_branch_row_id = to_cntr_branch.site_row_id;
	
	update @aGcData 
	set lr_id = lr_head.lr_id, creation_dt = lr_head.creation_dt, 
		eway_bill_no = (select stuff((select ',' + eway_bill_no as [text()] from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id	for xml path('')),1,1,'')), 
		quotation_no = lr_head.quatation_no, user_name = login_user.login_id,
		from_branch_name = from_branch.branch_name, to_branch_name = to_branch.branch_name,
		consignor = consignor.cust_name, consignee = consignee.cust_name, billing_party = billing_party.cust_name,
		pay_type = pay_type.elm_ref, delivery_type = delivery_type.elm_ref,
		item_rate = (select top 1 item_rate from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id),
		total_quantity = (select sum(item_qty) from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id),
		total_actual_weight = (select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id),
		total_charged_weight = (select sum(item_charged_wt) from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id),
		invoice_value  = lr_head.invoice_value,
		
		invoice_nos = (select stuff((select ',' + invoice_no as [text()] from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id	for xml path('')),1,1,'')),
		item_descriptions = (select stuff((select ',' + e.name as [text()] from tbl_lr_details ld inner join tbl_app_list_elm e on e.row_id=ld.lr_items2app_elm  where ld.lr_details2lr_head = gc_data.gc_row_id	for xml path('')),1,1,''))
	, gc_type=gctype.name,
	sales_executive=(select isnull(salutation,'')+' '+	isnull(fname,'') +' '+	isnull(mname,'')+' '+isnull(lname,'') from tbl_contact  c where c.row_id=billing_party.bus_cust_sales_exe2contact)
	from @aGcData gc_data		
	inner join tbl_lr_head lr_head on lr_head.row_id = gc_data.gc_row_id
	inner join tbl_branch from_branch on from_branch.row_id = gc_data.from_branch_row_id
	inner join tbl_branch to_branch on to_branch.row_id = gc_data.to_branch_row_id
	inner join tbl_bus_cust consignor on consignor.row_id = gc_data.consignor_row_id
	inner join tbl_bus_cust consignee on consignee.row_id = gc_data.consignee_row_id
	inner join tbl_bus_cust billing_party on billing_party.row_id = gc_data.billing_party_row_id	
	inner join tbl_app_list_elm pay_type on pay_type.row_id = gc_data.pay_type_row_id	
	inner join tbl_app_list_elm delivery_type on delivery_type.row_id = gc_data.delivery_type_row_id
	inner join tbl_user login_user on login_user.row_id = gc_data.user_row_id
	left join tbl_app_list_elm gctype on gctype.row_id=gc_data.gc_type_row_id;	

	insert into @aBilledGcData
	select 
		partitionqry.row_id, partitionqry.challen_id, partitionqry.create_dt
	from (
		select billgc.row_id, billgc.challen_id, billgc.create_dt,
				row_number() over(partition by billgc.row_id order by billgc.row_id, billgc.create_dt) as RowNum   
		from (
				select gc_data.row_id, challen_head.challen_id,
					case when challen_head.old_inv_date is null then challen_head.create_dt else old_inv_date end as create_dt
				from tbl_lr_head gc_data, tbl_lr_charges lr_charges, tbl_challen_head challen_head
				where gc_data.row_id = lr_charges.lr_chrg_item2lr_head
				and   lr_charges.lr_chrg_challan2challen = challen_head.row_id
				and   challen_head.row_id <> 0
				and   challen_head.chal_sale_sub_type = 'CS'
				and   gc_data.lr_payment_type2app_elm in (@nPaidRowId, @nTbbRowId)
				and   lr_charges.lr_chrg_bp2app_elm in (@nTempSheetBpRowId, @nBillingBpRowId)
				and   gc_data.creation_dt between @sFromDate and @sToDate
			union all
				select gc_data.row_id, challen_head.challen_id, challen_head.create_dt
				from tbl_lr_head gc_data, tbl_lr_charges lr_charges, tbl_challen_head challen_head
				where gc_data.row_id = lr_charges.lr_chrg_item2lr_head
				and   lr_charges.lr_chrg_challan2challen = challen_head.row_id
				and   challen_head.row_id <> 0
				and   challen_head.chal_sale_sub_type = 'CS'
				and   gc_data.lr_payment_type2app_elm = @nToPayRowId
				and   lr_charges.lr_chrg_bp2app_elm in (@nTempSheetBpRowId, @nBillingBpRowId, @nBookingBpRowId)
				and   gc_data.creation_dt between @sFromDate and @sToDate
			union all
					select chal_for2challr_head as row_id, challen_head_sales.challen_id , challen_head_sales.create_dt as create_dt
					from  tbl_lr_head gc_data, tbl_challen_head_sales challen_head_sales, tbl_challen_charges_sales challen_charges_sales     
					where gc_data.row_id = challen_charges_sales.chal_for2challr_head
					and   challen_head_sales.row_id = challen_charges_sales.chal_for2chal_head
					and   challen_head_sales.chal_sale_sub_type = 'CS'
					and   challen_charges_sales.chal_chrg_bp2app_elm in (@nTempSheetBpRowId, @nBillingBpRowId, @nBookingBpRowId)
					and   gc_data.creation_dt between @sFromDate and @sToDate
		) billgc
		group by billgc.row_id, billgc.challen_id, billgc.create_dt
	) partitionqry 
	where partitionqry.RowNum=1;
	
	print '@aBilledGcData count ' + cast(@@rowcount as varchar);
	
	select gc_data.gc_row_id, format(gc_data.creation_dt,@sRwfDateFormat) as GcDate, gc_data.lr_id as GcNo, gc_data.pay_type as PayType,
	
		gc_data.from_cntr_branch_name as FromCntrBranchName, gc_data.from_branch_name as FromBranch, 
		gc_data.to_cntr_branch_name  as ToCntrBranchName, gc_data.to_branch_name as ToBranch, 
		gc_data.delivery_type as DeliveryType,
		gc_data.consignor as Consignor, gc_data.consignee as Consignee, gc_data.billing_party as BillingParty, 
		gc_data.item_rate as Rate, gc_data.total_quantity as Quantity, gc_data.total_actual_weight as ActualWeight,	gc_data.total_charged_weight as ChargedWeight,
		isnull(gc_data.eway_bill_no,'') as EwayBillNo,	gc_data.user_name as UserName, 
		isnull(gc_data.quotation_no,'') as QuotationNo, gc_data.invoice_nos as InvoiceNos,	isnull(gc_data.item_descriptions,'') as ItemDescriptions,	
		finalqry.Freight, finalqry.BC, finalqry.Hamali, finalqry.DoorDel, finalqry.Handling,  finalqry.Cartaige,  finalqry.Bulky,  finalqry.Covid,  
		finalqry.Others, finalqry.GrandTotal, gc_data.gc_type as gctype,gc_data.invoice_value as InvoiceValue,isnull(gc_data.sales_executive,'') as SalesExecutive
	from (
		select
			sumqry.gc_row_id, 
			sum(sumqry.Freight) as Freight, 
			sum(sumqry.BC) as BC, 
			sum(sumqry.Hamali) as Hamali, 
			sum(sumqry.DoorDel) as DoorDel, 
			sum(sumqry.Handling) as Handling, 
			sum(sumqry.Cartaige) as Cartaige, 
			sum(sumqry.Bulky) as Bulky, 
			sum(sumqry.Covid) as Covid, 
			sum(sumqry.Others) as Others,
			sum(sumqry.amount) as GrandTotal
		from (
			select 
				  selected_gc_list.gc_row_id, 
					case when charge_head.chrg_code = '@FRT' then isnull(lr_charges.Amount, 0) else 0 end as Freight, 
					case when charge_head.chrg_code = '@BLC' then isnull(lr_charges.Amount, 0) else 0 end as Bc, 
					case when charge_head.chrg_code = '@HML' then isnull(lr_charges.Amount, 0) else 0 end as Hamali, 
					case when charge_head.chrg_code = '@DDR' then isnull(lr_charges.Amount, 0) else 0 end as DoorDel, 
					case when charge_head.chrg_code = '@HAM' then isnull(lr_charges.Amount, 0) else 0 end as Handling, 
					case when charge_head.chrg_code = '@CRT' then isnull(lr_charges.Amount, 0) else 0 end as Cartaige, 
					case when charge_head.chrg_code = '@BLK' then isnull(lr_charges.Amount, 0) else 0 end as Bulky, 
					case when charge_head.chrg_code = '@OTH' then isnull(lr_charges.Amount, 0) else 0 end as Others, 
					case when charge_head.chrg_code = '@COV' then isnull(lr_charges.Amount, 0) else 0 end as Covid,
					isnull(lr_charges.amount, 0) as amount
			from @aGcData selected_gc_list, tbl_lr_charges lr_charges, tbl_chrg_head charge_head 
			where lr_charges.lr_chrg_item2lr_head = selected_gc_list.gc_row_id
			and   lr_charges.lr_chrg_hd2chrg_hd = charge_head.row_id
			and   lr_charges.lr_chrg_bp2app_elm = @nBookingBpRowId
		) sumqry
		group by sumqry.gc_row_id
	) finalqry
	inner join @aGcData gc_data on finalqry.gc_row_id = gc_data.gc_row_id
	left outer join @aBilledGcData billed_gc_data on finalqry.gc_row_id = billed_gc_data.gc_row_id
	where  gc_data.lr_id is not null
	order by gc_data.creation_dt, gc_data.from_branch_name, gc_data.gc_row_id;
	
final_exit:
	
end;

go

/*
	exec lgt_sp_booking_register_grid_custom1 	
		@sFromDate = '2025/01/01', @sToDate = '2025/09/20', 
		@sPayType = 'TBB,PAID,TO_PAY,FOC',  @sUseAllData = '0',
		@sFromBranches = '268436333', @sToBranches = '268436477';
*/	
