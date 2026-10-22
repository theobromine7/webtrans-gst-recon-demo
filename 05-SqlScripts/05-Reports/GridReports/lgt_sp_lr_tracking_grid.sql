if exists(select 1 from sys.objects where  lower(name) = 'lgt_sp_lr_tracking_grid' and type = 'p')
begin
	drop procedure lgt_sp_lr_tracking_grid;
end

go
     --   lgt_sp_lr_tracking_grid '2026/03/26','2026/07/02','',''   
create procedure lgt_sp_lr_tracking_grid(
	@sFromDate varchar(10),
	@sToDate varchar(10),
	@sFromBranchRowIds varchar(max),
	@sToBranchRowIds varchar(max)
) as                                
begin
	declare @aFromBranches table (branch_row_id int primary key);
	declare @aToBranches table (branch_row_id int primary key);
	
	declare @aAllBranches table 
		(site_branch_row_id int primary key, site_branch_name varchar(100), cntr_branch_row_id int, cntr_branch_name varchar(100));
		
	declare @aLrGdmLhsRowIds table (lr_row_id int primary key, gdm_row_id int, lhs_row_id int);	
		
	declare @aResultData table (
		lr_row_id int primary key,
		lr_id varchar(25),
		lr_date	datetime2,
		from_cntr_row_id int,
		from_cntr_branch_name varchar(100),
		from_site_row_id int,
		from_site_branch_name varchar(100),
		to_branch_row_id int,
		to_branch_branch_name varchar(100),
		delivery_area_row_id int,
		delivery_area_name varchar(100),
		billing_party_row_id int,
		billing_party_name varchar(400),		
		consignor_row_id int,
		consignor_name varchar(400),
		consignee_row_id int,
		consignee_name varchar(400),		
		pay_type_name varchar(50),
		invoice_no varchar(2000),
		invoice_value float,
		remarks varchar(2000),
		grand_total float,
		login_id varchar(100),
		delivery_type_name varchar(50),
		lr_total_weight float,
		lr_total_qty float,
		gdm_row_id int,
		gdm_id varchar(25),
		gdm_date datetime2,
		gdm_from_branch_row_id int,
		gdm_from_branch_name varchar(100),
		gdm_to_branch_row_id int,
		gdm_to_branch_name varchar(100),
		lhs_row_id int,
		lhs_no varchar(25),
		lhs_date datetime2,
		lhs_orginal_branch_row_id int,
		lhs_orginal_branch_name varchar(100),
		lar_number varchar(25),
		lar_date datetime2,
		lar_branch_row_id int,
		lar_branch_name varchar(100),		
		vasuli_no varchar(25),
		vasuli_date datetime2,
		vasuli_from_branch_row_id int,
		vasuli_from_branch_name varchar(100),
		vasuli_to_branch_row_id int,
		vasuli_to_branch_name varchar(100),
		cs_branch_row_id int,
		cs_branch_name varchar(100),
		cs_no varchar(25),
		cs_date datetime2,
		bill_branch_row_id int,
		bill_branch_name varchar(100),
		bill_number varchar(100),
		bill_date datetime2
	);		

	declare @sRwfDateFormat varchar(10) = 'dd/MM/yyyy';

	if exists(select 1 from tbl_app_config_var where upper(var_name) = 'RWF_REPORT_DATE_FORMAT') 
	set @sRwfDateFormat = (select def_value from tbl_app_config_var where var_name = 'RWF_REPORT_DATE_FORMAT');	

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

	insert into @aAllBranches (site_branch_row_id, site_branch_name, cntr_branch_row_id, cntr_branch_name) 
	select 
		site_branch.row_id as site_branch_row_id, site_branch.branch_name as site_branch_name,
		isnull(site_branch.rep_branch2branch,0) as cntr_branch_row_id,  isnull(cntr_branch.branch_name,'') as cntr_branch_name 
	from tbl_branch site_branch
		left outer join tbl_branch cntr_branch on site_branch.rep_branch2branch = cntr_branch.row_id;	
	
	insert into @aResultData 
	(
		lr_row_id, lr_id, lr_date, remarks,
		from_cntr_row_id, from_cntr_branch_name, from_site_row_id, from_site_branch_name,
		to_branch_row_id, to_branch_branch_name,
		delivery_area_row_id, delivery_area_name,		
		billing_party_row_id, billing_party_name, consignor_row_id, consignor_name, consignee_row_id, consignee_name,
		invoice_no, invoice_value, grand_total, lr_total_weight, lr_total_qty,
		delivery_type_name, login_id 
	) 
	--select 
	--	lr_head.row_id, lr_head.lr_id, lr_head.creation_dt, cast(remarks as varchar),
	--	site_from.cntr_branch_row_id, site_from.cntr_branch_name, from_branch.branch_row_id, site_from.site_branch_name,
	--	to_branch.branch_row_id, site_to.site_branch_name,
	--	isnull(lr_head.lr_del_area2area,0), '',
	--	lr_head.lr_billingparty2bc_cust, '', lr_head.lr_cor2bc_cust, '', lr_head.lr_con2bc_cust, '',
	--	lr_head.invoice_no, lr_head.invoice_value, lr_head.grand_total, lr_head.lr_total_weight, lr_head.lr_total_qty, 
	--	del_type.elm_ref, login_user.login_id
	--from tbl_lr_head lr_head, 
	--	@aFromBranches from_branch, @aToBranches to_branch, @aAllBranches site_from, @aAllBranches site_to,
	--	tbl_app_list_elm del_type, tbl_user login_user
	--where lr_head.lr_create2user = login_user.row_id
	--and   lr_head.lr_del_typ2app_elm = del_type.row_id
	--and  ( lr_head.lr_frm2branch = from_branch.branch_row_id or @sFromBranchRowIds='' or @sFromBranchRowIds='-1')
	--and  ( lr_head.lr_to2branch = to_branch.branch_row_id or @sToBranchRowIds='' or @sToBranchRowIds='-1')
	--and   (from_branch.branch_row_id = site_from.site_branch_row_id or @sFromBranchRowIds='' or @sFromBranchRowIds='-1')
	--and   ( to_branch.branch_row_id = site_to.site_branch_row_id  or @sToBranchRowIds='' or @sToBranchRowIds='-1')
	--and   lr_head.creation_dt between @sFromDate and @sToDate;	
	SELECT
    lr_head.row_id,
    lr_head.lr_id,
    lr_head.creation_dt,
    CAST(remarks AS VARCHAR),
    site_from.cntr_branch_row_id,
    site_from.cntr_branch_name,
    lr_head.lr_frm2branch,
    site_from.site_branch_name,
    lr_head.lr_to2branch,
    site_to.site_branch_name,
    ISNULL(lr_head.lr_del_area2area,0),
    '',
    lr_head.lr_billingparty2bc_cust,
    '',
    lr_head.lr_cor2bc_cust,
    '',
    lr_head.lr_con2bc_cust,
    '',
    lr_head.invoice_no,
    lr_head.invoice_value,
    lr_head.grand_total,
    lr_head.lr_total_weight,
    lr_head.lr_total_qty,
    del_type.elm_ref,
    login_user.login_id
FROM tbl_lr_head lr_head
INNER JOIN tbl_app_list_elm del_type
    ON lr_head.lr_del_typ2app_elm = del_type.row_id
INNER JOIN tbl_user login_user
    ON lr_head.lr_create2user = login_user.row_id

LEFT JOIN @aAllBranches site_from
    ON lr_head.lr_frm2branch = site_from.site_branch_row_id

LEFT JOIN @aAllBranches site_to
    ON lr_head.lr_to2branch = site_to.site_branch_row_id

WHERE lr_head.creation_dt BETWEEN @sFromDate AND @sToDate

AND (
        @sFromBranchRowIds = ''
        OR @sFromBranchRowIds = '-1'
        OR EXISTS
        (
            SELECT 1
            FROM @aFromBranches fb
            WHERE fb.branch_row_id = lr_head.lr_frm2branch
        )
    )

AND (
        @sToBranchRowIds = ''
        OR @sToBranchRowIds = '-1'
        OR EXISTS
        (
            SELECT 1
            FROM @aToBranches tb
            WHERE tb.branch_row_id = lr_head.lr_to2branch
        )
    );
	
	update @aResultData
		set gdm_row_id = gdm_det.gdm_det2gdm_head
	from @aResultData result_data
		inner join tbl_gdm_details gdm_det on result_data.lr_row_id = gdm_det.lr_dispatched2lr_head;

	update @aResultData
		set lhs_row_id = lhs_det.lhs_det2lhs_head
	from @aResultData result_data
		inner join tbl_lhs_det lhs_det on result_data.gdm_row_id = lhs_det.lhs_gdm2gdm_head;

	update @aResultData
		set 
			gdm_id = gdm_head.gdm_id, gdm_date = gdm_head.create_date, 
			gdm_from_branch_row_id = gdm_head.gdm_create2branch, gdm_to_branch_row_id = gdm_head.gdm_to_br2branch,
			lhs_no = lhs_head.lhs_no, lhs_date = lhs_head.create_dt, lhs_orginal_branch_row_id = lhs_head.lhs_org_br2branch			
	from @aResultData result_data
		inner join tbl_gdm_head gdm_head on result_data.gdm_row_id =  gdm_head.row_id
		inner join tbl_lhs_head lhs_head on result_data.lhs_row_id =  lhs_head.row_id;

	update @aResultData
		set lar_number = lar_head.lar_numer, lar_date = create_dt, lar_branch_row_id = lar_created2branch,	lar_branch_name = lar_branch.site_branch_name
	from @aResultData result_data
		inner join tbl_lar_head lar_head on result_data.lhs_row_id = lar_head.lar_lhs2lhs_head
		inner join @aAllBranches lar_branch on lar_head.lar_created2branch = lar_branch.site_branch_row_id;

	update @aResultData
		set 
			gdm_from_branch_name = gdm_from_branch.site_branch_name, 
			gdm_to_branch_name = gdm_to_branch.site_branch_name, 
			lhs_orginal_branch_name = lhs_from_branch.site_branch_name,
			delivery_area_name = isnull(area.name,'')
	from @aResultData result_data
		inner join @aAllBranches gdm_from_branch on result_data.gdm_from_branch_row_id = gdm_from_branch.site_branch_row_id
		inner join @aAllBranches gdm_to_branch on result_data.gdm_to_branch_row_id = gdm_to_branch.site_branch_row_id
		inner join @aAllBranches lhs_from_branch on result_data.lhs_orginal_branch_row_id = lhs_from_branch.site_branch_row_id
		left outer join tbl_area area on result_data.delivery_area_row_id = area.row_id;

	update @aResultData
		set 
			billing_party_name = billing_party.cust_name, 
			consignor_name = consignor.cust_name, 
			consignee_name = consignee.cust_name 
	from @aResultData result_data
		inner join tbl_bus_cust billing_party on result_data.billing_party_row_id = billing_party.row_id
		inner join tbl_bus_cust consignor on result_data.consignor_row_id = consignor.row_id
		inner join tbl_bus_cust consignee on result_data.consignee_row_id = consignee.row_id;
	
	delete from @aFromBranches;
	delete from @aToBranches;
	delete from @aAllBranches;
	delete from @aLrGdmLhsRowIds;
	
	select 
		lr_row_id, isnull(lr_id,''), isnull(format(lr_date, @sRwfDateFormat),'') as lr_date,
		isnull(from_cntr_row_id,'') as from_cntr_row_id, isnull(from_cntr_branch_name,'') asfrom_cntr_branch_name , isnull(from_site_row_id,'') as from_site_row_id, isnull(from_site_branch_name,'') as from_site_branch_name, isnull(to_branch_row_id,'') as to_branch_row_id, isnull(to_branch_branch_name,'') as to_branch_branch_name, 
		isnull(delivery_area_row_id,'') as delivery_area_row_id, isnull(delivery_area_name,'') as delivery_area_name, isnull(billing_party_row_id,'') as billing_party_row_id, isnull(billing_party_name,'') as billing_party_name, isnull(consignor_row_id,'') as consignor_row_id, isnull(consignor_name,'') as consignor_name, isnull(consignee_row_id,'') as consignee_row_id, isnull(consignee_name,'') as consignee_name, isnull(pay_type_name,'') as pay_type_name, invoice_no, invoice_value, isnull(remarks,'') as remarks, grand_total, login_id, delivery_type_name, lr_total_weight, lr_total_qty, 
		isnull(gdm_row_id,'') as gdm_row_id, isnull(gdm_id,'') as gdm_id, isnull(format(gdm_date, @sRwfDateFormat),'') as gdm_date, 
		isnull(gdm_from_branch_row_id,'') as gdm_from_branch_row_id, isnull(gdm_from_branch_name,'') as gdm_from_branch_name, isnull(gdm_to_branch_row_id,'') as gdm_to_branch_row_id, isnull(gdm_to_branch_name,'') as gdm_to_branch_name, 
		isnull(lhs_row_id,'') as lhs_row_id, isnull(lhs_no,'') as lhs_no, isnull(format(lhs_date, @sRwfDateFormat),'') as lhs_date, 
		isnull(lhs_orginal_branch_row_id,'') as lhs_orginal_branch_row_id, isnull(lhs_orginal_branch_name,'') as lhs_orginal_branch_name, isnull(lar_number,'') as lar_number, isnull(format(lar_date, @sRwfDateFormat),'') as lar_date, isnull(lar_branch_row_id,'') as lar_branch_row_id, isnull(lar_branch_name,'') as lar_branch_name, 
		isnull(vasuli_no,'') as vasuli_no, isnull(format(vasuli_date, @sRwfDateFormat),'') as vasuli_date, 
		isnull(vasuli_from_branch_row_id,'') as vasuli_from_branch_row_id, isnull(vasuli_from_branch_name,'') as vasuli_from_branch_name, isnull(vasuli_to_branch_row_id,'') as vasuli_to_branch_row_id, isnull(vasuli_to_branch_name,'') as vasuli_to_branch_name, 
		isnull(cs_branch_row_id,'') as cs_branch_row_id, isnull(cs_branch_name,'') as cs_branch_name, isnull(cs_no,'') as cs_no, isnull(format(cs_date, @sRwfDateFormat),'') as cs_date, 
		isnull(bill_branch_row_id,'') as bill_branch_row_id, isnull(bill_branch_name,'') as bill_branch_name, isnull(bill_number,'') as bill_number, isnull(format(bill_date, @sRwfDateFormat),'') as bill_date 	
	from @aResultData;
end; 
 
go
 
/*
	exec lgt_sp_lr_tracking_grid 
		@sFromDate = '2025/06/01',	@sToDate = '2025/06/30',
		@sFromBranchRowIds = '268436333', @sToBranchRowIds = '268436473';
*/
