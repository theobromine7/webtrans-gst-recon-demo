/* A3UAT - NG framework functions and SPs copied verbatim from WEBTRANS_SWAYAMBHUUAT (2026-10-15 17:30; compat 100,
   indent removed, legacy numbering). 07_a3_overrides.sql replaces lgt_sp_GetSeriesNumber_LR and
   lgt_sp_postSaveLrEntity afterwards. Each object keeps its own QUOTED_IDENTIFIER / ANSI_NULLS. */
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.Fun_AppListElmTBL') is not null drop function dbo.[Fun_AppListElmTBL];
go
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE FUNCTION [Fun_AppListElmTBL]
(	
	-- Add the parameters for the function here
	@rowid int
)

RETURNS @AppLstElm TABLE 
(
 Name varchar(100),
 ElmRef varchar(100)
 )
AS

 begin
	insert into @AppLstElm 	SELECT name,elm_ref   from TBL_APP_LIST_ELM where row_id =@rowid
 
 
return
end
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.rwf_fn_getAppListElmRowId') is not null drop function dbo.[rwf_fn_getAppListElmRowId];
go

create function rwf_fn_getAppListElmRowId(  
   @sListName varchar(100), @sElmRef varchar(100)  
)  
returns int  
as  
begin  
   declare @nAppListElmRowId int = 0;
  
   set @nAppListElmRowId = (
		select b.row_id   
		from tbl_app_list_elm b, tbl_app_list a  
		where b.list_elm2app_list = a.row_id  
		and   a.list_ref = @sListName  
		and  b.elm_ref = @sElmRef
   );  
  
   set @nAppListElmRowId = isnull(@nAppListElmRowId,-1);  

   return @nAppListElmRowId;  
end;  

/*  
	Usage notes:

	declare 
		@nGdmLoadingRowId int = dbo.rwf_fn_getAppListElmRowId('GDM_OPS_STATUS','LOADING'),
		@nGdmTypeRegularRowId int = dbo.rwf_fn_getAppListElmRowId('GDM_TYPE','REGULAR_GDM'),
		@nAccTypeVehAgentRowId int = dbo.rwf_fn_getAppListElmRowId('ACCOUNT_TYPES','VEHICLE_AGENT'),
		@nBillReceiptTypeCashRowId int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH1')
	
	select @nGdmLoadingRowId,@nGdmTypeRegularRowId,@nAccTypeVehAgentRowId,@nBillReceiptTypeCashRowId;
	
	select top 5 * from tbl_gdm_head where gdm_status2app_elm = dbo.rwf_fn_getAppListElmRowId('GDM_OPS_STATUS','LOADING') order by row_id desc;
*/
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.Split') is not null drop function dbo.[Split];
go
CREATE FUNCTION [dbo].[Split](@String nvarchar(4000), @Delimiter char(1))  
RETURNS @Results TABLE (Items nvarchar(4000))  
AS  
BEGIN  
DECLARE @INDEX INT  
DECLARE @SLICE nvarchar(4000)  
-- HAVE TO SET TO 1 SO IT DOESNT EQUAL Z  
--     ERO FIRST TIME IN LOOP  
SELECT @INDEX = 1  
WHILE @INDEX !=0  
BEGIN  
-- GET THE INDEX OF THE FIRST OCCURENCE OF THE SPLIT CHARACTER  
SELECT @INDEX = CHARINDEX(@Delimiter,@STRING)  
-- NOW PUSH EVERYTHING TO THE LEFT OF IT INTO THE SLICE VARIABLE  
IF @INDEX !=0  
SELECT @SLICE = LEFT(@STRING,@INDEX - 1)  
ELSE  
SELECT @SLICE = @STRING  
-- PUT THE ITEM INTO THE RESULTS SET  
INSERT INTO @Results(Items) VALUES(@SLICE)  
-- CHOP THE ITEM REMOVED OFF THE MAIN STRING  
SELECT @STRING = RIGHT(@STRING,LEN(@STRING) - @INDEX)  
-- BREAK OUT IF WE ARE DONE  
IF LEN(@STRING) = 0 BREAK  
END  
RETURN  
END
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.udf_GetNumeric') is not null drop function dbo.[udf_GetNumeric];
go
CREATE FUNCTION dbo.udf_GetNumeric      
(@strAlphaNumeric VARCHAR(256))      
RETURNS VARCHAR(256)      
AS      
BEGIN      
DECLARE @intAlpha INT      
SET @intAlpha = PATINDEX('%[^0-9]%', @strAlphaNumeric)      
BEGIN      
WHILE @intAlpha > 0      
BEGIN      
SET @strAlphaNumeric = STUFF(@strAlphaNumeric, @intAlpha, 1, '' )      
SET @intAlpha = PATINDEX('%[^0-9]%', @strAlphaNumeric )      
END      
END      
RETURN ISNULL(@strAlphaNumeric,0)      
END
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_all_branches') is not null drop function dbo.[lgt_sp_all_branches];
go

create procedure lgt_sp_all_branches(
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)   
as
begin 
	select top (@nTopRows)
		cast(a.row_id as varchar) as Code,  a.branch_name as Text, b.elm_ref as BranchType
	from tbl_branch a, tbl_app_list_elm b
 	where a.branch_type2app_elm = b.row_id;	
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_booking_register_grid') is not null drop function dbo.[lgt_sp_booking_register_grid];
go

create procedure lgt_sp_booking_register_grid(
	@sFromDate varchar(10), 
	@sToDate varchar(10), 
	@sPayType varchar(200),
	@sFromBranches varchar(max), 
	@sToBranches varchar(max),
	@sUseAllData varchar(1)	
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
	
	declare @aSiteCntrBranches table (
			site_row_id int primary key, site_branch_name varchar(100), cntr_row_id int, cntr_branch_name varchar(100)
		);	

		-- invoice_value	invoice_no
	declare @aGcData table (
		gc_row_id int primary key,		
		lr_id varchar(25),		
		creation_dt datetime2,
		from_cntr_branch_name varchar(300),
		from_branch_row_id int,
		from_branch_name varchar(300),
		to_cntr_branch_name varchar(300),
		to_branch_row_id int,					
		to_branch_name varchar(300),
		current_branch_row_id int,
		current_branch varchar(300),
		consignor_row_id int,
		consignee_row_id int,
		billing_party_row_id int,
		consignor varchar(8000),
		consignee varchar(8000),
		billing_party varchar(8000),
		delivery_type_row_id int,
		pay_type_row_id int,
		delivery_type varchar(300),
		delivery_area varchar(300),
		delivery_pincode varchar(50),
		pay_type varchar(300),
		invoice_nos varchar(8000),
		invoice_value float,
		item_descriptions varchar(8000),
		item_rate float,
		total_quantity float,
		total_actual_weight float,	
		total_charged_weight float,				
		eway_bill_no varchar(50),
		user_row_id int,
		user_name varchar(75),
		quotation_no varchar(8000),
		transport_mode varchar(300),
		scheduled_date datetime2,
		remarks varchar(8000),
		custom_status varchar(800),
		pod_status varchar(800),
		last_status_date datetime2,
		is_pod_upload	bit,
		pod_upload_date datetime2,
		reference_no varchar(120)
	);

	declare @aBilledGcData table (gc_row_id int primary key, challan_id varchar(30), challan_date datetime2);
	
	declare @aDeliveryFlowData as table (
		gc_row_id int primary key, 
		gdm_row_id int, gdm_date datetime2,  
		lhs_row_id int, lhs_date datetime2,  
		lar_row_id int, lar_date datetime2,
		drs_row_id int, drs_date datetime2,
		drs_settle_row_id int, drs_settle_date datetime2, drs_settle_status varchar(50),
		pod_row_id int, pod_date datetime2
	); 	
	
	declare @sRwfDateFormat varchar(10) = 'dd/MM/yyyy';

	if exists(select 1 from tbl_app_config_var where upper(var_name) = 'RWF_REPORT_DATE_FORMAT') 
	set @sRwfDateFormat = (select def_value from tbl_app_config_var where var_name = 'RWF_REPORT_DATE_FORMAT');	
	
	insert into @aSiteCntrBranches
	select 
		site_branch.row_id as site_row_id, site_branch.branch_name as site_branch_name,
		isnull(cntr_branch.row_id,0) as cntr_row_id, isnull(cntr_branch.branch_name,'') as cntr_branch_name
	from tbl_branch site_branch
	left outer join tbl_branch cntr_branch on site_branch.rep_branch2branch = cntr_branch.row_id;

	/* Stage 0 - Get all master data in temp tables */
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

	/* Stage 01 - Get/build lr base data set with core fields for report */
	insert into @aGcData 
		(
			gc_row_id, lr_id, creation_dt, from_branch_row_id, to_branch_row_id, 
			current_branch_row_id, current_branch,
			consignor_row_id, consignee_row_id, billing_party_row_id, invoice_value,
			pay_type_row_id, delivery_type_row_id, delivery_area,	delivery_pincode,
			eway_bill_no, quotation_no, user_row_id, user_name,
			remarks, scheduled_date, transport_mode, is_pod_upload, pod_upload_date, 
			reference_no
		)
	select lr_head.row_id, lr_head.lr_id, lr_head.creation_dt, 
		lr_head.lr_frm2branch, lr_head.lr_to2branch, 
		lr_head.lr_current_br2site, curr_branch.site_branch_name,
		lr_head.lr_cor2bc_cust, lr_head.lr_con2bc_cust, lr_head.lr_billingparty2bc_cust, lr_head.invoice_value,
		lr_head.lr_payment_type2app_elm, lr_head.lr_del_typ2app_elm, isnull(to_area.name,''), isnull(to_area.pincode,''), 
		lr_head.eway_bill_no, lr_head.quatation_no,	lr_head.lr_create2user, login_user.login_id,
		lr_head.remarks, lr_head.reporting_date, transport_mode.elm_ref,
		cast(lr_head.is_pod_upload as bit), lr_head.pod_upload_dt,
		isnull(lr_head.reference_no,'') as reference_no
	from tbl_lr_head lr_head 
		inner join @aFromBranches from_branch_filter on lr_head.lr_frm2branch = from_branch_filter.branch_row_id
		inner join @aToBranches to_branch_filter on lr_head.lr_to2branch = to_branch_filter.branch_row_id
		inner join @aSiteCntrBranches curr_branch on lr_head.lr_current_br2site = curr_branch.site_row_id
		inner join  @aPayTypeRowIds pay_type_filter on lr_head.lr_payment_type2app_elm = pay_type_filter.app_elm_row_id
		inner join tbl_user login_user on lr_head.lr_create2user = login_user.row_id
		left outer join tbl_app_list_elm transport_mode on lr_head.lr_transmode2app_elm = transport_mode.row_id
		left outer join tbl_area to_area on lr_head.lr_del_area2area = to_area.row_id
	where lr_head.creation_dt between @sFromDate and @sToDate;
	--and   lr_head.row_id in (269843009,269841204,269837384,269840815,269840623,269842526,269842733);
	
	print concat(cast(getdate() as varchar), ' Debug 01 base GC selected count = ', cast(@@rowcount as varchar));		
	
	/* Stage 02 - Get all lr based TMS flow data */
	insert into @aDeliveryFlowData (gc_row_id) select gc_row_id from @aGcData;
	
	update @aDeliveryFlowData
		set gdm_row_id = coreqry.gdm_row_id, gdm_date = coreqry.gdm_date
	from @aDeliveryFlowData gc_data 
	inner join (
		select gc_data.gc_row_id, gdm_dtl.gdm_det2gdm_head as gdm_row_id, gdm_head.entry_date as gdm_date,
			row_number() over(partition by gdm_dtl.lr_dispatched2lr_head 
					order by gdm_dtl.row_id desc) as rownum   
		from  @aGcData gc_data
			inner join tbl_gdm_details gdm_dtl on gc_data.gc_row_id = gdm_dtl.lr_dispatched2lr_head 
			inner join tbl_gdm_head gdm_head on gdm_head.row_id = gdm_dtl.gdm_det2gdm_head
		) coreqry on gc_data.gc_row_id = coreqry.gc_row_id
		where coreqry.rownum=1;
		
	update @aDeliveryFlowData
	set lhs_row_id = lhs_det.lhs_det2lhs_head, lhs_date = lhs_head.create_dt
	from @aDeliveryFlowData gc_row_ids
		inner join tbl_lhs_det lhs_det on gc_row_ids.gdm_row_id = lhs_det.lhs_gdm2gdm_head
		inner join tbl_lhs_head lhs_head on lhs_det.lhs_det2lhs_head = lhs_head.row_id;
	
	update @aDeliveryFlowData
		set lar_row_id = lar_head.row_id, lar_date = lar_head.create_dt
	from  @aDeliveryFlowData gc_row_ids
		inner join tbl_lar_head lar_head on gc_row_ids.gdm_row_id = lar_head.lar_gdm2gdm
		inner join @aSiteCntrBranches lar_branch on lar_head.lar_created2branch = lar_branch.site_row_id;	

	update @aDeliveryFlowData
		set pod_row_id = grpqry.pod_row_id, pod_date = grpqry.pod_date
	from @aDeliveryFlowData gc_row_ids
	inner join (
		select coreqry.gc_row_id, isnull(coreqry.pod_row_id,0) as pod_row_id,  coreqry.pod_date
		from (
		select gc_data.gc_row_id, pod_dtl.row_id as pod_row_id, pod_dtl.del_date as pod_date,
			row_number() over(partition by pod_dtl.pod_lr2lr_head 
			       order by pod_dtl.del_date desc) as rownum   
		from @aDeliveryFlowData gc_data
			left outer join tbl_pod_details pod_dtl on gc_data.gc_row_id = pod_dtl.pod_lr2lr_head 
		) coreqry
		where coreqry.rownum=1
	) grpqry on	gc_row_ids.gc_row_id = grpqry.gc_row_id;

	update @aDeliveryFlowData
	set drs_row_id = coreqry.drs_row_id, drs_date = coreqry.drs_date 
	from @aDeliveryFlowData gc_row_ids
	left outer join (
			select td.ts_det2lr_head, td.ts_det2ts_head as drs_row_id, td.linked_dt as drs_date,
								row_number() over(partition by td.ts_det2lr_head order by td.linked_dt desc) as rownum
			from tbl_temposheet_det td
		) coreqry on gc_row_ids.gc_row_id = coreqry.ts_det2lr_head
		where coreqry.rownum=1;	

	update @aDeliveryFlowData
	set 
		drs_settle_row_id = coreqry.drs_settle_row_id,  drs_settle_date = coreqry.drs_settle_date, drs_settle_status = coreqry.name
	from @aDeliveryFlowData gc_row_ids
		inner join (
			select ts_settle_dtl.ts_set_det2lr_head as gc_row_id, ts_settle_dtl.ts_set_det2ts_set as drs_settle_row_id, ts_settle_dtl.linked_dt as drs_settle_date, 
								app_list_elm.name, row_number() over(partition by ts_settle_dtl.ts_set_det2lr_head order by ts_settle_dtl.linked_dt desc) as rownum 								
         from @aDeliveryFlowData gc_data, tbl_ts_settlement_det ts_settle_dtl, tbl_app_list_elm app_list_elm			
			where gc_data.gc_row_id = ts_settle_dtl.ts_set_det2lr_head
			and   ts_settle_dtl.ts_set_det_status2app_elm = app_list_elm.row_id
			and   ts_settle_dtl.ts_set_det2ts_head = gc_data.drs_row_id
		) coreqry on coreqry.gc_row_id = gc_row_ids.gc_row_id
	where coreqry.rownum = 1;	
	 
	print concat(cast(getdate() as varchar), ' Debug 02 delivery flow data build completed');		
	--select * from @aDeliveryFlowData;
	
	/* Stage 03 - Get other data for report before selecting final result SQL */
	update @aGcData 
	set 
		from_cntr_branch_name = from_branch.cntr_branch_name, from_branch_name = from_branch.site_branch_name,
		to_cntr_branch_name = to_branch.cntr_branch_name, to_branch_name = to_branch.site_branch_name,
		consignor = consignor.cust_name, consignee = consignee.cust_name, billing_party = billing_party.cust_name,
		pay_type = pay_type.elm_ref, delivery_type = delivery_type.elm_ref,
		item_rate = (select top 1 item_rate from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id),
		total_quantity = (select sum(item_qty) from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id),		
		total_charged_weight = (select sum(item_charged_wt) from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id),		
		total_actual_weight = (select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id),		
		invoice_nos = (select stuff((select ',' + invoice_no as [text()] from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id	for xml path('')),1,1,'')),
		item_descriptions = (select stuff((select ',' + item_desc as [text()] from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id	for xml path('')),1,1,''))
	from @aGcData gc_data		
		inner join @aSiteCntrBranches from_branch on gc_data.from_branch_row_id = from_branch.site_row_id
		inner join @aSiteCntrBranches to_branch on gc_data.to_branch_row_id = to_branch.site_row_id
		inner join tbl_bus_cust consignor on gc_data.consignor_row_id = consignor.row_id
		inner join tbl_bus_cust consignee on gc_data.consignee_row_id = consignee.row_id
		inner join tbl_bus_cust billing_party on gc_data.billing_party_row_id = billing_party.row_id
		inner join tbl_app_list_elm pay_type on gc_data.pay_type_row_id =	pay_type.row_id
		inner join tbl_app_list_elm delivery_type on gc_data.delivery_type_row_id = delivery_type.row_id

	update @aGcData 
	set 
		custom_status = case 		
			when delivery_type = 'GODOWN' and isnull(flow_data.pod_row_id, 0) = 0 then 'Godown Delivery Stock @ ' 
			when isnull(flow_data.pod_row_id, 0) <> 0 then 'Delivered @ '
			when isnull(flow_data.drs_row_id, 0) <> 0 and ISNULL(flow_data.drs_settle_row_id, 0)= 0  then 'Out for Delivery @ '
			when isnull(flow_data.drs_settle_status,'') ='' and ISNULL(flow_data.drs_row_id, 0) <> 0  then 'Out for Delivery @ '
			when isnull(flow_data.drs_settle_status,'') <> '' then flow_data.drs_settle_status + ' @ '  
			when isnull(flow_data.drs_settle_status,'') = '' and isnull(flow_data.gdm_row_id, 0) <> 0 
				and isnull(flow_data.lar_row_id, 0) <> 0 and gc_data.current_branch_row_id <> gc_data.to_branch_row_id then 'Stock for Transshipment @ ' 
			when isnull(flow_data.drs_settle_status,'') = '' and isnull(flow_data.gdm_row_id, 0) <> 0  
				and isnull(flow_data.lar_row_id, 0)<> 0 and gc_data.current_branch_row_id = gc_data.to_branch_row_id then 'Stock for DRS @ '
			when isnull(flow_data.gdm_row_id, 0) <> 0 and isnull(flow_data.drs_settle_status,'') = '' and isnull(flow_data.lhs_row_id, 0) <> 0 then 'In Transit @ '
			when isnull(flow_data.gdm_row_id, 0) <> 0 and isnull(flow_data.drs_settle_status,'') = '' and isnull(flow_data.lhs_row_id, 0) = 0 
				and isnull(flow_data.lhs_row_id, 0) = 0 then 'Manifest done butÂ pending for LHS @ ' 
			when isnull(flow_data.drs_settle_status,'') = '' and gc_data.from_branch_row_id = gc_data.to_branch_row_id then 'Booked stock for DRS @ ' 				
			else 'Booking for Transshipment @ ' 
		end + gc_data.current_branch,		
		last_status_date = case 
			when gc_data.delivery_type = 'GODOWN' and gc_data.current_branch_row_id = gc_data.to_branch_row_id 
				and gc_data.from_branch_row_id = gc_data.to_branch_row_id and isnull(flow_data.pod_row_id, 0) = 0 then gc_data.creation_dt			
			when gc_data.delivery_type = 'GODOWN' and gc_data.current_branch_row_id = gc_data.to_branch_row_id 
				and gc_data.from_branch_row_id <> gc_data.to_branch_row_id and isnull(flow_data.pod_row_id, 0) = 0 then flow_data.lar_date
			when isnull(flow_data.pod_row_id, 0) <> 0 then flow_data.pod_date
			when isnull(flow_data.drs_settle_status, '') <> '' then flow_data.drs_settle_date 			
			when isnull(flow_data.drs_settle_status, '') = '' and isnull(flow_data.gdm_row_id, 0) <> 0 and isnull(flow_data.lar_row_id, 0) <> 0 
				and gc_data.current_branch_row_id <> gc_data.to_branch_row_id then isnull(flow_data.drs_date, flow_data.lar_date)
			when isnull(flow_data.drs_settle_status, '') = '' and isnull(flow_data.gdm_row_id, 0) <> 0 and isnull(flow_data.lar_row_id, 0) <> 0 
				and gc_data.current_branch_row_id = gc_data.to_branch_row_id then isnull(flow_data.drs_date, flow_data.lar_date)
			when isnull(flow_data.drs_settle_status, '') = '' and isnull(flow_data.gdm_row_id, 0) <> 0 
				and isnull(flow_data.lhs_row_id, 0) <> 0 then isnull(flow_data.drs_date, flow_data.lhs_date)
			when isnull(flow_data.drs_settle_status, '') = '' and isnull(flow_data.gdm_row_id, 0) <> 0 
				and isnull(flow_data.lhs_row_id, 0) = 0  and isnull(flow_data.lar_row_id, 0) = 0 then isnull(flow_data.drs_date, flow_data.gdm_date)
			when isnull(flow_data.drs_settle_status, '') = '' and gc_data.current_branch_row_id = gc_data.to_branch_row_id 
				then isnull(flow_data.drs_date, gc_data.creation_dt)			
			else gc_data.creation_dt			
		end,		
		pod_status = case	
			when gc_data.is_pod_upload = 1 
				then 'Uploaded on ' + format(gc_data.pod_upload_date, 'MMMM d, yyyy') + ' at ' + format(gc_data.pod_upload_date, 'hh:mm:ss tt', 'en-US') 
			else 'Pending for Uploading' 
		end		
	from @aGcData gc_data
		inner join @aDeliveryFlowData flow_data on gc_data.gc_row_id = flow_data.gc_row_id;
	
	print concat(cast(getdate() as varchar), ' Debug 03 delivery flow data, combined to other fields in report data set completed');		
	
	select gc_data.gc_row_id, gc_data.lr_id as GcNo, format(gc_data.creation_dt,@sRwfDateFormat) as GcDate, gc_data.pay_type as PayType,
		isnull(format(gc_data.scheduled_date,@sRwfDateFormat),'') as scheduled_date, gc_data.transport_mode, 
		isnull(gc_data.custom_status, concat('Booking for Transshipment @', gc_data.current_branch)) as custom_status, 		
		format(isnull(gc_data.last_status_date,gc_data.creation_dt), @sRwfDateFormat) as last_status_date,	
		isnull(gc_data.pod_status, 'Pending for Uploading') as pod_status, 
		isnull(gc_data.remarks,'') as remarks,
		case when gc_data.pay_type = 'PAID' then isnull(billed_gc_data.challan_id,'') else '' end as PaidCs,
		case when gc_data.pay_type = 'TO_PAY' then isnull(billed_gc_data.challan_id,'') else '' end as CashInvoice,
		--isnull(billed_gc_data.challan_date,'') as CashInvoiceDate,	
		isnull(format(billed_gc_data.challan_date, @sRwfDateFormat),'') as CashInvoiceDate,
		gc_data.from_cntr_branch_name as FromCntrBranchName, gc_data.from_branch_name as FromBranch, 
		gc_data.to_cntr_branch_name  as ToCntrBranchName, gc_data.to_branch_name as ToBranch, 
		gc_data.delivery_type as DeliveryType, gc_data.delivery_area as DeliveryArea, gc_data.delivery_pincode as DeliveryPincode,	
		gc_data.consignor as Consignor, gc_data.consignee as Consignee, gc_data.billing_party as BillingParty, 
		gc_data.item_rate as Rate, gc_data.total_quantity as Quantity, gc_data.total_actual_weight as Weight,	gc_data.total_charged_weight as ChargedWeight,
		isnull(gc_data.eway_bill_no,'') as EwayBillNo,	gc_data.user_name as UserName, 
		isnull(gc_data.quotation_no,'') as QuotationNo, gc_data.invoice_nos as InvoiceNos, gc_data.invoice_value as InvoiceValue, isnull(gc_data.item_descriptions,'') as ItemDescriptions,	
		gc_data.reference_no,
		finalqry.Freight, finalqry.BC, finalqry.Hamali, finalqry.DoorDel, finalqry.Handling,  finalqry.Cartaige,  finalqry.Bulky,  finalqry.Covid,  
		finalqry.Others, finalqry.GrandTotal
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
	order by gc_data.creation_dt desc;
	
	print concat(cast(getdate() as varchar), ' Debug 04 report execution completed');		
final_exit:
	
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_booking_register_grid_custom1') is not null drop function dbo.[lgt_sp_booking_register_grid_custom1];
go

create procedure lgt_sp_booking_register_grid_custom1(
	@sFromDate varchar(10), 
	@sToDate varchar(10), 
	@sPayType varchar(200),
	@sUseAllData varchar(1),
	@sFromBranches varchar(max), 
	@sToBranches varchar(max) 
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
		pay_type varchar(50),
		invoice_nos varchar(400),
		item_descriptions varchar(800),
		item_rate float,
		total_quantity float,
		total_actual_weight float,		
		total_charged_weight float,
		eway_bill_no varchar(50),
		user_row_id int,
		user_name varchar(75),
		quotation_no varchar(100)
	);

	declare @aBilledGcData table (gc_row_id int primary key, challan_id varchar(30), challan_date datetime2);
	
	declare @sRwfDateFormat varchar(10) = 'dd/MM/yyyy';

	if exists(select 1 from tbl_app_config_var where upper(var_name) = 'RWF_REPORT_DATE_FORMAT') 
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
			delivery_type_row_id, pay_type_row_id, user_row_id			
		)
	select a.row_id, a.lr_frm2branch, a.lr_to2branch,
		a.lr_cor2bc_cust, a.lr_con2bc_cust, a.lr_billingparty2bc_cust,
		a.lr_del_typ2app_elm, a.lr_payment_type2app_elm, a.lr_create2user
	from tbl_lr_head a, @aFromBranches b, @aToBranches c, @aPayTypeRowIds d
	where a.lr_frm2branch = b.branch_row_id
	and   a.lr_to2branch = c.branch_row_id
	and   a.lr_payment_type2app_elm = d.app_elm_row_id
	and 	a.creation_dt between @sFromDate and @sToDate;
	--and   a.creation_dt <> '2025-01-26';
	
	update @aGcData set 
		from_cntr_branch_name = from_cntr_branch.cntr_branch_name, to_cntr_branch_name = to_cntr_branch.cntr_branch_name
	from @aGcData gc_data
		inner join @aCntrBranches from_cntr_branch on gc_data.from_branch_row_id = from_cntr_branch.site_row_id
		inner join @aCntrBranches to_cntr_branch on gc_data.to_branch_row_id = to_cntr_branch.site_row_id;
	
	update @aGcData 
	set lr_id = lr_head.lr_id, creation_dt = lr_head.creation_dt, 
		eway_bill_no = lr_head.eway_bill_no, quotation_no = lr_head.quatation_no, user_name = login_user.login_id,
		from_branch_name = from_branch.branch_name, to_branch_name = to_branch.branch_name,
		consignor = consignor.cust_name, consignee = consignee.cust_name, billing_party = billing_party.cust_name,
		pay_type = pay_type.elm_ref, delivery_type = delivery_type.elm_ref,
		item_rate = (select top 1 item_rate from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id),
		total_quantity = (select sum(item_qty) from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id),
		total_actual_weight = (select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id),
		total_charged_weight = (select sum(item_charged_wt) from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id),
		invoice_nos = (select stuff((select ',' + invoice_no as [text()] from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id	for xml path('')),1,1,'')),
		item_descriptions = (select stuff((select ',' + item_desc as [text()] from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id	for xml path('')),1,1,''))
	from @aGcData gc_data		
	inner join tbl_lr_head lr_head on lr_head.row_id = gc_data.gc_row_id
	inner join tbl_branch from_branch on from_branch.row_id = gc_data.from_branch_row_id
	inner join tbl_branch to_branch on to_branch.row_id = gc_data.to_branch_row_id
	inner join tbl_bus_cust consignor on consignor.row_id = gc_data.consignor_row_id
	inner join tbl_bus_cust consignee on consignee.row_id = gc_data.consignee_row_id
	inner join tbl_bus_cust billing_party on billing_party.row_id = gc_data.billing_party_row_id	
	inner join tbl_app_list_elm pay_type on pay_type.row_id = gc_data.pay_type_row_id	
	inner join tbl_app_list_elm delivery_type on delivery_type.row_id = gc_data.delivery_type_row_id
	inner join tbl_user login_user on login_user.row_id = gc_data.user_row_id;	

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
		case when gc_data.pay_type = 'PAID' then isnull(billed_gc_data.challan_id,'') else '' end as PaidCs,
		case when gc_data.pay_type = 'TO_PAY' then isnull(billed_gc_data.challan_id,'') else '' end as CashInvoice,
		isnull(format(billed_gc_data.challan_date, @sRwfDateFormat),'') as CashInvoiceDate,
		gc_data.from_cntr_branch_name as FromCntrBranchName, gc_data.from_branch_name as FromBranch, 
		gc_data.to_cntr_branch_name  as ToCntrBranchName, gc_data.to_branch_name as ToBranch, 
		gc_data.delivery_type as DeliveryType,
		gc_data.consignor as Consignor, gc_data.consignee as Consignee, gc_data.billing_party as BillingParty, 
		gc_data.item_rate as Rate, gc_data.total_quantity as Quantity, gc_data.total_actual_weight as ActualWeight,	gc_data.total_charged_weight as ChargedWeight,
		isnull(gc_data.eway_bill_no,'') as EwayBillNo,	gc_data.user_name as UserName, 
		isnull(gc_data.quotation_no,'') as QuotationNo, gc_data.invoice_nos as InvoiceNos,	isnull(gc_data.item_descriptions,'') as ItemDescriptions,	
		finalqry.Freight, finalqry.BC, finalqry.Hamali, finalqry.DoorDel, finalqry.Handling,  finalqry.Cartaige,  finalqry.Bulky,  finalqry.Covid,  
		finalqry.Others, finalqry.GrandTotal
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
	order by gc_data.creation_dt, gc_data.from_branch_name, gc_data.gc_row_id;
	
final_exit:
	
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_cash_statement_detail_grid') is not null drop function dbo.[lgt_sp_cash_statement_detail_grid];
go

CREATE PROCEDURE lgt_sp_cash_statement_detail_grid
(
    @sFromDate     DATE,
    @sToDate       DATE,
    @sFromBranches VARCHAR(MAX),
    @sUseAllData   VARCHAR(1) = '0'
)
AS
BEGIN
    SET NOCOUNT ON;


DECLARE @cashrowid INT =dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH');

DECLARE @rcptroid INT =dbo.rwf_fn_getAppListElmRowId('BILL_TYPE','RECEIPT');


DECLARE @creditrowid INT =dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');


CREATE TABLE #Branches
(
    branch_row_id INT PRIMARY KEY
);

IF (@sFromBranches <> '0')
BEGIN
    INSERT INTO #Branches (branch_row_id)
    SELECT CAST(val AS INT)
    
	 FROM dbo.fn_String_To_Table(@sFromBranches, ',',1);
END

CREATE TABLE #chlnrowid
(
    chlnrowid INT PRIMARY KEY
);

CREATE TABLE #chlnrowid_sales
(
    chlnrowid  INT,
    chlndate   DATE,
    chlnbranch INT
);

CREATE TABLE #FinalOutput
(
    cs_no           VARCHAR(50),
    cs_date         DATE,
    cs_branch       VARCHAR(200),

    bill_branch     VARCHAR(200),
    bill_date       DATE,
    bill_no         VARCHAR(50),

    gc_no           VARCHAR(50),
    gc_date         DATE,

    pay_type        VARCHAR(100),
    party_name      VARCHAR(200),

    invoice_amount  DECIMAL(18,2) DEFAULT 0,
    deduction       DECIMAL(18,2) DEFAULT 0,
    tds             DECIMAL(18,2) DEFAULT 0,
    excess_amount   DECIMAL(18,2) DEFAULT 0,
    received_amount DECIMAL(18,2) DEFAULT 0,
	orderby VARCHAR(200)
);


INSERT INTO #chlnrowid (chlnrowid)
SELECT DISTINCT chalh.row_id
FROM TBL_BILL_RECEIPTS BILLRCPTHD WITH (NOLOCK)
INNER JOIN TBL_BILL_CHALLANS_DET BILLCPTDT WITH (NOLOCK)
    ON BILLRCPTHD.row_id = BILLCPTDT.bill_chal_det2bill_receipt
INNER JOIN tbl_challen_head chalh WITH (NOLOCK)
    ON BILLCPTDT.bill_chal2challan = chalh.row_id
LEFT JOIN #Branches brnch
    ON brnch.branch_row_id = BILLRCPTHD.bill_recfor2branch
WHERE chalh.chal_type2app_elm IN
      (
          SELECT row_id
          FROM dbo.TBL_APP_LIST_ELM WITH (NOLOCK)
          WHERE elm_ref IN ('CREDITINVOICE','CASHINVOICE')
      )
  AND BILLRCPTHD.receipt_type2app_elm = @cashrowid
  AND BILLRCPTHD.bill_type2app_elm = @rcptroid
  AND BILLRCPTHD.billdate >= @sFromDate
  AND BILLRCPTHD.billdate < DATEADD(DAY,1,@sToDate)
  AND ( @sFromBranches = '0' OR brnch.branch_row_id IS NOT NULL );



INSERT INTO #chlnrowid_sales (chlnrowid, chlndate, chlnbranch)
SELECT
    chalh.row_id,
    CAST(sh.create_dt AS DATE),
    sh.set_createdby2branch
FROM TBL_Settlement_Head sh WITH (NOLOCK)
INNER JOIN TBL_settlement_detail sdt WITH (NOLOCK)
    ON sh.row_id = sdt.set_for2st_head
INNER JOIN tbl_challen_head_sales chalh WITH (NOLOCK)
    ON sdt.challen2challen_head = chalh.row_id
inner JOIN #Branches brnch
    ON brnch.branch_row_id = sh.set_createdby2branch
WHERE chalh.chal_type2app_elm IN
      (SELECT row_id FROM TBL_APP_LIST_ELM WHERE elm_ref IN ('CREDITINVOICE','CASHINVOICE'))
  AND chalh.isFinal = 1
  AND chalh._f_obj_id = 269
  AND sdt.payment_status2app_elm = @cashrowid
  AND sh.create_dt >= @sFromDate
  AND sh.create_dt < DATEADD(DAY,1,@sToDate)
 


INSERT INTO #chlnrowid_sales (chlnrowid, chlndate, chlnbranch)
SELECT
    chalh.row_id,
    CAST(chalh.create_dt AS DATE),
    chalh.chal_createdby2branch
FROM tbl_challen_head_sales chalh WITH (NOLOCK)
inner JOIN #Branches brnch
    ON brnch.branch_row_id = chalh.chal_createdby2branch
WHERE chalh.chal_type2app_elm IN
      (SELECT row_id FROM TBL_APP_LIST_ELM WHERE elm_ref IN ('CREDITINVOICE','CASHINVOICE'))
  AND chalh.receiptmode2AppElm = @cashrowid
  AND chalh._f_obj_id NOT IN (20,269)
  AND chalh.isFinal = 1
  AND chalh.create_dt >= @sFromDate
  AND chalh.create_dt < DATEADD(DAY,1,@sToDate)



INSERT INTO #chlnrowid_sales (chlnrowid, chlndate, chlnbranch)
SELECT
    chalh.row_id,
    CAST(chalh.create_dt AS DATE),
    chalh.chal_createdby2branch
FROM tbl_challen_head_sales chalh WITH (NOLOCK)
inner JOIN #Branches brnch
    ON brnch.branch_row_id = chalh.chal_createdby2branch
WHERE chalh.chal_type2app_elm IN
      (SELECT row_id FROM TBL_APP_LIST_ELM WHERE elm_ref IN ('CREDITINVOICE','CASHINVOICE'))
  AND chalh._f_obj_id = 20
  AND chalh.isFinal = 1
  AND chalh.create_dt >= @sFromDate
  AND chalh.create_dt < DATEADD(DAY,1,@sToDate)
 




  

    INSERT INTO #FinalOutput
(
    cs_no, cs_date, cs_branch,
    bill_branch, bill_date, bill_no,
    gc_no, gc_date,
    pay_type, party_name,
    invoice_amount, deduction, tds, excess_amount
)
SELECT
    chalH.challen_id,
    ISNULL(chlndate, chalH.create_dt),
    Br.branch_name,

    BillingBr.branch_name,
    ISNULL(chlndate, chalH.create_dt),
    CASE
        WHEN ISNULL(chalH.reserv2,'0') <> '0'
             AND chalH.reserv2 <> ''
        THEN chalH.reserv2
        ELSE chalH.challen_id
    END,

    LRHD.lr_id,
    LRHD.creation_dt,

    paytype.name,
    BusCust.cust_name,

    ISNULL(lrChargReceived.RecvdAmt,0),
    ISNULL(lrDedAmt.DedAmt,0),
    ISNULL(chalH.tds,0),
    0
       
    FROM dbo.TBL_CHALLEN_HEAD_SALES chalH
    INNER JOIN
    (
        SELECT chal_for2challr_head, chal_for2chal_head
        FROM TBL_CHALLEN_CHARGES_SALES
        GROUP BY chal_for2challr_head, chal_for2chal_head
    ) LRCHLID
        ON LRCHLID.chal_for2chal_head = chalH.row_id
    LEFT JOIN
    (
        SELECT
            SUM(charges_amount) AS RecvdAmt,
            chal_for2challr_head,
            chal_for2chal_head
        FROM TBL_CHALLEN_CHARGES_SALES
        WHERE chal_chrg_bp2app_elm <> 268435654
          AND charges_amount <> 0
        GROUP BY chal_for2chal_head, chal_for2challr_head
    ) lrChargReceived
        ON lrChargReceived.chal_for2challr_head = LRCHLID.chal_for2challr_head
       AND lrChargReceived.chal_for2chal_head = chalH.row_id
    LEFT JOIN
    (
        SELECT
            SUM(charges_amount) AS DedAmt,
            chal_for2challr_head,
            chal_for2chal_head
        FROM TBL_CHALLEN_CHARGES_SALES
        WHERE chal_chrg_bp2app_elm = 268435654
          AND charges_amount <> 0
        GROUP BY chal_for2chal_head, chal_for2challr_head

        UNION ALL

        SELECT
            ISNULL(Deduction,0),
            lr2lr_head,
            challen2challen_head
        FROM TBL_settlement_detail
        WHERE ISNULL(Deduction,0) <> 0
    ) lrDedAmt
        ON lrDedAmt.chal_for2challr_head = LRCHLID.chal_for2challr_head
       AND lrDedAmt.chal_for2chal_head = chalH.row_id
    LEFT JOIN TBL_LR_HEAD LRHD
        ON LRHD.row_id = LRCHLID.chal_for2challr_head
    INNER JOIN dbo.TBL_BRANCH BillingBr
        ON BillingBr.row_id = chalH.chal_createdby2branch
    INNER JOIN #chlnrowid_sales tchln
        ON tchln.chlnrowid = chalH.row_id
    INNER JOIN dbo.TBL_BRANCH Br
        ON Br.row_id = ISNULL(chlnbranch, chal_createdby2branch)
    LEFT JOIN TBL_APP_LIST_ELM paytype
        ON paytype.row_id = lr_payment_type2app_elm
    LEFT JOIN TBL_APP_LIST_ELM invtype
        ON invtype.row_id = chalH.chal_type2app_elm
    LEFT JOIN dbo.TBL_BUS_CUST BusCust
        ON BusCust.row_id =
           CASE
               WHEN invtype.elm_ref = 'CASHINVOICE'
               THEN LRHD.lr_con2bc_cust
               ELSE chal_for2bus_cust
           END


   INSERT INTO #FinalOutput
(
    cs_no, cs_date, cs_branch,
    bill_branch, bill_date, bill_no,
    gc_no, gc_date,
    pay_type, party_name,
    invoice_amount, deduction, tds, excess_amount
)
SELECT
    CASE
        WHEN invtype.elm_ref = 'CASHINVOICE'
        THEN chalH.challen_id
        ELSE BILLRCPTHD.bill_number
    END,

    BILLRCPTHD.billdate,

    Br.branch_name,

    BillingBr.branch_name,
    chalH.create_dt,

    CASE
        WHEN ISNULL(chalH.reserv2,'0') <> '0'
             AND chalH.reserv2 <> ''
        THEN chalH.reserv2
        ELSE chalH.challen_id
    END,

    LRHD.lr_id,
    LRHD.creation_dt,

    paytype.name,
    BusCust.cust_name,

    ISNULL(lrChargReceived.RecvdAmt,0),
    ISNULL(lrDedAmt.DedAmt,0),
    ISNULL(tds,0),
    ISNULL(excess_amt,0)
FROM TBL_BILL_RECEIPTS BILLRCPTHD
INNER JOIN TBL_BILL_CHALLANS_DET BILLCPTDT
    ON BILLRCPTHD.row_id = BILLCPTDT.bill_chal_det2bill_receipt
INNER JOIN dbo.TBL_CHALLEN_HEAD chalH
    ON chalH.row_id = BILLCPTDT.bill_chal2challan
INNER JOIN
(
    SELECT DISTINCT
        lr_chrg_item2lr_head,
        lr_chrg_challan2challen
    FROM TBL_LR_CHARGES
) LRCHLID
    ON LRCHLID.lr_chrg_challan2challen = chalH.row_id
LEFT JOIN
(
    SELECT
        SUM(amount) AS RecvdAmt,
        lr_chrg_item2lr_head,
        lr_chrg_challan2challen
    FROM TBL_LR_CHARGES
    WHERE lr_chrg_bp2app_elm <> 268435654
      AND amount <> 0
    GROUP BY lr_chrg_challan2challen, lr_chrg_item2lr_head
) lrChargReceived
    ON lrChargReceived.lr_chrg_item2lr_head = LRCHLID.lr_chrg_item2lr_head
   AND lrChargReceived.lr_chrg_challan2challen = chalH.row_id
LEFT JOIN
(
    SELECT
        SUM(amount) AS DedAmt,
        lr_chrg_item2lr_head,
        lr_chrg_challan2challen
    FROM TBL_LR_CHARGES
    WHERE lr_chrg_bp2app_elm = 268435654
      AND amount <> 0
    GROUP BY lr_chrg_challan2challen, lr_chrg_item2lr_head
) lrDedAmt
    ON lrDedAmt.lr_chrg_item2lr_head = LRCHLID.lr_chrg_item2lr_head
   AND lrDedAmt.lr_chrg_challan2challen = chalH.row_id
LEFT JOIN TBL_LR_HEAD LRHD
    ON LRHD.row_id = LRCHLID.lr_chrg_item2lr_head
INNER JOIN dbo.TBL_BRANCH Br
    ON Br.row_id = BILLRCPTHD.bill_recfor2branch
INNER JOIN dbo.TBL_BRANCH BillingBr
    ON BillingBr.row_id = chalH.chal_createdby2branch
INNER JOIN #chlnrowid tchln
    ON tchln.chlnrowid = chalH.row_id
LEFT JOIN TBL_APP_LIST_ELM paytype
    ON paytype.row_id = lr_payment_type2app_elm
LEFT JOIN TBL_APP_LIST_ELM invtype
    ON invtype.row_id = chalH.chal_type2app_elm
LEFT JOIN dbo.TBL_BUS_CUST BusCust
    ON BusCust.row_id =
       CASE
           WHEN invtype.elm_ref = 'CASHINVOICE'
           THEN LRHD.lr_con2bc_cust
           ELSE BILLRCPTHD.bill_for2bus_cust
       END;



UPDATE #FinalOutput
SET received_amount = invoice_amount - deduction - tds + excess_amount;
SELECT *  
FROM  (
    -- Original rows
    SELECT 
        cs_no,
        CONVERT(VARCHAR(10), cs_date, 120) AS cs_date,
        cs_branch,

        bill_no,
        CONVERT(VARCHAR(10), bill_date, 120) AS bill_date,
        bill_branch,

        gc_no,
        CONVERT(VARCHAR(10), gc_date, 120) AS gc_date,
        pay_type,
        party_name,
        received_amount,
        tds,
        deduction,
        excess_amount,
        invoice_amount,
        0 AS sort_order,
        bill_no AS bill_sort -- for ordering totals per bill
    FROM #FinalOutput

    UNION ALL

    -- Total per bill
    SELECT 
        '', '', '', '', '', '', '', '', '',
        'Bill Total' AS party_name,
        SUM(received_amount),
        SUM(tds),
        SUM(deduction),
        SUM(excess_amount),
        SUM(invoice_amount),
        1 AS sort_order,
        bill_no AS bill_sort
    FROM #FinalOutput
    GROUP BY bill_no
) X
ORDER BY bill_sort, sort_order, cs_no

END
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_dcs_register_detail_grid') is not null drop function dbo.[lgt_sp_dcs_register_detail_grid];
go

  
CREATE PROCEDURE lgt_sp_dcs_register_detail_grid    
(    
    @sFromDate     DATE,  
    @sToDate       DATE,   
    @sFromBranches VARCHAR(MAX),    
    @sUseAllData   VARCHAR(1) = '0'    
)    
AS    
BEGIN    
    SET NOCOUNT ON;    
  
    --declare @nDebitRowId int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');  
 --declare @nCreditRowId int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');  
  
  declare @nDebitRowId int = ( SELECT TOP 1 row_id   FROM TBL_APP_LIST_ELM   WHERE elm_ref = 'debit');  
 declare @nCreditRowId int = ( SELECT TOP 1 row_id   FROM TBL_APP_LIST_ELM   WHERE elm_ref = 'Credit');    
   
    CREATE TABLE #Branches    
    (    
        branch_row_id INT PRIMARY KEY    
    );    
  
 CREATE TABLE #LedgerOpening  
(  
    ledger_row_id INT PRIMARY KEY,  
    opening_amt   DECIMAL(18,2),  
 branch nvarchar(400)  
);  
  
  
  
    INSERT INTO #Branches    
    SELECT CAST(value AS INT)    
    FROM STRING_SPLIT(@sFromBranches, ',');    
 DECLARE @opening float=0,@OpeningDebit float =0,@OpeningCredit float=0  
  
 CREATE TABLE #PeriodLedgers  
(  
    ledger_row_id INT PRIMARY KEY  
);  
  
INSERT INTO #PeriodLedgers (ledger_row_id)  
SELECT DISTINCT l.voucherdetail2ledgers  
FROM TBL_VOUCHER_DETAIL l  
JOIN TBL_VMASTER v   
    ON v.row_id = l.voucherdetail2vmaster  
JOIN tbl_branch br   
    ON br.branches2ledgers = l.voucherdetail2ledgers  
JOIN #Branches b   
    ON b.branch_row_id = br.row_id  
WHERE CAST(v.vch_date AS DATE)   
      BETWEEN @sFromDate AND @sToDate;  
  
  
 INSERT INTO #LedgerOpening (ledger_row_id, opening_amt)  
   
SELECT distinct  
    l.row_id,  
    ROUND(  
        ISNULL(l.sub_openbal,0)  
      + ISNULL(od.debit,0)  
      - ISNULL(oc.credit,0)  
    ,2) AS opening_amt  
FROM #PeriodLedgers pl  
JOIN TBL_LEDGERS l   
    ON l.row_id = pl.ledger_row_id  
JOIN tbl_branch br   
    ON br.branches2ledgers = l.row_id  
JOIN #Branches b   
    ON b.branch_row_id = br.row_id  
  
LEFT JOIN (  
    SELECT  
        l.voucherdetail2ledgers,  
        SUM(l.amount) AS debit  
    FROM TBL_VOUCHER_DETAIL l  
    JOIN TBL_VMASTER v   
        ON v.row_id = l.voucherdetail2vmaster  
    WHERE v.vch_date < @sFromDate  
      AND l.vch_amt_type2app_elm = @nDebitRowId  
    GROUP BY l.voucherdetail2ledgers  
) od   
    ON od.voucherdetail2ledgers = l.row_id  
  
LEFT JOIN (  
    SELECT  
        l.voucherdetail2ledgers,  
        SUM(l.amount) AS credit  
    FROM TBL_VOUCHER_DETAIL l  
    JOIN TBL_VMASTER v   
        ON v.row_id = l.voucherdetail2vmaster  
    WHERE v.vch_date < @sFromDate  
      AND l.vch_amt_type2app_elm = @nCreditRowId  
    GROUP BY l.voucherdetail2ledgers  
) oc   
    ON oc.voucherdetail2ledgers = l.row_id;  
  
  
   
SELECT  
    @opening = ISNULL(SUM(ISNULL(l.sub_openbal, 0)), 0)  
FROM TBL_LEDGERS l  
INNER JOIN tbl_branch br ON br.branches2ledgers = l.row_id  
INNER JOIN #Branches b ON b.branch_row_id = br.row_id;  
  
  
  
  
  
    CREATE TABLE #DCSRegister  
    (  
        vch_date        DATE,  
        vch_no           nVARCHAR(max),  
        vch_type        nVARCHAR(max),  
        remarks          nVARCHAR(max),  
        branch           nVARCHAR(max),  
        ledger_row_id   INT,  
        voucher_row_id  INT,  
        vch_amt_type_id INT,  
        amount          DECIMAL(18,2),  
        particulars     nVARCHAR(max),  
        debit           DECIMAL(18,2),  
        credit          DECIMAL(18,2),  
        closing          nVARCHAR(max),  
        infavour        nVARCHAR(max)  
    );  
  
    INSERT INTO #DCSRegister  
    (  
        vch_date,  
        vch_no,  
        vch_type,  
        remarks,  
        branch,  
        ledger_row_id,  
        voucher_row_id,  
        vch_amt_type_id,  
        amount,  
        infavour,  
        debit,  
        credit,  
        closing  
    )  
    SELECT  
        v.vch_date,  
        v.series_id,  
        vt.vt_name,  
        v.vch_remarks,  
        br.branch_name,  
        l.voucherdetail2ledgers,  
        l.voucherdetail2vmaster,  
        l.vch_amt_type2app_elm,  
        l.amount,  
        ISNULL(v.infavour,''),  
        0,  
        0,  
        0  
    FROM dbo.TBL_VOUCHER_DETAIL l  
    JOIN dbo.TBL_VMASTER v  
        ON l.voucherdetail2vmaster = v.row_id  
    JOIN dbo.TBL_LEDGERS led  
        ON l.voucherdetail2ledgers = led.row_id  
    JOIN dbo.TBL_VOUCHERTYPE vt  
        ON v.vmaster2vouchertype = vt.row_id  
    JOIN dbo.TBL_BRANCH br  
        ON led.row_id = br.branches2ledgers  
    JOIN #Branches b  
        ON b.branch_row_id = br.row_id  
    WHERE CAST(v.vch_date AS DATE) BETWEEN @sFromDate AND @sToDate;  
  
    
    UPDATE d  
    SET  
        d.debit  = CASE WHEN d.vch_amt_type_id = @nDebitRowId  THEN d.amount ELSE 0 END,  
        d.credit = CASE WHEN d.vch_amt_type_id = @nCreditRowId THEN d.amount ELSE 0 END  
    FROM #DCSRegister d  
     
  
   
    UPDATE d  
    SET d.particulars = led2.sub_name  
    FROM #DCSRegister d  
    JOIN dbo.TBL_VOUCHER_DETAIL d2  
        ON d2.voucherdetail2vmaster = d.voucher_row_id  
       AND d2.voucherdetail2ledgers <> d.ledger_row_id  
       AND d2.vch_amt_type2app_elm <> d.vch_amt_type_id  
    JOIN dbo.TBL_LEDGERS led2  
        ON led2.row_id = d2.voucherdetail2ledgers;  
  
    
  
 ;WITH cte_running AS  
(  
    SELECT  
        d.voucher_row_id,  
        d.ledger_row_id,  
        d.vch_date,  
  
        o.opening_amt +  
        SUM(d.debit - d.credit) OVER  
        (  
            PARTITION BY d.ledger_row_id  
            ORDER BY d.vch_date, d.voucher_row_id  
            ROWS UNBOUNDED PRECEDING  
        ) AS run_balance  
    FROM #DCSRegister d  
    JOIN #LedgerOpening o  
        ON o.ledger_row_id = d.ledger_row_id  
)  
UPDATE d  
SET d.closing =  
    CASE  
        WHEN r.run_balance >= 0  
            THEN FORMAT(r.run_balance, 'N2') + ' Dr.'  
        ELSE FORMAT(ABS(r.run_balance), 'N2') + ' Cr.'  
    END  
FROM #DCSRegister d  
JOIN cte_running r  
    ON r.voucher_row_id = d.voucher_row_id  
   AND r.ledger_row_id  = d.ledger_row_id;  
  
       
update  o  
set o.branch=d.branch  
FROM #DCSRegister d    
    JOIN #LedgerOpening o    
        ON o.ledger_row_id = d.ledger_row_id   
  
SELECT *  
FROM  
(  
    -- Opening row per ledger  
    SELECT  
        o.ledger_row_id,  
        0 AS sort_order,     
        '' AS vch_date,  
        '' AS vch_no,  
        '' AS vch_type,  
        '' AS remarks,  
        o.branch AS branch,  
        CASE WHEN o.opening_amt > 0 THEN o.opening_amt ELSE 0 END AS debit,  
        CASE WHEN o.opening_amt < 0 THEN ABS(o.opening_amt) ELSE 0 END AS credit,  
       '' AS closing,  
        'Opening Balance' AS particulars  
    FROM #LedgerOpening o  
  
    UNION ALL  
  
    -- Detail rows  
    SELECT  
        d.ledger_row_id,  
        1 AS sort_order,     
         CONVERT(VARCHAR(10), d.vch_date, 120)  as  vch_date,  
        d.vch_no,  
        d.vch_type,  
        d.remarks,  
        d.branch,  
        d.debit,  
        d.credit,  
        d.closing,  
        d.particulars  
    FROM #DCSRegister d  
    WHERE d.debit <> 0 OR d.credit <> 0  
) X  
ORDER BY  
    ledger_row_id,  
    sort_order,  
    vch_date,  
    vch_no;  
  
  
  
END
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_dcs_register_summary_grid') is not null drop function dbo.[lgt_sp_dcs_register_summary_grid];
go

CREATE PROCEDURE lgt_sp_dcs_register_summary_grid  
(  
    @sFromDate     DATE,
    @sToDate       DATE, 
    @sFromBranches VARCHAR(MAX),  
    @sUseAllData   VARCHAR(1) = '0'  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  

    DECLARE @nDebitRowId  INT = (SELECT TOP 1 row_id FROM TBL_APP_LIST_ELM WHERE LOWER(elm_ref)='debit');
    DECLARE @nCreditRowId INT = (SELECT TOP 1 row_id FROM TBL_APP_LIST_ELM WHERE LOWER(elm_ref)='credit');

    CREATE TABLE #Branches (branch_row_id INT PRIMARY KEY);

    INSERT INTO #Branches
    SELECT CAST(value AS INT)
    FROM STRING_SPLIT(@sFromBranches, ',');

    CREATE TABLE #Summary
    (
        ledger_row_id INT PRIMARY KEY,
        ledger_name   VARCHAR(200),
        opening_amt   DECIMAL(18,2) DEFAULT 0,
        debit         DECIMAL(18,2) DEFAULT 0,
        credit        DECIMAL(18,2) DEFAULT 0,
        closing_amt   DECIMAL(18,2) DEFAULT 0
    );

   
    INSERT INTO #Summary (ledger_row_id, ledger_name)
    SELECT DISTINCT
        l.row_id,
        l.sub_name
    FROM TBL_LEDGERS l
    JOIN tbl_branch br ON br.branches2ledgers = l.row_id
    JOIN #Branches b ON b.branch_row_id = br.row_id;

   
    UPDATE s
    SET s.opening_amt = ROUND(
            ISNULL(led.sub_openbal,0)
          + ISNULL(od.debit,0)
          - ISNULL(oc.credit,0),2)
    FROM #Summary s
    JOIN TBL_LEDGERS led ON led.row_id = s.ledger_row_id
    LEFT JOIN (
        SELECT l.voucherdetail2ledgers, SUM(l.amount) debit
        FROM TBL_VOUCHER_DETAIL l
        JOIN TBL_VMASTER v ON v.row_id = l.voucherdetail2vmaster
        WHERE v.vch_date < @sFromDate
          AND l.vch_amt_type2app_elm = @nDebitRowId
        GROUP BY l.voucherdetail2ledgers
    ) od ON od.voucherdetail2ledgers = s.ledger_row_id
    LEFT JOIN (
        SELECT l.voucherdetail2ledgers, SUM(l.amount) credit
        FROM TBL_VOUCHER_DETAIL l
        JOIN TBL_VMASTER v ON v.row_id = l.voucherdetail2vmaster
        WHERE v.vch_date < @sFromDate
          AND l.vch_amt_type2app_elm = @nCreditRowId
        GROUP BY l.voucherdetail2ledgers
    ) oc ON oc.voucherdetail2ledgers = s.ledger_row_id;

  
    UPDATE s
    SET
        s.debit  = ISNULL(d.debit,0),
        s.credit = ISNULL(c.credit,0)
    FROM #Summary s
    LEFT JOIN (
        SELECT l.voucherdetail2ledgers, SUM(l.amount) debit
        FROM TBL_VOUCHER_DETAIL l
        JOIN TBL_VMASTER v ON v.row_id = l.voucherdetail2vmaster
       WHERE v.vch_date >= @sFromDate
  AND v.vch_date < DATEADD(DAY, 1, @sToDate)
          AND l.vch_amt_type2app_elm = @nDebitRowId
        GROUP BY l.voucherdetail2ledgers
    ) d ON d.voucherdetail2ledgers = s.ledger_row_id
    LEFT JOIN (
        SELECT l.voucherdetail2ledgers, SUM(l.amount) credit
        FROM TBL_VOUCHER_DETAIL l
        JOIN TBL_VMASTER v ON v.row_id = l.voucherdetail2vmaster
        WHERE v.vch_date >= @sFromDate
  AND v.vch_date < DATEADD(DAY, 1, @sToDate)
          AND l.vch_amt_type2app_elm = @nCreditRowId
        GROUP BY l.voucherdetail2ledgers
    ) c ON c.voucherdetail2ledgers = s.ledger_row_id;

    UPDATE #Summary
    SET closing_amt = ROUND(opening_amt + debit - credit,2);


    SELECT
    ledger_name AS ledger,

  
    CASE 
        WHEN opening_amt > 0 THEN opening_amt 
        ELSE 0 
    END AS opening_debit,

    CASE 
        WHEN opening_amt < 0 THEN ABS(opening_amt) 
        ELSE 0 
    END AS opening_credit,

    
    debit  AS transaction_debit,
    credit AS transaction_credit,

    CASE 
        WHEN closing_amt > 0 THEN closing_amt 
        ELSE 0 
    END AS closing_debit,

    CASE 
        WHEN closing_amt < 0 THEN ABS(closing_amt) 
        ELSE 0 
    END AS closing_credit

FROM #Summary
	where opening_amt <>0 or closing_amt<> 0
    ORDER BY ledger_name;

END
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_drs_register_detail_grid') is not null drop function dbo.[lgt_sp_drs_register_detail_grid];
go

CREATE PROCEDURE lgt_sp_drs_register_detail_grid  
(  
    @sFromDate     DATE,
    @sToDate       DATE, 
    @sFromBranches VARCHAR(MAX),  
    @sUseAllData   VARCHAR(1) = '0'  
)  
AS  
BEGIN
    SET NOCOUNT ON;


    CREATE TABLE #branch (
        branch_row_id INT PRIMARY KEY
    );

    INSERT INTO #branch
    SELECT CAST([val] AS INT)
    FROM dbo.fn_String_To_Table(@sFromBranches, ',', 1);

  
    CREATE TABLE #ts_ids (
        ts_head_id INT PRIMARY KEY
    );

    INSERT INTO #ts_ids (ts_head_id)
    SELECT DISTINCT td.row_id
    FROM dbo.TBL_TEMPOSHEET_HEAD th
	INNER JOIN dbo.TBL_TEMPOSHEET_DET td
        ON th.row_id = td.ts_det2ts_head

inner join #branch b on b.branch_row_id=th.ts_from2branch
    WHERE th.tdate >= @sFromDate
      AND th.tdate < DATEADD(DAY,1,@sToDate)
     

  
    CREATE TABLE #final (
        ts_head_id INT PRIMARY KEY,
        ts_no VARCHAR(50),
        ts_date DATE,
        branch VARCHAR(100),
		driver_name VARCHAR(100) , 
		user_name VARCHAR(100) ,      
        vehicle_no VARCHAR(50) ,
        vehicle_vendor VARCHAR(200) ,
		vehicle_type VARCHAR(200) ,
		vehicle_capacity DECIMAL(18,2) default 0,      

        gc_no VARCHAR(100) ,
		gc_date Date,
		consignor VARCHAR(500) ,
		consignee VARCHAR(500) ,
		from_branch VARCHAR(500) ,
		to_branch VARCHAR(500) ,
        gc_total DECIMAL(18,3) default 0,
		total_wt DECIMAL(18,3) default 0,
		total_qty int default 0,
		pay_type VARCHAR(500) ,
        
    );

   
    INSERT INTO #final (
        ts_head_id, ts_no, ts_date, branch,
        user_name,driver_name,vehicle_type,vehicle_capacity ,
        vehicle_no, vehicle_vendor
    )
    SELECT distinct
        td.row_id,
        th.temposheet_no,
        th.tdate,
        br.branch_name,
        u.login_id,
        th.drivername,
		vt.type_id,
		vt.carry_capacity,
        vm.rto_no,
        ven.cust_name
    FROM #ts_ids ids
    
    INNER JOIN dbo.TBL_TEMPOSHEET_DET td
        ON td.row_id = ids.ts_head_id
		INNER JOIN dbo.TBL_TEMPOSHEET_HEAD th
        ON th.row_id = td.ts_det2ts_head
    LEFT JOIN dbo.TBL_BRANCH br
        ON br.row_id = th.ts_from2branch
    LEFT JOIN dbo.TBL_USER u
        ON u.row_id = th.ts_create2user
		
    LEFT JOIN dbo.TBL_VEHICLE_MASTER vm
        ON vm.row_id = th.ts_vehicle2vehicle
LEFT JOIN dbo.TBL_VEHICLE_TYPE vt
        ON vm.vehicle2vehicle_type = vt.row_id
		
    LEFT JOIN dbo.TBL_BUS_CUST ven
        ON ven.row_id = vm.veh_vendor2account
    ;

    CREATE NONCLUSTERED INDEX IX_final_ts_head
        ON #final (ts_head_id);

  
    UPDATE f
    SET
        f.gc_no = lr.lr_id,
        f.gc_date = lr.creation_dt,
		f.gc_total=lr.grand_total,
		f.total_qty=lr.lr_total_qty,
		f.total_wt=lr.lr_total_weight,
		f.pay_type=pay.name,
		f.consignor=cor.cust_name,
		f.consignee=con.cust_name,
		f.from_branch=fbr.branch_name,
		f.to_branch=tbr.branch_name

		
    FROM #final f
    INNER JOIN  dbo.TBL_TEMPOSHEET_DET td on  td.row_id = f.ts_head_id
        INNER JOIN #ts_ids ids
            ON ids.ts_head_id = td.row_id
        LEFT JOIN dbo.TBL_LR_HEAD lr
            ON lr.row_id = td.ts_det2lr_head
			left join tbl_app_list_elm pay on pay.row_id=lr.lr_payment_type2app_elm
			left join tbl_bus_cust con on con.row_id=lr.lr_con2bc_cust
			left join tbl_bus_cust cor on cor.row_id=lr.lr_cor2bc_cust
			left join tbl_branch fbr on fbr.row_id=lr.lr_frm2branch
			left join tbl_branch tbr on tbr.row_id=lr.lr_to2branch

        
 
    

    
    SELECT 
	 
        ts_no ,
        CONVERT(VARCHAR(10), ts_date, 120)  as  ts_date ,
        branch,
		isnull(driver_name ,'') as driver_name , 
		isnull(user_name,'') as user_name  ,      
        vehicle_no  ,
        vehicle_vendor  ,
		vehicle_type  ,
		vehicle_capacity ,      

        gc_no  ,
		CONVERT(VARCHAR(10), gc_date, 120)  as  gc_date ,
		consignor  ,
		consignee  ,
		from_branch  ,
		to_branch  ,
        gc_total ,
		total_wt ,
		total_qty ,
		pay_type
    FROM #final
    ORDER BY ts_no

END
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_drs_register_summary_grid') is not null drop function dbo.[lgt_sp_drs_register_summary_grid];
go

CREATE PROCEDURE lgt_sp_drs_register_summary_grid  
(  
    @sFromDate     DATE,
    @sToDate       DATE, 
    @sFromBranches VARCHAR(MAX),  
    @sUseAllData   VARCHAR(1) = '0'  
)  
AS  
BEGIN
    SET NOCOUNT ON;


    CREATE TABLE #branch (
        branch_row_id INT PRIMARY KEY
    );

    INSERT INTO #branch
    SELECT CAST([val] AS INT)
    FROM dbo.fn_String_To_Table(@sFromBranches, ',', 1);

  
    CREATE TABLE #ts_ids (
        ts_head_id INT PRIMARY KEY
    );

    INSERT INTO #ts_ids (ts_head_id)
    SELECT DISTINCT th.row_id
    FROM dbo.TBL_TEMPOSHEET_HEAD th
	inner join #branch b on b.branch_row_id=th.ts_from2branch
    WHERE th.tdate >= @sFromDate
      AND th.tdate < DATEADD(DAY,1,@sToDate)
     

  
    CREATE TABLE #final (
        ts_head_id INT PRIMARY KEY,
        ts_no VARCHAR(50),
        ts_date DATE,
        branch VARCHAR(100),

        gc_count INT default 0,
        gc_total_wt DECIMAL(18,3) default 0,

        user_name VARCHAR(100) ,
        ts_settlement_no VARCHAR(50) ,
        remarks VARCHAR(500)  ,
        vehicle_no VARCHAR(50) ,
        vehicle_vendor VARCHAR(200) ,

        ts_freight DECIMAL(18,2) default 0,
        ts_advance DECIMAL(18,2) default 0,
        ts_balance DECIMAL(18,2) default 0,
        ts_total DECIMAL(18,2) default 0
    );

   
    INSERT INTO #final (
        ts_head_id, ts_no, ts_date, branch,
        user_name, ts_settlement_no, remarks,
        vehicle_no, vehicle_vendor
    )
    SELECT distinct
        th.row_id,
        th.temposheet_no,
        th.tdate,
        br.branch_name,
        u.login_id,
        ts.ts_set_no,
        th.remarks,
        vm.rto_no,
        ven.cust_name
    FROM #ts_ids ids
    INNER JOIN dbo.TBL_TEMPOSHEET_HEAD th
        ON th.row_id = ids.ts_head_id
    INNER JOIN dbo.TBL_TEMPOSHEET_DET td
        ON th.row_id = td.ts_det2ts_head
    LEFT JOIN dbo.TBL_BRANCH br
        ON br.row_id = th.ts_from2branch
    LEFT JOIN dbo.TBL_USER u
        ON u.row_id = th.ts_create2user
    LEFT JOIN dbo.TBL_VEHICLE_MASTER vm
        ON vm.row_id = th.ts_vehicle2vehicle
    LEFT JOIN dbo.TBL_BUS_CUST ven
        ON ven.row_id = vm.veh_vendor2account
    LEFT JOIN dbo.TBL_TS_SETTLEMENT_DET tsd
        ON tsd.ts_set_det2ts_head = th.row_id
    LEFT JOIN dbo.TBL_TS_SETTLEMENT ts
        ON ts.row_id = tsd.ts_set_det2ts_set;

    CREATE NONCLUSTERED INDEX IX_final_ts_head
        ON #final (ts_head_id);

  
    UPDATE f
    SET
        f.gc_count = x.gc_count,
        f.gc_total_wt = x.gc_total_wt
    FROM #final f
    INNER JOIN (
        SELECT
            td.ts_det2ts_head AS ts_head_id,
            COUNT(lr.lr_id) AS gc_count,
            SUM(ISNULL(lr.lr_total_weight,0)) AS gc_total_wt
        FROM dbo.TBL_TEMPOSHEET_DET td
        INNER JOIN #ts_ids ids
            ON ids.ts_head_id = td.ts_det2ts_head
        LEFT JOIN dbo.TBL_LR_HEAD lr
            ON lr.row_id = td.ts_det2lr_head
        GROUP BY td.ts_det2ts_head
    ) x ON x.ts_head_id = f.ts_head_id;

 
    UPDATE f
    SET
        f.ts_freight = c.freight,
        f.ts_advance = c.advance,
        f.ts_balance = c.balance
    FROM #final f
    INNER JOIN (
        SELECT
            pc.ts_purchase_chrg2ts_head,
            SUM(CASE WHEN ch.title = 'Freight' THEN pc.amount ELSE 0 END) AS freight,
            SUM(CASE WHEN ch.title = 'Advance' THEN pc.amount ELSE 0 END) AS advance,
            SUM(CASE WHEN ch.title = 'Balance' THEN pc.amount ELSE 0 END) AS balance
        FROM dbo.TBL_TS_PURCHASE_CHARGES pc
        INNER JOIN #ts_ids ids
            ON ids.ts_head_id = pc.ts_purchase_chrg2ts_head
        INNER JOIN dbo.TBL_CHRG_HEAD ch
            ON ch.row_id = pc.ts_purchase_chrg2chrg_head
        WHERE pc.amount <> 0
        GROUP BY pc.ts_purchase_chrg2ts_head
    ) c ON c.ts_purchase_chrg2ts_head = f.ts_head_id;

  
    UPDATE f
    SET f.ts_total = g.gcamt
    FROM #final f
    INNER JOIN (
        SELECT
            td.ts_det2ts_head AS ts_head_id,
            SUM(lc.amount) AS gcamt
        FROM dbo.TBL_TEMPOSHEET_DET td
        INNER JOIN #ts_ids ids
            ON ids.ts_head_id = td.ts_det2ts_head
        INNER JOIN dbo.TBL_LR_CHARGES lc
            ON lc.lr_chrg_item2lr_head = td.ts_det2lr_head
        WHERE lc.amount <> 0
          AND lc.lr_chrg_bp2app_elm <> '268435654'
        GROUP BY td.ts_det2ts_head
    ) g ON g.ts_head_id = f.ts_head_id;

    
    SELECT 
	   ts_no ,
        CONVERT(VARCHAR(10), ts_date, 120)  as ts_date ,
        branch ,

        gc_count ,
        gc_total_wt ,

        user_name  ,
        isnull(ts_settlement_no,'') as ts_settlement_no  ,
        isnull(remarks,'')  as remarks  ,
        vehicle_no  ,
        vehicle_vendor  ,

        ts_freight ,
        ts_advance ,
        ts_balance ,
        ts_total 
    FROM #final
    ORDER BY ts_no

END
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_gdm_register_detail') is not null drop function dbo.[lgt_sp_gdm_register_detail];
go

create procedure lgt_sp_gdm_register_detail(
	@sFromDate varchar(10), 
	@sToDate varchar(10),
	@sUseAllData varchar(1),	
	@sFromBranches varchar(max), 
	@sToBranches varchar(max),
	@sVendorRowIds varchar(8000),
	@sVehicleRowIds varchar(8000),
	@sLoaderRowIds varchar(8000)	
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
		0.0 as lhs_freight, 0.0 as lhs_advance, 0.0 as lhs_balance, '' as lhs_to_branch_name, '' as lhs_no				
	from tbl_gdm_head gdm_head
		inner join tbl_vehicle_master vehicle on gdm_head.gdm_vehicle2vehicle = vehicle.row_id
		inner join tbl_branch from_branch on gdm_head.gdm_from_br2branch = from_branch.row_id
		inner join tbl_branch to_branch on gdm_head.gdm_to_br2branch = to_branch.row_id
		inner join tbl_bus_acc bus_acc on gdm_head.gdm_created2bus_acc = bus_acc.row_id
		--inner join tbl_app_list_elm app_list_elm on gdm_head.gdm_vm_type2app_elm = app_list_elm.row_id
		inner join @aFromBranches b on gdm_head.gdm_from_br2branch = b.branch_row_id
		inner join @aToBranches c on gdm_head.gdm_to_br2branch = c.branch_row_id
	where gdm_head.create_date between @sFromDate and @sToDate;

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
	set lhs_no = lhs_data.lhs_no, lhs_to_branch_name = lhs_data.lhs_branch_name
	from @aGdmDetailsReport gdm_report_data
		inner join (
				select lhs_dtl.lhs_gdm2gdm_head as gdm_row_id, 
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
		lhs_freight as LhsFreight,	lhs_advance as LhsAdvance,	lhs_balance as LhsBalance,	lhs_to_branch_name as LhsToBranch, lhs_no as LhsNo
	from @aGdmDetailsReport
	order by create_date; 

end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_gdm_register_summary') is not null drop function dbo.[lgt_sp_gdm_register_summary];
go

create procedure lgt_sp_gdm_register_summary(
	@sFromDate varchar(10), 
	@sToDate varchar(10),
	@sUseAllData varchar(1),	
	@sFromBranches varchar(max), 
	@sToBranches varchar(max),
	@sVendorRowIds varchar(8000),
	@sVehicleRowIds varchar(8000),
	@sLoaderRowIds varchar(8000)	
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

	-- GDM No	GDM Date	Entry Time	Veh no	Veh Type	Vehicle Nature	from Branch	To branch	Vendor	Loader Name	Supervisor	Cons. EWay Bill No
	
	declare @aGdmSummaryReport table (
		gdm_row_id int primary key,
		gdm_id varchar(50),
		create_date varchar(10),
		entry_date varchar(10),
		from_branch_row_id int,
		from_branch_name varchar(100),
		to_branch_row_id int,
		to_branch_name varchar(100),		
		rto_no varchar(30),
		vehicle_type_id varchar(50),
		vehicle_nature varchar(80),
		vehicle_vendor varchar(400),
		loader_name varchar(200),
		supervisor_name varchar(400),
		consolidated_eway_bill_nos varchar(500)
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
	
	insert into @aGdmSummaryReport
	select
		gdm_head.row_id as gdm_row_id, gdm_head.gdm_id, 
		isnull(format(gdm_head.create_date, @sRwfDateFormat),'') as create_date,
		isnull(format(gdm_head.entry_date, @sRwfDateFormat),'') as entry_date,
		from_branch.row_id as from_branch_row_id, from_branch.branch_name as from_branch_name,
		to_branch.row_id as to_branch_row_id, to_branch.branch_name as to_branch_name,
		vehicle.rto_no, veh_type.type_id as vehicle_type_id, veh_nature.elm_ref as vehicle_nature, 
		veh_vendor.cust_name as vehicle_vendor,
		concat(contact.salutation, ' ', contact.fname, ' ', contact.lname) as loader_name,
		isnull(gdm_loader.cust_name,'') as supervisor_name,
		isnull(gdm_head.ConsolidateEwayBills,'') as consolidated_eway_bill_nos
	from tbl_gdm_head gdm_head
		inner join tbl_branch from_branch on gdm_head.gdm_from_br2branch = from_branch.row_id
		inner join tbl_branch to_branch on gdm_head.gdm_to_br2branch = to_branch.row_id
		inner join tbl_vehicle_master vehicle on gdm_head.gdm_vehicle2vehicle = vehicle.row_id
		inner join tbl_vehicle_type veh_type on gdm_head.gdm_vehicletype2vehicle_type = veh_type.row_id
		inner join tbl_app_list_elm veh_nature on gdm_head.gdm_veh_own2app_elm = veh_nature.row_id
		inner join tbl_bus_cust veh_vendor on gdm_head.gdm_veh2bus_cust = veh_vendor.row_id
		left outer join tbl_contact contact on gdm_head.loader2contact = contact.row_id
		left outer join tbl_bus_cust gdm_loader on gdm_head.gdm_loader2bus_cust = gdm_loader.row_id
	where gdm_head.create_date between @sFromDate and @sToDate;

	select * 	
	from @aGdmSummaryReport
	order by create_date; 
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_gdm_summary_grid') is not null drop function dbo.[lgt_sp_gdm_summary_grid];
go

create procedure lgt_sp_gdm_summary_grid(
	@sFromDate varchar(10), 
	@sToDate varchar(10),
	@sUseAllData varchar(1),	
	@sFromBranches varchar(max), 
	@sToBranches varchar(max) 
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
	
	declare @aGdmSummaryReport table (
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
		lhs_no varchar(30)
	);
	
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
	
	insert into @aGdmSummaryReport
	select gdm_head.row_id as gdm_row_id, gdm_head.gdm_id, gdm_head.create_date, gdm_head.gdm_weight,
		vehicle.rto_no,
		from_branch.row_id as from_branch_row_id, from_branch.branch_name as from_branch_name,
		to_branch.row_id as to_branch_row_id, to_branch.branch_name as to_branch_name,
		bus_acc.row_id as account_row_id, bus_acc.name as account_name, 'vm_type' as vm_type,
		0.0 as gdm_quantity, 0 as gc_count, 0.0 as to_pay_amount, 0.0 as paid_amount, 0.0 as	tbb_amount, 0.0 as total_amount,
		0.0 as lhs_freight, 0.0 as lhs_advance, 0.0 as lhs_balance, '' as lhs_to_branch_name, '' as lhs_no				
	from tbl_gdm_head gdm_head
		inner join tbl_vehicle_master vehicle on gdm_head.gdm_vehicle2vehicle = vehicle.row_id
		inner join tbl_branch from_branch on gdm_head.gdm_from_br2branch = from_branch.row_id
		inner join tbl_branch to_branch on gdm_head.gdm_to_br2branch = to_branch.row_id
		inner join tbl_bus_acc bus_acc on gdm_head.gdm_created2bus_acc = bus_acc.row_id
		--inner join tbl_app_list_elm app_list_elm on gdm_head.gdm_vm_type2app_elm = app_list_elm.row_id
		inner join @aFromBranches b on gdm_head.gdm_from_br2branch = b.branch_row_id
		inner join @aToBranches c on gdm_head.gdm_to_br2branch = c.branch_row_id
	where gdm_head.create_date between @sFromDate and @sToDate;

	print 'Gdm Summary Report 01 ' + cast(@@rowcount as varchar);

	update @aGdmSummaryReport
	set gdm_weight = lr_data.gdm_charged_weight, 
		gc_count = gdm_gc_count.gc_count
	from @aGdmSummaryReport gdm_report_data
		inner join (
				select gdm_dtl.gdm_det2gdm_head as gdm_head_row_id, sum(lr_dtl.item_charged_wt) as gdm_charged_weight
				from tbl_gdm_details gdm_dtl, tbl_lr_details lr_dtl 
				where gdm_dtl.gdm_ref2lr_details = lr_dtl.row_id
				group by gdm_dtl.gdm_det2gdm_head
			) lr_data on gdm_report_data.gdm_row_id = lr_data.gdm_head_row_id
		inner join (
				select gdm_det2gdm_head as gdm_row_id, count(lr_dispatched2lr_head) as gc_count from tbl_gdm_details group by gdm_det2gdm_head
			) gdm_gc_count on gdm_report_data.gdm_row_id = gdm_gc_count.gdm_row_id;

	update @aGdmSummaryReport
	set to_pay_amount = subqry.ToPayAmount, paid_amount = subqry.PaidAmount, tbb_amount = subqry.TbbAmount,
		total_amount = subqry.ToPayAmount + subqry.PaidAmount + subqry.TbbAmount	
	from @aGdmSummaryReport gdm_report_data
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
	update @aGdmSummaryReport
	set lhs_freight = subqry.frt_amount, lhs_advance = subqry.adv_amount, lhs_balance = subqry.bal_amount
	from @aGdmSummaryReport gdm_report_data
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
	update @aGdmSummaryReport
	set lhs_no = lhs_data.lhs_no, lhs_to_branch_name = lhs_data.lhs_branch_name
	from @aGdmSummaryReport gdm_report_data
		inner join (
				select lhs_dtl.lhs_gdm2gdm_head as gdm_row_id, 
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
		lhs_freight as LhsFreight,	lhs_advance as LhsAdvance,	lhs_balance as LhsBalance,	lhs_to_branch_name as LhsToBranch, lhs_no as LhsNo
	from @aGdmSummaryReport
	order by create_date; 

end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_generate_doc_SeriesNumber') is not null drop function dbo.[lgt_sp_generate_doc_SeriesNumber];
go
/*

 DECLARE @Series VARCHAR (30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457, @TripCategory = 0, @ComponentName = 'LAR', @GeneratedSeriesNumber = @Series OUTPUT;
SELECT @Series;

DECLARE @Series1 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 0, @ComponentName = 'LHS', @GeneratedSeriesNumber = @Series1 OUTPUT;
SELECT @Series1;


DECLARE @Series2 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 0, @ComponentName = 'LR', @GeneratedSeriesNumber = @Series2 OUTPUT;
SELECT @Series2;


DECLARE @Series3 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 0, @ComponentName = 'INDENT', @GeneratedSeriesNumber = @Series3 OUTPUT;
SELECT @Series3;

DECLARE @Series4 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'TRIP', @GeneratedSeriesNumber = @Series4 OUTPUT;
SELECT @Series4;

DECLARE @Series5 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'PO', @GeneratedSeriesNumber = @Series5 OUTPUT;
SELECT @Series5;

DECLARE @Series6 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'GRN', @GeneratedSeriesNumber = @Series6 OUTPUT;
SELECT @Series6;

DECLARE @Series7 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'BILL_FWD', @GeneratedSeriesNumber = @Series7 OUTPUT;
SELECT @Series7;

DECLARE @Series8 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'PODFWD', @GeneratedSeriesNumber = @Series8 OUTPUT;
SELECT @Series8;

DECLARE @Series9 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'PODSUB', @GeneratedSeriesNumber = @Series9 OUTPUT;
SELECT @Series9;

DECLARE @Series10 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'TYRE', @GeneratedSeriesNumber = @Series10 OUTPUT;
SELECT @Series10;

DECLARE @Series11 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'STOCKTRANSFER', @GeneratedSeriesNumber = @Series11 OUTPUT;
SELECT @Series11;

DECLARE @Series12 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'BATTERY', @GeneratedSeriesNumber = @Series12 OUTPUT;
SELECT @Series12;


DECLARE @Series13 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'OTCINWARD', @GeneratedSeriesNumber = @Series13 OUTPUT;
SELECT @Series13;

DECLARE @Series14 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'PODENTRY', @GeneratedSeriesNumber = @Series14 OUTPUT;
SELECT @Series14;

DECLARE @Series15 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'BILLFWD', @GeneratedSeriesNumber = @Series15 OUTPUT;
SELECT @Series15;

DECLARE @Series16 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'ADDITIONALCHARGES', @GeneratedSeriesNumber = @Series16 OUTPUT;
SELECT @Series16;


DECLARE @Series17 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'MATHADI', @GeneratedSeriesNumber = @Series17 OUTPUT;
SELECT @Series17;

DECLARE @Series18 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'REPAIRRECEIVE', @GeneratedSeriesNumber = @Series18 OUTPUT;
SELECT @Series18;

DECLARE @Series11 VARCHAR(30);
EXEC lgt_sp_generate_doc_SeriesNumber @DepartmentRowId = 268435502, @BranchRowId = 268436333,@State = 268435457,@TripCategory = 2003, @ComponentName = 'FIRSTMILE', @GeneratedSeriesNumber = @Series11 OUTPUT;
SELECT @Series11;
 */


CREATE PROCEDURE lgt_sp_generate_doc_SeriesNumber  
    @DepartmentRowId INT = NULL,  
    @BranchRowId INT = NULL,
	@State INT = NULL,
	@TripCategory INT = NULL,
    @ComponentName VARCHAR(20),  
    @GeneratedSeriesNumber VARCHAR(30) OUTPUT  
AS  
BEGIN  
    SET NOCOUNT ON;

    DECLARE @Today DATE = GETDATE();  
    DECLARE @StartYear VARCHAR(2);  
    DECLARE @EndYear VARCHAR(2);  
    DECLARE @FinancialYear VARCHAR(4);  
    DECLARE @NextSequence INT;  
    DECLARE @Code VARCHAR(10) = '';  
    
    -- Variables for Dynamic logic
    DECLARE @SchemeType INT; -- 0=Company, 1=Dept, 2=Branch
    DECLARE @TargetTable VARCHAR(100);
    DECLARE @SQL NVARCHAR(MAX);
    DECLARE @ParamDefinition NVARCHAR(500);

    -- IDs for filtering
    DECLARE @FilterDeptId INT = NULL;  
    DECLARE @FilterBranchId INT = NULL;
    DECLARE @FilterCompanyId INT = NULL;
	DECLARE @FilterStateId INT = NULL;
	DECLARE @FilterTripId INT = NULL;

    BEGIN TRY  
        -- 1. Determine Scheme Type from Configuration
        SELECT @SchemeType = CAST(def_value AS INT) 
        FROM tbl_app_config_var 
        WHERE var_name = 'LGT_NUM_SCHEME_'+@ComponentName ;

		PRINT 'SchemeType'; PRINT 'LGT_NUM_SCHEME_'+@ComponentName;  PRINT  @SchemeType;
			 
        -- 2. Determine Prefix Code and Filter IDs based on Config
        IF @SchemeType = 0 -- Company
        BEGIN
            SELECT @Code = Company_id FROM TBL_BUS_ACC;
            SET @FilterCompanyId =   (SELECT TOP 1 row_id FROM TBL_BUS_ACC);

			PRINT 'Company'; PRINT  @Code; PRINT @FilterCompanyId;
        END
        ELSE IF @SchemeType = 1 -- Department
        BEGIN
            SELECT @Code = dept_id FROM tbl_bus_dept WHERE row_id = @DepartmentRowId;
            SET @FilterDeptId = @DepartmentRowId;

			PRINT 'Department'; PRINT  @Code; PRINT @FilterDeptId;
        END
        ELSE IF @SchemeType = 2 -- Branch
        BEGIN
            SELECT @Code = branch_id FROM tbl_branch WHERE row_id = @BranchRowId;
            SET @FilterBranchId = @BranchRowId;

			PRINT 'Branch'; PRINT  @Code PRINT @FilterBranchId;
        END
		ELSE IF @SchemeType = 3 -- State
        BEGIN
            SELECT @Code = STATE_ALFA_CODE FROM tbl_state WHERE row_id = @State;
            SET @FilterStateId = @State;

			PRINT 'State'; PRINT  @Code PRINT @FilterStateId;
        END
		ELSE IF @SchemeType = 4 -- trip catagory 
        BEGIN
            SELECT @Code = prefix FROM tbl_trip_category WHERE row_id = @TripCategory;
            SET @FilterTripId = @TripCategory;

			PRINT 'trip catagory '; PRINT  @Code PRINT @FilterTripId;
        END

        IF @Code IS NULL SET @Code = '';
		PRINT 'IS NULL CHECK'; PRINT @Code;

        -- 3. Identify Target Table
        SET @TargetTable =  ('TBL_NUM_SCHEME_'+ @ComponentName);
		PRINT @TargetTable+ ' TARGATED TBL ';

        -- 4. Calculate Financial Year
        IF MONTH(@Today) >= 4  
        BEGIN  
            SET @StartYear = RIGHT(YEAR(@Today), 2);  
            SET @EndYear = RIGHT(YEAR(@Today) + 1, 2);  
        END  
        ELSE  
        BEGIN  
            SET @StartYear = RIGHT(YEAR(@Today) - 1, 2);  
            SET @EndYear = RIGHT(YEAR(@Today), 2);  
        END  
        SET @FinancialYear = @StartYear + @EndYear;  
			print @StartYear;
		print @FinancialYear;
        -- 5. Dynamic SQL for Atomic Update/Insert
        SET @ParamDefinition = N'@NextSeq INT OUTPUT, @CompName VARCHAR(20), @FY VARCHAR(10), @DId INT, @BId INT, @CId INT, @SId INT, @TId INT, @Cde VARCHAR(10)';

        SET @SQL = N'
            BEGIN TRANSACTION;
            IF EXISTS (SELECT 1 FROM ' + QUOTENAME(@TargetTable) + N' WITH (UPDLOCK, HOLDLOCK) 
                       WHERE ComponentName = @CompName 
                       AND (FinancialYear = @FY OR @CompName IN (''INDENT'',''LHS'',''LAR'',''RFQ'',''JOBCARD'',''REQUISITION'',''AssetAllocation'',''AssetRepair'',''AssetTransfer'',''AssetRepairReceive''))
                       AND (dept2dept = @DId OR @DId IS NULL)
                       AND (branch2branch = @BId OR @BId IS NULL)
                       AND (Company = @CId OR @CId IS NULL)
                       AND (State2State = @SId OR @SId IS NULL)  
					   AND (Trip2Trip = @TId OR @TId IS NULL))

            BEGIN
                UPDATE ' + QUOTENAME(@TargetTable) + N' 
                SET LastSequence = LastSequence + 1 
                WHERE ComponentName = @CompName 
                AND (FinancialYear = @FY OR @CompName IN (''INDENT'',''LHS'',''LAR'',''RFQ'',''JOBCARD'',''REQUISITION'',''AssetAllocation'',''AssetRepair'',''AssetTransfer'',''AssetRepairReceive''))
                AND (dept2dept = @DId OR @DId IS NULL)
                AND (branch2branch = @BId OR @BId IS NULL)
                AND (Company = @CId OR @CId IS NULL)
				AND (State2State = @SId OR @SId IS NULL)
				AND (Trip2Trip = @TId OR @TId IS NULL);

                SELECT @NextSeq = LastSequence FROM ' + QUOTENAME(@TargetTable) + N'
                WHERE ComponentName = @CompName 
                AND (FinancialYear = @FY OR @CompName IN (''INDENT'',''LHS'',''LAR'',''RFQ'',''JOBCARD'',''REQUISITION'',''AssetAllocation'',''AssetRepair'',''AssetTransfer'',''AssetRepairReceive''))
                AND (dept2dept = @DId OR @DId IS NULL)
                AND (branch2branch = @BId OR @BId IS NULL)
                AND (Company = @CId OR @CId IS NULL)
				AND (State2State = @SId OR @SId IS NULL)
				AND (Trip2Trip = @TId OR @TId IS NULL);
            END
            ELSE
            BEGIN
                INSERT INTO ' + QUOTENAME(@TargetTable) + N' (dept2dept, branch2branch, Company, State2State,Trip2Trip, ComponentName, DepartmentCode, FinancialYear, LastSequence)
                VALUES (@DId, @BId, @CId, @SId, @TId, @CompName, @Cde, @FY, 1);
                SET @NextSeq = 1;
            END
            COMMIT TRANSACTION;';

			
        EXEC sp_executesql @SQL, @ParamDefinition, 
             @NextSeq = @NextSequence OUTPUT, @CompName = @ComponentName, @FY = @FinancialYear, 
             @DId = @FilterDeptId, @BId = @FilterBranchId, @CId = @FilterCompanyId,@SId = @FilterStateId, @TId= @TripCategory,  @Cde = @Code;

			 PRINT 'SQL'; PRINT  @SQL;
			PRINT 'PARAM DEF'; PRINT @ParamDefinition;

        -- 6. Formatting Output
        IF (UPPER(@ComponentName) = 'INDENT')  
            SET @GeneratedSeriesNumber = @Code + RIGHT('0000000000' + CAST(@NextSequence AS VARCHAR), 10);  
        ELSE IF (UPPER(@ComponentName) = 'LR')  
            SET @GeneratedSeriesNumber = @Code + @StartYear + RIGHT('000000' + CAST(@NextSequence AS VARCHAR), 6);  
        ELSE IF (UPPER(@ComponentName) = 'LHS')  
            SET @GeneratedSeriesNumber = 'L' + @Code + RIGHT('0000000000' + CAST(@NextSequence AS VARCHAR), 10);  
        ELSE IF (UPPER(@ComponentName) = 'LAR')  
            SET @GeneratedSeriesNumber = @Code + 'AR' + RIGHT('0000000000' + CAST(@NextSequence AS VARCHAR), 10);  
        ELSE IF (UPPER(@ComponentName) = 'RFQ')  
            SET @GeneratedSeriesNumber = @Code + 'RFQ' + RIGHT('000000' + CAST(@NextSequence AS VARCHAR), 6);  
		ELSE IF (UPPER(@ComponentName) = 'TRIP')  
            SET @GeneratedSeriesNumber = @Code + RIGHT('000000' + CAST(@NextSequence AS VARCHAR), 6);  
		ELSE IF (UPPER(@ComponentName) = 'TRIPCLOSING')  
            SET @GeneratedSeriesNumber = @Code + RIGHT('000000' + CAST(@NextSequence AS VARCHAR), 6);  
		ELSE IF (UPPER(@ComponentName) = 'PO')  
            SET @GeneratedSeriesNumber = 'PO'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6); 
		ELSE IF (UPPER(@ComponentName) = 'GRN')  
            SET @GeneratedSeriesNumber = 'GRN'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'BILL_FWD')  
            SET @GeneratedSeriesNumber = 'BILL_FWD'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR),6 );
       ELSE IF (UPPER(@ComponentName) = 'JOBCARD')  
            SET @GeneratedSeriesNumber = 'JC'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6); 
		ELSE IF (UPPER(@ComponentName) = 'REQUISITION')  
            SET @GeneratedSeriesNumber = 'REQ'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'AssetAllocation')  
            SET @GeneratedSeriesNumber = 'AS'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'PODFWD')  
            SET @GeneratedSeriesNumber = 'PODFWD'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR),6 );
        ELSE IF (UPPER(@ComponentName) = 'AssetRepair')  
            SET @GeneratedSeriesNumber = 'ASR'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
	     ELSE IF (UPPER(@ComponentName) = 'AssetTransfer')  
            SET @GeneratedSeriesNumber = 'ATR'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'PODSUB')  
            SET @GeneratedSeriesNumber = 'PODSUB'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR),6 );
		ELSE IF (UPPER(@ComponentName) = 'TYRE')  
            SET @GeneratedSeriesNumber = 'TYR'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR),6 );
		ELSE IF (UPPER(@ComponentName) = 'STOCKTRANSFER')  
            SET @GeneratedSeriesNumber = 'ST'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'AssetRepairReceive')  
            SET @GeneratedSeriesNumber = 'ARR'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
       	ELSE IF (UPPER(@ComponentName) = 'BATTERY')  
            SET @GeneratedSeriesNumber = 'BTR'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'OTCINWARD')  
            SET @GeneratedSeriesNumber = 'OTCI'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'PODENTRY')  
            SET @GeneratedSeriesNumber = 'PODENT'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'BILLFWD')  
            SET @GeneratedSeriesNumber = 'BILLFWD'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'ADDITIONALCHARGES')  
            SET @GeneratedSeriesNumber = 'AC'+@Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'MATHADI') 
			SET @GeneratedSeriesNumber = 'MTH' + @Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'REPAIRRECEIVE') 
			SET @GeneratedSeriesNumber = 'RPRCV' + @Code + @StartYear+ RIGHT('000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'FIRSTMILE')  
            SET @GeneratedSeriesNumber = 'FM'+@Code + @StartYear+ RIGHT('0000' + CAST(@NextSequence AS VARCHAR), 6);
		ELSE IF (UPPER(@ComponentName) = 'TRIPEXPENSE')    
            SET @GeneratedSeriesNumber = 'ED'+@Code + @StartYear+ RIGHT('0000' + CAST(@NextSequence AS VARCHAR), 6);  
    
	   -- Add other formats as needed...

    END TRY  
    BEGIN CATCH  
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;  
        THROW;  
    END CATCH  
END
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_getAllDivisionForReports') is not null drop function dbo.[lgt_sp_getAllDivisionForReports];
go
create procedure lgt_sp_getAllDivisionForReports(  
 @nTopRows int,  
 @sUserSearchText varchar(30),  
 @sUmbrellaSearchText varchar(30),  
 @sExcludeRowIds varchar(2000)
)     
as  
begin   

 
  select row_id as Code,name as Text
from tbl_bus_dept 

 

end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_getAllLedgersByType') is not null drop function dbo.[lgt_sp_getAllLedgersByType];
go
create procedure lgt_sp_getAllLedgersByType(  
 @nTopRows int,  
 @sUserSearchText varchar(30),  
 @sUmbrellaSearchText varchar(30),  
 @sExcludeRowIds varchar(2000),  
 @sLedgerType varchar(100)  
)     
as  
begin   
 declare @nLedgersCat  int =0
 


 
  
 if (@sLedgerType = 'Payable')  
 begin
 set @nLedgersCat=  (select top 1 row_id from TBL_MAINGROUP where groupname = 'Sundry Creditors' )
  end  
  else
  begin
 
  set @nLedgersCat= (select top 1 row_id  from TBL_MAINGROUP where groupname = 'Sundry Debtors' )
  end

  select  
  row_id as Code,Sub_name as Text
from TBL_LEDGERS 
where  ledgers2maingroup=@nLedgersCat
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_getAllZoneForReports') is not null drop function dbo.[lgt_sp_getAllZoneForReports];
go
create procedure lgt_sp_getAllZoneForReports(  
 @nTopRows int,  
 @sUserSearchText varchar(30),  
 @sUmbrellaSearchText varchar(30),  
 @sExcludeRowIds varchar(2000),
  @sDivision varchar(2000)='0'
)     
as  
begin   

 


select DISTINCT   
       
		dept.row_id as DivisionCode,
		dept.name as DivisionText,
		reg.row_id as Code,
		reg.regionname as Text
  from TBL_BUS_DEPT  DEPT  INNER JOIN 
TBL_M2M_M2M_BRNCH2DEPT M2MD WITH (NOLOCK)  ON M2MD.row_id_102 = DEPT.row_id INNER JOIN 
tbl_branch cb WITH (NOLOCK) ON  CB.row_id = M2MD.row_id_12  inner join 

TBL_REGION Reg with (nolock) on Reg.row_id = cb.branch_region2region 
where    EXISTS (
            SELECT 1 FROM fn_String_To_Table(@sDivision, ',', 1)
            WHERE val = dept.row_id
        )
		or @sDivision='0'
 order by reg.regionname 

end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_GetAreaDetailsByPincode') is not null drop function dbo.[lgt_sp_GetAreaDetailsByPincode];
go
-- lgt_sp_GetAreaDetailsByPincode '248001'
CREATE procedure lgt_sp_GetAreaDetailsByPincode
    @Pincode VARCHAR(10)
as
begin
    select top 1
        area.row_id      as AreaCode,
        area.name       as AreaName,
        city.row_id      as CityCode,
        city.city_name       as CityName,
        district.row_id  as DistrictCode,
        district.district_name   as DistrictName,
        state.row_id     as StateCode,
        state.state_name      as StateName,
        country.row_id  as CountryCode,
        country.country_name   as CountryName
    from TBL_AREA area
    inner join TBL_CITY city on area.area_belongs2city = city.row_id
    inner join TBL_DISTRICT district on city.city2district = district.row_id
    inner join TBL_STATE state on district.district2state = state.row_id
    inner join TBL_COUNTRY country on state.state2country = country.row_id
    where area.pincode = @Pincode
End
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_getBranchStateRowId') is not null drop function dbo.[lgt_sp_getBranchStateRowId];
go
CREATE PROCEDURE lgt_sp_getBranchStateRowId
    @nLoginBranchRowId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 1 
        u.id AS StateId
    FROM TBL_BRANCH b
    JOIN TBL_ADDRESS a ON b.br_primary_add2address = a.row_id
    JOIN TBL_STATE s ON a.address2state = s.row_id
    JOIN TBL_STATEWISEUSERDATA u ON s.row_id = u.STATEROW_ID
    WHERE b.row_id = @nLoginBranchRowId;
END
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_getControllingBranches') is not null drop function dbo.[lgt_sp_getControllingBranches];
go

create procedure lgt_sp_getControllingBranches(
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)   
as
begin 
	declare @nBranchActiveRowId  int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE'),
		@nControllingBranchTypeRowId int = dbo.rwf_fn_getAppListElmRowId('BRANCH_TYPES','CONTROLLING_BRANCH'); 

	select top (@nTopRows)
		cast(a.row_id as varchar) as Code, a.branch_name as Text, a.branch_id as BranchId, 
			case when a.branch_status2app_elm = @nBranchActiveRowId then 1 else 0 end as ActiveStatus			
	from tbl_branch a
	where a.branch_type2app_elm = @nControllingBranchTypeRowId
	order by a.branch_name;
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_getControllingBranchesCustom') is not null drop function dbo.[lgt_sp_getControllingBranchesCustom];
go
Create PROCEDURE lgt_sp_getControllingBranchesCustom
(
    @nTopRows INT,
    @sUserSearchText VARCHAR(30),
    @sUmbrellaSearchText VARCHAR(30),
    @sExcludeRowIds VARCHAR(2000),
    @sDivision VARCHAR(2000) = '0',
    @sZone VARCHAR(2000) = '0'
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @nBranchActiveRowId INT =
        dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE'),
        @nControllingBranchTypeRowId INT =
        dbo.rwf_fn_getAppListElmRowId('BRANCH_TYPES','CONTROLLING_BRANCH');

     SELECT
	 distinct
        CAST(cb.row_id AS VARCHAR) AS Code,
        cb.branch_name AS Text,
        cb.branch_id AS BranchId,
		1 as ActiveStatus,
		
		dept.row_id as DivisionCode,
		dept.name as DivisionText,
		reg.row_id as ZoneCode,
		reg.regionname as ZoneText
   from TBL_BUS_DEPT  DEPT  INNER JOIN 
TBL_M2M_M2M_BRNCH2DEPT M2MD WITH (NOLOCK)  ON M2MD.row_id_102 = DEPT.row_id INNER JOIN 
tbl_branch  b  WITH (NOLOCK)  ON b.row_id = M2MD.row_id_12 inner join 
tbl_branch cb WITH (NOLOCK) ON  cb.row_id=b.rep_branch2branch  inner join 

TBL_REGION Reg with (nolock) on Reg.row_id = b.branch_region2region 

    WHERE  cb.branch_type2app_elm=268435519 and
	(@sZone='0' or
              EXISTS (
                    SELECT 1
                    FROM fn_String_To_Table(@sZone, ',', 1)
                    WHERE val = Reg.row_id
                )
            )

        -- Division Filter
        AND (@sDivision='0' or
                EXISTS (
                    SELECT 1
                    FROM fn_String_To_Table(@sDivision, ',', 1)
                    WHERE val = DEPT.row_id
                )
            )

   
END
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_GetEwayBillData') is not null drop function dbo.[lgt_sp_GetEwayBillData];
go
CREATE PROCEDURE lgt_sp_GetEwayBillData
    @json NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;

---------------------------------------------------------
---- Step 1: Extract Ewaybill header info
----------------------------------------------------------
DECLARE 
    @ewbNo NVARCHAR(50) = JSON_VALUE(@json, '$.Ewaybill.ewbNo'),
    @ewayBillDate DATETIME = TRY_CAST(JSON_VALUE(@json, '$.Ewaybill.ewayBillDate') AS DATETIME),
    @docNo NVARCHAR(50) = JSON_VALUE(@json, '$.Ewaybill.docNo'),
    @docDate DATE = TRY_CAST(JSON_VALUE(@json, '$.Ewaybill.docDate') AS DATE),
    @vehicleType NVARCHAR(10) = JSON_VALUE(@json, '$.Ewaybill.vehicleType'),
    @transporterId NVARCHAR(50) = JSON_VALUE(@json, '$.Ewaybill.transporterId'),
    @transporterName NVARCHAR(200) = JSON_VALUE(@json, '$.Ewaybill.transporterName'),
	@Status NVARCHAR(50) = JSON_VALUE(@json, '$.Ewaybill.status'),
	@InvoicValue float = JSON_VALUE(@json, '$.Ewaybill.totInvValue'),
	@ValidUptoRaw NVARCHAR(50) = JSON_VALUE(@json, '$.Ewaybill.validUpto');


----------------------------------------------------------
---- Step 2: Create temp table for From/To records
----------------------------------------------------------
IF OBJECT_ID('tempdb..#EwayParties') IS NOT NULL DROP TABLE #EwayParties;

CREATE TABLE #EwayParties (
    PartyType NVARCHAR(10),         -- 'From' 
    GSTIN NVARCHAR(20),
    TradeName NVARCHAR(200),
    Addr1 NVARCHAR(200),
    Addr2 NVARCHAR(200),
    Place NVARCHAR(100),
    Pincode NVARCHAR(10),
    StateCode NVARCHAR(10)
);

-- Insert "FROM" record
INSERT INTO #EwayParties (PartyType, GSTIN, TradeName, Addr1, Addr2, Place, Pincode, StateCode)
SELECT 
    'FROM',
    JSON_VALUE(@json, '$.Ewaybill.fromGstin'),
    JSON_VALUE(@json, '$.Ewaybill.fromTrdName'),
    JSON_VALUE(@json, '$.Ewaybill.fromAddr1'),
    JSON_VALUE(@json, '$.Ewaybill.fromAddr2'),
    JSON_VALUE(@json, '$.Ewaybill.fromPlace'),
    JSON_VALUE(@json, '$.Ewaybill.fromPincode'),
    JSON_VALUE(@json, '$.Ewaybill.fromStateCode');

-- Insert "TO" record
INSERT INTO #EwayParties (PartyType, GSTIN, TradeName, Addr1, Addr2, Place, Pincode, StateCode)
SELECT 
    'TO',
    JSON_VALUE(@json, '$.Ewaybill.toGstin'),
    JSON_VALUE(@json, '$.Ewaybill.toTrdName'),
    JSON_VALUE(@json, '$.Ewaybill.toAddr1'),
    JSON_VALUE(@json, '$.Ewaybill.toAddr2'),
    JSON_VALUE(@json, '$.Ewaybill.toPlace'),
    JSON_VALUE(@json, '$.Ewaybill.toPincode'),
    JSON_VALUE(@json, '$.Ewaybill.toStateCode');

PRINT '✅ Parties parsed successfully';



----------------------------------------------------------
---- Step 3: Extract item list
----------------------------------------------------------
IF OBJECT_ID('tempdb..#EwayItem') IS NOT NULL DROP TABLE #EwayItem;
CREATE TABLE #EwayItem (
    itemNo INT,
    productId BIGINT,
    productDesc NVARCHAR(500),
    hsnCode NVARCHAR(50),
    quantity DECIMAL(18,2),
    qtyUnit NVARCHAR(20),
    cgstRate DECIMAL(10,3),
    sgstRate DECIMAL(10,3),
    igstRate DECIMAL(10,3),
    taxableAmount DECIMAL(18,2)
);

INSERT INTO #EwayItem (itemNo, productId, productDesc, hsnCode, quantity, qtyUnit, cgstRate, sgstRate, igstRate, taxableAmount)
SELECT 
    TRY_CAST(JSON_VALUE(value, '$.itemNo') AS INT),
    TRY_CAST(JSON_VALUE(value, '$.productId') AS BIGINT),
    JSON_VALUE(value, '$.productDesc'),
    JSON_VALUE(value, '$.hsnCode'),
    TRY_CAST(JSON_VALUE(value, '$.quantity') AS DECIMAL(18,2)),
    JSON_VALUE(value, '$.qtyUnit'),
    TRY_CAST(JSON_VALUE(value, '$.cgstRate') AS DECIMAL(10,3)),
    TRY_CAST(JSON_VALUE(value, '$.sgstRate') AS DECIMAL(10,3)),
    TRY_CAST(JSON_VALUE(value, '$.igstRate') AS DECIMAL(10,3)),
    TRY_CAST(JSON_VALUE(value, '$.taxableAmount') AS DECIMAL(18,2))
FROM OPENJSON(@json, '$.Ewaybill.itemList');

PRINT '✅ Item list parsed successfully';


----------------------------------------------------------
---- Step 4: Extract vehicle list
----------------------------------------------------------
IF OBJECT_ID('tempdb..#VehicleList') IS NOT NULL DROP TABLE #VehicleList;
CREATE TABLE #VehicleList (
    updMode NVARCHAR(50),
    vehicleNo NVARCHAR(50),
    fromPlace NVARCHAR(100),
    fromState NVARCHAR(10),
    tripshtNo NVARCHAR(50),
    userGSTINTransin NVARCHAR(100),
    enteredDate DATETIME,
    transMode NVARCHAR(10),
    transDocNo NVARCHAR(50),
    transDocDate NVARCHAR(50)
);

INSERT INTO #VehicleList
SELECT 
    JSON_VALUE(value, '$.updMode'),
    JSON_VALUE(value, '$.vehicleNo'),
    JSON_VALUE(value, '$.fromPlace'),
    JSON_VALUE(value, '$.fromState'),
    JSON_VALUE(value, '$.tripshtNo'),
    JSON_VALUE(value, '$.userGSTINTransin'),
    TRY_CAST(JSON_VALUE(value, '$.enteredDate') AS DATETIME),
    JSON_VALUE(value, '$.transMode'),
    JSON_VALUE(value, '$.transDocNo'),
    JSON_VALUE(value, '$.transDocDate')
FROM OPENJSON(@json, '$.Ewaybill.VehiclListDetails');

PRINT '✅ Vehicle list parsed successfully';


----------------------------------------------------------
---- Step 5: Display Results 
print '2';
----------------------------------------------------------
--SELECT 'Header' AS Section, @ewbNo AS EWB_No, @docNo AS Doc_No, @transporterName AS Transporter;
--SELECT * FROM #EwayParties;
--SELECT * FROM #EwayItem;
--SELECT * FROM #VehicleList;
----------------------------------------------------------
 
-- Check if exists in tbl IF NOT THEN INSERT
	print '3'
DECLARE 

-- Consignor Data --
@Consignor_GstIn NVarchar(50) = (SELECT top 1 GSTIN FROM #EwayParties WHERE PartyType = 'FROM'),
@Consignor_Name NVarchar(50) = (SELECT top 1 TradeName FROM #EwayParties WHERE PartyType = 'FROM'),
@Consignor_Address1 NVarchar (MAX) = (SELECT top 1 Addr1 FROM #EwayParties WHERE PartyType = 'FROM'),
@Consignor_Address2 NVarchar (MAX) = (SELECT top 1 Addr2 FROM #EwayParties WHERE PartyType = 'FROM'),
@Consignor_District NVarchar (MAX) = (SELECT top 1 Place FROM #EwayParties WHERE PartyType = 'FROM'),
@Consignor_StateCode NVarchar (MAX) = (SELECT top 1 StateCode FROM #EwayParties WHERE PartyType = 'FROM'),
@Consignor_PinCode NVarchar (MAX) = (SELECT top 1 Pincode FROM #EwayParties WHERE PartyType = 'FROM'),


-- Consignee Data --
@Consignee_GstIn NVarchar(50) = (Select top 1 GSTIN from #EwayParties Where PartyType = 'TO'),
@Consignee_Name NVarchar(50)  = (SELECT top 1 TradeName FROM #EwayParties  Where PartyType = 'TO'),
@Consignee_Address1 NVarchar (MAX) = (SELECT top 1 Addr1 FROM #EwayParties  Where PartyType = 'TO'),
@Consignee_Address2 NVarchar (MAX) = (SELECT top 1 Addr2 FROM #EwayParties  Where PartyType = 'TO'),
@Consignee_District NVarchar (MAX) = (SELECT top 1 Place FROM #EwayParties  Where PartyType = 'TO'),
@Consignee_PinCode NVarchar (MAX) = (SELECT top 1 Pincode FROM #EwayParties  Where PartyType = 'TO'),
@Consignee_StateCode NVarchar (MAX) = (SELECT top 1 StateCode FROM #EwayParties  Where PartyType = 'TO')

print'5'

DECLARE @ValidUpto DATETIME = NULL;

IF ISDATE(@ValidUptoRaw) = 1
BEGIN
    SET @ValidUpto = CONVERT(DATETIME, @ValidUptoRaw, 103);
END
ELSE
BEGIN
    SET @ValidUpto = NULL;
END

IF @ValidUpto IS NOT NULL AND @ewbNo IS NOT NULL
BEGIN
    UPDATE TBL_LR_DETAILS
    SET eway_bill_validupto = @ValidUpto
    WHERE LTRIM(RTRIM(eway_bill_no)) = LTRIM(RTRIM(@ewbNo))
          AND (eway_bill_validupto IS NULL 
               OR eway_bill_validupto <> @ValidUpto);
END

 	declare @ExistConsignor INT = 0 ,  @RowIdConsignor INT = 0;
	
--  Search by GSTIN first
SELECT @ExistConsignor = COUNT(*)
FROM TBL_BUS_CUST
WHERE LTRIM(RTRIM(billing_party_gst_no)) = LTRIM(RTRIM(@Consignor_GstIn));
PRINT 'ExistConsignor Count = ' + CAST(@ExistConsignor AS NVARCHAR(10));

DECLARE @StateRowId BIGINT, @DistrictRowId BIGINT, @AreaRowId BIGINT, @CountryRowId BIGINT, @CityRowId BigInt,
@AreaName NVARCHAR(200);

Declare @Consignor_FullAddress NVarchar(MAX);
SET @Consignor_FullAddress = Concat(Isnull(@Consignor_Address1, ''),
Case When @Consignor_Address2 is not null and @Consignor_Address2 <> '' 
Then ', ' + @Consignor_Address2 Else '' End);
PRINT 'Full Address: ' + ISNULL(@Consignor_FullAddress, 'NULL');

-- ================== AREA LOOKUP ==================
SELECT TOP 1 @AreaRowId = row_id,
@AreaName = name
FROM TBL_AREA 
WHERE LTRIM(RTRIM(name)) = LTRIM(RTRIM(@Consignor_District));
	  PRINT 'AreaRowId (Before Insert) = ' + ISNULL(CAST(@AreaRowId AS NVARCHAR(20)), 'NULL');

-- If Area not found, Insert New Area
IF @AreaRowId IS NULL OR @AreaRowId = 0
BEGIN
    SET @AreaRowId = NEXT VALUE FOR seq_TBL_area;
	PRINT 'Debug: Before inserting into TBL_AREA';
    INSERT INTO TBL_AREA (row_id, name, pincode, createdate) 
    VALUES (@AreaRowId, LTRIM(RTRIM(@Consignor_District)), @Consignor_PinCode, GETDATE());

    -- Fetch the name again after insert
    SET @AreaName = LTRIM(RTRIM(@Consignor_District));
END

 -- Ensure we really have valid area id even after insert
IF @AreaRowId IS NULL OR @AreaRowId = 0
BEGIN
    SELECT TOP 1 
        @AreaRowId = row_id,
        @AreaName = name
    FROM TBL_AREA 
    WHERE REPLACE(REPLACE(LTRIM(RTRIM(name)), ' ', ''), ',', '') =  REPLACE(REPLACE(LTRIM(RTRIM(@Consignor_District)), ' ', ''), ',', '');
END

-- ================== CONSIGNOR EXIST CHECK ==================
IF @ExistConsignor > 0
BEGIN
PRINT 'GSTIN already exists. Fetching existing Consignor RowId...';
   --  GSTIN Found → Get row_id
    SELECT TOP 1 @RowIdConsignor = row_id
    FROM TBL_BUS_CUST
    WHERE LTRIM(RTRIM(billing_party_gst_no)) = LTRIM(RTRIM(@Consignor_GstIn));
	 PRINT 'Existing Consignor RowId = ' + CAST(@RowIdConsignor AS NVARCHAR(20));
END
ELSE
BEGIN
    PRINT 'GSTIN not found. Creating new Consignor...';
	--First get Country row id (Default India)
	SELECT TOP 1 @CountryRowId = row_id FROM TBL_COUNTRY WHERE country_name = 'India';
IF @CountryRowId IS NULL
BEGIN
    SET @CountryRowId = NEXT VALUE FOR seq_country;
    INSERT INTO TBL_COUNTRY (row_id, country_name)
    VALUES (@CountryRowId, 'India');
	PRINT 'Inserted new Country with RowId = ' + CAST(@CountryRowId AS NVARCHAR(20));
END

	--  Find State by state_code
SELECT TOP 1 @StateRowId = row_id
FROM TBL_STATE
WHERE state_code = @Consignor_StateCode;

--  If state not found, insert using state_code (Name can be NULL or code)
IF @StateRowId IS NULL
BEGIN
    SET @StateRowId = NEXT VALUE FOR seq_state;
	PRINT 'Debug: Before inserting into TBL_STATE';
    INSERT INTO TBL_STATE (row_id, state_code, state_name, state2country)
    VALUES (@StateRowId, @Consignor_StateCode, @Consignor_StateCode, @CountryRowId);
	PRINT 'Inserted new State with RowId = ' + CAST(@StateRowId AS NVARCHAR(20));
END

--  District
SELECT TOP 1 @DistrictRowId = row_id FROM TBL_DISTRICT WHERE LTRIM(RTRIM(district_name)) = LTRIM(RTRIM(@Consignor_District));
IF @DistrictRowId IS NULL
BEGIN
    SET @DistrictRowId = NEXT VALUE FOR seq_TBL_District;
	PRINT 'Debug: Before inserting into TBL_DISTRICT';
    INSERT INTO TBL_DISTRICT (row_id, district_name,district2state) VALUES (@DistrictRowId, @Consignor_District,@StateRowId);
	PRINT 'Inserted new District with RowId = ' + CAST(@DistrictRowId AS NVARCHAR(20));
END

--City lookup using the same name as district (since JSON does not send city separately)
SELECT TOP 1 @CityRowId = row_id FROM TBL_CITY WHERE LTRIM(RTRIM(city_name)) = LTRIM(RTRIM(@Consignor_District));
IF @CityRowId IS NULL
BEGIN
    SET @CityRowId = NEXT VALUE FOR seq_TBL_CITY;
	PRINT 'Debug: Before inserting into TBL_CITY';
    INSERT INTO TBL_CITY (row_id, city_name, city2district,pincode)
    VALUES (@CityRowId, @Consignor_District, @DistrictRowId, @Consignor_PinCode);
	PRINT 'Inserted new City with RowId = ' + CAST(@CityRowId AS NVARCHAR(20));
END

    -- Now create Consignor
    DECLARE @NewConsignorRowId INT;
    SELECT @NewConsignorRowId = NEXT VALUE FOR seq_bus_cust;
	 PRINT 'Creating new Consignor RowId = ' + CAST(@NewConsignorRowId AS NVARCHAR(20));

	-- Insert into tbl_address (Check if exists)

DECLARE @AddressRowId BIGINT;
SELECT TOP 1 @AddressRowId = row_id
FROM tbl_address
WHERE 
    LTRIM(RTRIM(line1)) = LTRIM(RTRIM(@Consignor_Address1))
    AND ISNULL(LTRIM(RTRIM(line2)), '') = ISNULL(LTRIM(RTRIM(@Consignor_Address2)), '')
    AND pincode = @Consignor_PinCode
    AND address2state = @StateRowId
    AND address2district = @DistrictRowId
    AND address2area = @AreaRowId
    AND address2country = @CountryRowId
	And party2bus_cust = @NewConsignorRowId;

	PRINT 'AddressRowId (Before Insert) = ' + ISNULL(CAST(@AddressRowId AS NVARCHAR(20)), 'NULL');

	-- Not Found, Insert New Address 

	IF @AddressRowId IS NULL
    BEGIN
        SET @AddressRowId = NEXT VALUE FOR seq_address;  
        PRINT 'Debug: Inserting new Address';
        INSERT INTO TBL_ADDRESS
        (
            row_id, line1, line2, pincode, address2state, address2country,
            address2district, address2area, party2bus_cust
        )
        VALUES
        (
            @AddressRowId, @Consignor_Address1, @Consignor_Address2,
            @Consignor_PinCode, @StateRowId, @CountryRowId,
            @DistrictRowId, @AreaRowId, @NewConsignorRowId
        );
		PRINT 'Inserted new Address with RowId = ' + CAST(@AddressRowId AS NVARCHAR(20));
    END

	-- Assign correct Consignor ID
    SET @RowIdConsignor = @NewConsignorRowId;
	PRINT 'Debug: Before inserting into TBL_BUS_CUST';

	INSERT INTO TBL_BUS_CUST
    (
        row_id, cust_name, bc2primary_addr, [createdate ], billing_party_gst_no,bc_status2app_elm,bc_type2app_elm
    )
    VALUES
    (
        @NewConsignorRowId, @Consignor_Name, @AddressRowId,GETDATE(),@Consignor_GstIn,268435547,268435516
    );
	 PRINT 'Inserted new Consignor (' + @Consignor_Name + ') with RowId = ' + CAST(@NewConsignorRowId AS NVARCHAR(20));
	End;

PRINT 'DEBUG - @Consignor_FullAddress = ' + ISNULL(@Consignor_FullAddress, 'NULL');


-- For the Active Drop Down Starts --
DECLARE @StatusCode NVARCHAR(50) = @Status,  
        @StatusRowId INT = NULL;

SELECT TOP 1 @StatusRowId = row_id
FROM TBL_APP_LIST_ELM
WHERE elm_ref = @StatusCode
   OR name = @StatusCode;
   
IF @StatusRowId IS NULL
BEGIN
    SELECT @StatusRowId = row_id
    FROM TBL_APP_LIST_ELM
    WHERE name = 'Active'; 
END
 
	-- FINAL CONSIGNOR MAPPING FOR CN PAGE -- 
DECLARE @ConsignorCode INT;
IF @ExistConsignor > 0
    SET @ConsignorCode = @RowIdConsignor;   -- existing
ELSE
    SET @ConsignorCode = @NewConsignorRowId; -- inserted

IF @ConsignorCode IS NULL
    SET @ConsignorCode = 0;
	PRINT 'Final ConsignorCode = ' + CAST(@ConsignorCode AS NVARCHAR(20));

	DECLARE @ConsignorNameText NVARCHAR(200) = '';

SELECT TOP 1 @ConsignorNameText = cust_name
FROM TBL_BUS_CUST
WHERE row_id = @ConsignorCode;
PRINT 'Consignor Name Text = ' + ISNULL(@ConsignorNameText, 'NULL');
	-- CONSIGNOR data processing endq


	--  CONSIGNEE data processing start 
	DECLARE @ExistConsignee INT = 0, @RowIdConsignee INT = 0

	PRINT 'DEBUG @Consignee_GstIn = ' + ISNULL(@Consignee_GstIn, 'NULL');

-- Search Consignee by GSTIN
SELECT @ExistConsignee = COUNT(*)
FROM TBL_BUS_CUST
WHERE billing_party_gst_no = @Consignee_GstIn;
PRINT 'ExistConsignee Count = ' + CAST(@ExistConsignee AS NVARCHAR(10));

 DECLARE 
    @StateRowIdConsignee BIGINT,
    @DistrictRowIdConsignee BIGINT,
    @AreaRowIdConsignee BIGINT,
    @CountryRowIdConsignee BIGINT,
    @CityRowIdConsignee BIGINT;

	  DECLARE @Consignee_FullAddress NVARCHAR(MAX);
    SET @Consignee_FullAddress = CONCAT(
    ISNULL(@Consignee_Address1, ''),
    CASE WHEN @Consignee_Address2 IS NOT NULL AND @Consignee_Address2 <> '' THEN ', ' + @Consignee_Address2 ELSE '' END
     );
	 PRINT 'Full Address: ' + ISNULL(@Consignee_FullAddress, 'NULL');

	--  Area -- 
SELECT TOP 1 @AreaRowIdConsignee = row_id
FROM TBL_AREA
WHERE LTRIM(RTRIM(name)) = LTRIM(RTRIM(@Consignee_District));
PRINT 'AreaRowId (Before Insert) = ' + ISNULL(CAST(@AreaRowIdConsignee AS NVARCHAR(20)), 'NULL');

IF @AreaRowIdConsignee IS NULL
BEGIN
    PRINT 'DEBUG: Consignee Address Length Check';
    SELECT LEN(@Consignee_District) AS [Length], @Consignee_District AS [Value];

    SET @AreaRowIdConsignee = NEXT VALUE FOR seq_TBL_area;
	 PRINT 'DEBUG: Before inserting into TBL_AREA (Consignee)';
    INSERT INTO TBL_AREA (row_id, name, pincode, createdate)
    VALUES (@AreaRowIdConsignee, @Consignee_District, @Consignee_PinCode, GETDATE());
END;


IF @ExistConsignee > 0
BEGIN
PRINT 'GSTIN already exists. Fetching existing Consignee RowId...';
    -- GSTIN Found → Get Row_ID
    SELECT TOP 1 @RowIdConsignee = row_id
    FROM TBL_BUS_CUST
    WHERE billing_party_gst_no = @Consignee_GstIn;
	 PRINT 'Existing Consignee RowId = ' + CAST(@RowIdConsignee AS NVARCHAR(20));
END
Else
BEGIN
   --  GSTIN not found → Insert new Consignee
PRINT 'GSTIN not found. Creating new Consignee...';

 --First get Country row id (Default India)
	SELECT TOP 1 @CountryRowIdConsignee = row_id FROM TBL_COUNTRY WHERE country_name = 'India';
IF @CountryRowIdConsignee IS NULL
BEGIN
    SET @CountryRowIdConsignee = NEXT VALUE FOR seq_country;
    INSERT INTO TBL_COUNTRY (row_id, country_name) VALUES (@CountryRowIdConsignee, 'India');
END;

--  Find State by state_code
SELECT TOP 1 @StateRowIdConsignee = row_id
FROM TBL_STATE
WHERE state_code = @Consignee_StateCode;

--  If state not found, insert using state_code (Name can be NULL or code)
IF @StateRowIdConsignee IS NULL
BEGIN
    SET @StateRowIdConsignee = NEXT VALUE FOR seq_state;
	PRINT 'DEBUG: Before inserting into TBL_STATE (Consignee)';
    INSERT INTO TBL_STATE (row_id, state_code, state_name, state2country)
    VALUES (@StateRowIdConsignee, @Consignee_StateCode, @Consignee_StateCode, @CountryRowIdConsignee);
END;

--  District
SELECT TOP 1 @DistrictRowIdConsignee = row_id
FROM TBL_DISTRICT
WHERE LTRIM(RTRIM(district_name)) = LTRIM(RTRIM(@Consignee_District));

IF @DistrictRowIdConsignee IS NULL
BEGIN
    SET @DistrictRowIdConsignee = NEXT VALUE FOR seq_TBL_District;
	PRINT 'DEBUG: Before inserting into TBL_DISTRICT (Consignee)';
    INSERT INTO TBL_DISTRICT (row_id, district_name, district2state)
    VALUES (@DistrictRowIdConsignee, @Consignee_District, @StateRowIdConsignee);
END;

--City lookup using the same name as district (since JSON does not send city separately)
SELECT TOP 1 @CityRowIdConsignee = row_id
FROM TBL_CITY
WHERE LTRIM(RTRIM(city_name)) = LTRIM(RTRIM(@Consignee_District));

IF @CityRowIdConsignee IS NULL
BEGIN
    SET @CityRowIdConsignee = NEXT VALUE FOR seq_TBL_CITY;
	PRINT 'DEBUG: Before inserting into TBL_CITY (Consignee)';
    INSERT INTO TBL_CITY (row_id, city_name, city2district, pincode)
    VALUES (@CityRowIdConsignee, @Consignee_District, @DistrictRowIdConsignee, @Consignee_PinCode);
END;

DECLARE @NewConsigneeRowId INT;
SELECT @NewConsigneeRowId = NEXT VALUE FOR seq_bus_cust;
PRINT 'Creating new Consignee RowId = ' + CAST(@NewConsigneeRowId AS NVARCHAR(20));

 -- Insert into tbl_address (Check if exists)
DECLARE @AddressRowIdConsignee BIGINT;
SELECT TOP 1 @AddressRowIdConsignee = row_id
FROM tbl_address
WHERE LTRIM(RTRIM(line1)) = LTRIM(RTRIM(@Consignee_Address1))
  AND ISNULL(LTRIM(RTRIM(line2)), '') = ISNULL(LTRIM(RTRIM(@Consignee_Address2)), '')
  AND pincode = @Consignee_PinCode
  AND address2state = @StateRowIdConsignee
  AND address2district = @DistrictRowIdConsignee
  AND address2area = @AreaRowIdConsignee
  And party2bus_cust = @NewConsigneeRowId
  AND address2country = @CountryRowIdConsignee;
  PRINT 'AddressRowId (Before Insert) = ' + ISNULL(CAST(@AddressRowIdConsignee AS NVARCHAR(20)), 'NULL');
	-- Not Found, Insert New Address

	IF @AddressRowIdConsignee IS NULL
BEGIN
    SET @AddressRowIdConsignee = NEXT VALUE FOR seq_address;
	 PRINT 'DEBUG: Before inserting into TBL_ADDRESS (Consignee)';
    INSERT INTO TBL_ADDRESS
      (row_id, line1, line2, pincode, address2state, address2country, address2district, address2area,party2bus_cust)
    VALUES
      (@AddressRowIdConsignee, @Consignee_Address1, @Consignee_Address2, @Consignee_PinCode,
       @StateRowIdConsignee, @CountryRowIdConsignee, @DistrictRowIdConsignee, @AreaRowIdConsignee,@NewConsigneeRowId);
	   PRINT 'Inserted new Address with RowId = ' + CAST(@AddressRowIdConsignee AS NVARCHAR(20));
END;

SET @RowIdConsignee = @NewConsigneeRowId;

-- Insert into TBL_BUS_CUST
PRINT 'DEBUG: Before inserting into TBL_BUS_CUST (Consignee)';
INSERT INTO TBL_BUS_CUST (row_id, cust_name, bc2primary_addr, [createdate ], billing_party_gst_no, bc_type2app_elm,bc_status2app_elm)
VALUES (@NewConsigneeRowId, @Consignee_Name, @AddressRowIdConsignee, GETDATE(), @Consignee_GstIn,268435516,268435547);
PRINT 'Inserted new Consignee (' + @Consignee_Name + ') with RowId = ' + CAST(@NewConsigneeRowId AS NVARCHAR(20));

End;
	-- FINAL CONSIGNEE MAPPING FOR CN PAGE

DECLARE @ConsigneeCode INT;

IF @ExistConsignee > 0
    SET @ConsigneeCode = @RowIdConsignee;
ELSE
    SET @ConsigneeCode = @NewConsigneeRowId;

  IF @ConsigneeCode IS NULL
    SET @ConsigneeCode = 0;

	--  Fetch Consignee Name for UI Combo-box binding
DECLARE @ConsigneeNameText NVARCHAR(200) = '';

SELECT TOP 1 @ConsigneeNameText = cust_name
FROM TBL_BUS_CUST
WHERE row_id = @ConsigneeCode;

DECLARE @FromLocation BIGINT = 0,
        @FromLocationText NVARCHAR(500) = '',
        @ToLocation BIGINT = 0,
        @ToLocationText NVARCHAR(500) = '';

		-- Map Area for Consignor (FROM Location) --
IF @AreaRowId IS NOT NULL AND @AreaRowId > 0
BEGIN
    SET @FromLocation = @AreaRowId;
	SET @FromLocationText = ISNULL(@AreaName, '');
    --SELECT TOP 1 @FromLocationText = name
    --FROM TBL_AREA
    --WHERE row_id = @AreaRowId;
END
ELSE
BEGIN
    SET @FromLocation = 0;
    SET @FromLocationText = '';
END
--  Map Area for Consignee (TO Location)
IF @AreaRowIdConsignee IS NOT NULL AND @AreaRowIdConsignee > 0
BEGIN
    SET @ToLocation = @AreaRowIdConsignee;

    SELECT TOP 1 @ToLocationText = name
    FROM TBL_AREA
    WHERE row_id = @AreaRowIdConsignee;
END
    
	-- CONSIGNEE data processing end -- 
	  --Create detail temp table (drop if exists)--
IF OBJECT_ID('tempdb..#ConsignmentDetail') IS NOT NULL DROP TABLE #ConsignmentDetail;

CREATE TABLE #ConsignmentDetail (
    RowId BIGINT IDENTITY(1,1) PRIMARY KEY,
    PartDsc NVARCHAR(500),
    PartQty DECIMAL(18,2),
    Invoice_No NVARCHAR(500) NULL,
    Invoice_Value DECIMAL(18,2) NULL --,
	--PackingType_Code NVARCHAR(500),
	--PackingType_Text NVARCHAR(500)
);

-- convert invoice docNo to INT if possible
DECLARE @InvoiceNo NVARCHAR(50) = @docNo;
DECLARE @InvoiceValue DECIMAL(18,2) = TRY_CAST(@InvoicValue AS DECIMAL(18,2));

-- Insert items from #EwayItem into #ConsignmentDetail
INSERT INTO #ConsignmentDetail (PartDsc, PartQty, Invoice_No, Invoice_Value )--,PackingType_Code,PackingType_Text)
SELECT
    productDesc AS ItemDescription,
    ISNULL(quantity, 0) AS Pieces,
    @InvoiceNo AS InvoiceNo,
    ISNULL(taxableAmount, 0) AS InvoiceAmount --,
	--@PackingType_Code as PackingType_Code ,
	--@PackingType_Text as PackingType_Text
FROM #EwayItem;


SELECT 
	@ewbNo as eway_bill_no,
    ISNULL(@ConsignorCode, 0) AS Consignor_Code,
    ISNULL(@ConsignorNameText, '') AS Consignor_Text,
	Isnull(@Consignor_GstIn, '') As ConsignorGstNo,
    ISNULL(@FromLocation, 0) AS CollectionArea_Code,        
    ISNULL(@FromLocationText, '') AS CollectionArea_Text, 
    @Consignor_FullAddress AS Consignor_Address,
    @Consignee_FullAddress AS Consignee_Address,
    ISNULL(@ConsigneeCode, 0) AS Consignee_Code,
    ISNULL(@ConsigneeNameText, '') AS Consignee_Text,
	Isnull(@Consignee_GstIn, '') As ConsigneeGstNo,
    ISNULL(@ToLocation, 0) AS DeliveryArea_Code,            
    ISNULL(@ToLocationText, '') AS DeliveryArea_Text;


-- optional debug line
PRINT 'CN Details data';

SELECT
    RowId,
	@ewbNo as eway_bill_no,
	@ValidUpto as eway_bill_validupto,
    ISNULL(PartDsc, '') AS item_desc,
    ISNULL(PartQty, 0) AS pieces,
    ISNULL(Invoice_No, 0) AS invoice_no,
   CAST(ISNULL(Invoice_Value, 0) AS FLOAT) AS invoice_amt,
   '268435560' as PackingType_Code,
   'Boxes' as PackingType_Text
FROM #ConsignmentDetail;

PRINT 'Detail lines prepared';

END;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_getLrEntityGraph') is not null drop function dbo.[lgt_sp_getLrEntityGraph];
go
-- lgt_sp_getLrEntityGraph 2093936785
CREATE procedure [dbo].[lgt_sp_getLrEntityGraph](                                
 @nEntityRowId int = null                              
)                                
as                                
begin try            
        
     declare @sEntityId varchar(100) = null,                                
 @nLoginBranchRowId int = null,                                
 @nLoginBusAccRowId int = null,                                
 @sLoginUserId varchar(50) = 'RCPL'          
                        
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                
                                 
 declare @lIsLrEntryEditable bit = 0, @IsSuperUser bit = 0, @lIsLrOpsStatusBooking bit = 0;                                 
 declare @nLrPrintedCount int = 0, @lIsDoublePrintPrevented bit = 0,  @lIsLrEntryPrintable bit = 0;                                 
 declare @nBookingStatusRowId int = (select row_id from tbl_app_list_elm with(nolock) where elm_ref = 'BOOKING');                                
 declare @nBookingProcessRowId int = (                                
   select b.row_id                                
   from tbl_app_list_elm b with(nolock), tbl_app_list a  with(nolock)                               
   where b.list_elm2app_list = a.row_id                                
   and   a.list_ref = 'LR_BUSINESS_PROCESS'                                
   and   b.elm_ref = 'BOOKING_BP'                                
  );                                   
                                 
 declare @dChallanAmount float = null, @IsChallanPrepared bit = 0, @IsGdmPrepared bit = 0;                                
                                 
 declare @IsWalkinConsignor bit = 0, @IsWalkinConsignee bit = 0, @sWalkinConsignor varchar(100) = null, @sWalkinConsignee varchar(100) = null;                                
 declare @sWalkinConsignorPincode varchar(6) = '', @sWalkinConsigneePincode varchar(6) = '';                                
                               
 declare @sPrintUrl varchar(100)='';                              
 select @sPrintUrl= def_value from [dbo].[TBL_APP_CONFIG_VAR] with(nolock) where var_name ='JWF_LR_PRINT_URL'                              
                               
 set @nEntityRowId = isNull(@nEntityRowId, 0);                                
 set @sEntityId = isNull(@sEntityId, '');                                
                                 
 --/* Check values of both parameters before continue */                                
 --if (@nEntityRowId < 1) and (len(@sEntityId) < 4) goto Normal_Or_Error_Exit;                                 
 --if (@nEntityRowId < 1) and (len(@sEntityId) > 4) select @nEntityRowId = row_id from tbl_lr_head where lr_id = @sEntityId;                              
                                 
 --/* Either header row id sent by caller or got it proper from LR id, then control will fall down to normal execution */                                
 --  if @nEntityRowId < 1 goto Normal_Or_Error_Exit;                                
                                 
  if (@nLoginBusAccRowId is null)                                
   select top 1 @nLoginBusAccRowId = row_id from tbl_bus_acc with(nolock) order by row_id;                                
                                
/* Pradeeep 28/02/2018 If GC Entry has cancelled status it is read only any way */                                    
 if exists (                                    
  select 1                                     
  from tbl_lr_head a with(nolock), tbl_app_list_elm b  with(nolock)                                   
  where a.lr_ops_status2app_elm = b.row_id                                    
  and   a.row_id = @nEntityRowId                                    
  and   b.elm_ref in ( 'CANCELLED' , 'DELIVERED' )                            
 ) begin                                    
  set @lIsLrEntryEditable = 0;                                   
 -- goto Fetch_LR_Entry;                
 end
 else begin  set @lIsLrEntryEditable = 1; end
 print '@IsChallanPrepared';
 print @IsChallanPrepared;
 if exists (                                    
  select 1                                     
  from tbl_lr_head a with(nolock), tbl_app_list_elm b  with(nolock)                                   
  where a.lr_billing_status2app_elm = b.row_id                                    
  and   a.row_id = @nEntityRowId                                    
  and   b.elm_ref in ( 'BILL_CLOSED' )                            
 ) begin                                    
  set @IsChallanPrepared = 1;                                   
  goto Fetch_LR_Entry;                
 end; 
    print '@IsChallanPrepared';
 print @IsChallanPrepared;                            
 /* Get GC editable parameter values (ChallanAmount, IsChallanPrepared, IsGdmPrepared, IsSuperUser) */                                
 select @dChallanAmount = sum(c.total_amount)                                
 from tbl_lr_head a with(nolock), tbl_lr_charges b with(nolock), tbl_challen_head c  with(nolock)                               
 where b.lr_chrg_item2lr_head = a.row_id                                
 and   isnull(b.lr_chrg_challan2challen,0) = c.row_id                                
 and   a.row_id = @nEntityRowId;                                
                                
 set @dChallanAmount = isNull(@dChallanAmount, -1);                                 
                                
 select @IsChallanPrepared = case                                 
  when (@dChallanAmount < 0) then 0                                
  else 1                                
 end;                                 
    print '@IsChallanPrepared';
 print @IsChallanPrepared;                             
 select @IsGdmPrepared = COUNT(*)                                
 from tbl_lr_head a with(nolock) join  tbl_lhs_det c  with(nolock)                               
 on   c.row_id2lr_head = a.row_id                                
 where   a.row_id = @nEntityRowId;                                
                                
 --/* Value of access class must be found and should be 0 - else (a) found with 1 and (b) not found = means not super user */                                
 --select @IsSuperUser = (                                
 -- select cast(b.def_value as int)                                
 -- from tbl_app_config_var a with(nolock), tbl_config_var_access_cls b with(nolock), tbl_access_class c  with(nolock)                               
 -- where b.shared_var2app_cfg_var = a.row_id                                
 -- and   b.shared2access_cls = c.row_id                                
 -- and   c.row_id = (select user2access_cls from tbl_user where upper(login_id) = upper(@sLoginUserId))                                
 -- and   upper(a.var_name) = 'LOCK_EDIT_AFTER_PRINT'                                
 -- );                                 
 --set @IsSuperUser = isNull(@IsSuperUser, 1);                                   
                                 
 --select @IsSuperUser = case                                
 -- when @IsSuperUser = 0 then 1                                
 -- when @IsSuperUser = 1 then 0                                
 --end;                                  
       print 'challan amount  ' + cast(@dChallanAmount as varchar)                          
 /* Codition 01 - Decision reached LR not editable (as challans prepared with challan amount > 0)  */                                   
 if (@dChallanAmount > 0) goto Fetch_LR_Entry;                                 
                                 
 /* Codition 02 - Decision reached LR not editable (as challans prepared with challan amount > 0)  */                                   
 --select @lIsLrEntryEditable = (                                
 -- select                                 
 --  case                                 
 --   when @dChallanAmount > 0 then 0                                
 --   when @dChallanAmount <= 0 then 1                                
 --  end                                
 --);                                  
 --if (@lIsLrEntryEditable < 1) 
 goto Fetch_LR_Entry;                                
                                 
                           
                                
 /* Codition 04 - Decision reached eiather of Gdm and challan prepared and not super user LR not editable */                                
 --if ( (@IsGdmPrepared > 0) or (@IsChallanPrepared > 0)) and (@IsSuperUser < 1) begin                                
 -- set @lIsLrEntryEditable = 0;                                
 -- goto Fetch_LR_Entry;                                
 --end;                                
   /* Codition 03 - Decision reached as Gdm and challan both not prepared LR editable (for any user) */                                
 --if ( (@IsGdmPrepared < 1) and (@IsChallanPrepared < 1) ) begin                                
 --if ((@IsChallanPrepared < 1) ) begin                                
 -- set @lIsLrEntryEditable = 1;                                
 -- goto Fetch_LR_Entry;                                
 --end;               
                               
 /* Codition 05 - Decision reached eiather of Gdm and challan prepared and super user LR editable */              
 --if ( (@IsGdmPrepared > 0) or (@IsChallanPrepared > 0)) and (@IsSuperUser > 0) set @lIsLrEntryEditable = 1;                                  
                                  
Fetch_LR_Entry:                                
                                
 set @nLrPrintedCount = (                    
  select max(a.no_of_print)                                
  from tbl_print_status a with(nolock), tbl_lr_head b   with(nolock)                              
  where a._f_row_id = b.row_id                                
  and   b.row_id = @nEntityRowId                                
  and   a._f_obj_id = 20                                
 );                                 
                                
 select @lIsDoublePrintPrevented = (select cast(def_value as bit) from tbl_app_config_var with(nolock) where upper(var_name) = 'PREVENTDOUBLEPRINT');                                
 if (@lIsDoublePrintPrevented > 0) and (@nLrPrintedCount > 0)                                 
  set @lIsLrEntryPrintable = 0                                
 else                                  
  set @lIsLrEntryPrintable = 1;                                   
                                
 select @sWalkinConsignor = walkinconsignor, @sWalkinConsignorPincode = consignor_pincode,                                
  @sWalkinConsignee = walkinconsignee, @sWalkinConsigneePincode = consignee_pincode                                
 from tbl_walkin_party  with(nolock)                               
 where walkinparty2lr_head = @nEntityRowId;                                
                                
 if @@ROWCOUNT > 0 begin                               
  if len(ltrim(rtrim(@sWalkinConsignor))) > 0 set @IsWalkinConsignor = 1;                                
  if len(ltrim(rtrim(@sWalkinConsignee))) > 0 set @IsWalkinConsignee = 1;                                
 end;                                
                               
 --set @lIsLrEntryEditable = 1;                                  
                               
if exists ( select 1    from tbl_lr_head a with(nolock), tbl_app_list_elm b  with(nolock)                             
   where a.lr_billing_status2app_elm = b.row_id                              
   and   a.row_id = @nEntityRowId                              
   and   b.elm_ref in( 'READY_FOR_BILLING' ,'APPROVED')                             
 )                        
  begin                              
  set @lIsLrEntryEditable = 0;                                    
 end;                         
                          
 /* Get LR header */                                
 select a.row_id,a.consignor_gst_no,a.consignee_gst_no,a.iscnManual ,a.lr_id,a.reference_no, a.creation_dt,a.lr_head2fleet_lhs_head,a.entry_date,
 1 as IsLrEntryEditable, --@lIsLrEntryEditable
 @lIsLrEntryPrintable as IsLrEntryPrintable,                                
 1 as IsChallanPrepared, -- @IsChallanPrepared
  @IsGdmPrepared as IsGdmPrepared, 
  --('https://tmsin2.fmlogistic.in/jwf/Reports/PrintView.aspx?report=LR_PRINT&param=LR_NO-'+a.lr_id) as  LrPrintUrl,  --+'&user=rcpl' 
  --('https://tmsin2.fmlogistic.in/jwf/Reports/PrintView.aspx?report=LR_PRINT_Export&param=LR_NO-'+a.lr_id) as LrExportPrintUrl,
 -- ('https://tmsin2.fmlogistic.in/jwf/Reports/PrintView.aspx?report=NEBARCODE_STIKER_PRINT&param=lr_id-'+a.lr_id) as LrLabelPrintUrl,
  cast(2 as tinyint) as ContractExecuteStage, a.quatation_no,                                
  a.createdDate, a.grand_total, a.lr_stationary_id, a.cust_lr_id, a.invoice_value, a.invoice_no,                                 
  a.lr_total_qty, a.lr_total_weight, a.esugamno, a.remarks, a.foc,a.ConsigneeMobileNo,a.gender,a.firstName,a.lastName,a.mobileNo,
  a.emailAddr,a.fromAddr,a.fromlandmark,a.toAddr,a.tolandmark,a.tomobile_no,a.declaration,a.packingSlip,a.gst_amt,
  a.booking_category,a.receiver_name,a.EwayBill_Response,a.IsFreightUpToBranch,a.IsLTTL,a.IsPrintWtoutChrg,a.App_Booking,
  a.ReturnGCRowId,a.local_tempo_no,a.TempoCellNo,a.chequeNo,a.PolicyNo,
  a.cheque_dt,a.TransactionID,a.TDSPercentage,a.OtherChargeDesc,a.PolicyValidupToDate,
  a.reference_no, a.challan_no, a.challan_date,a.consignor_name,a.consignee_name,a.Directory,a.ConsignorMobileNo,                               
    a.lr_franchise2bus_cust as FranchiseAgent_Code,a.billing_party_gst_no  ,                           
     (select top 1 cust_name from tbl_bus_cust with(nolock) where row_id = a.lr_franchise2bus_cust) as FranchiseAgent_Text,                                
  a.is_cod, a.cod_amount, a.reporting_date, cast(isnull(a.cc_attach,0) as bit) as cc_attach, a.is_pod_created, a.isviewedinloadingsheet, a.ser_tax,                                 
  a.pvtremarks, a.specail_instruction, a.innerqty, null as airdet, cast(isnull(a.self,0) as bit) as self,a.is_freegc,is_reverse_gc,is_ewayno_exempted,eway_bill_no,  
  a.lr_freightupto2branch as FreightUpToBranch_Code,
  (select top 1 branch_name from TBL_BRANCH with (nolock) where row_id = a.lr_freightupto2branch) as FreightUpToBranch_Text,
  a.lr_head2challan as ChallanId_Code,                                
   (select top 1 challen_id from tbl_challen_head with(nolock) where row_id = a.lr_head2challan) as ChallanId_Text,
   a.lr_bank2ledger as BankName_Code,
   (Select top 1 sub_name from TBL_LEDGERS with (nolock) where row_id = a.lr_bank2ledger) as BankName_Text,
  a.lr_create2user as UserCreated_Code,                                 
   (select top 1 login_id from tbl_user with(nolock) where row_id = a.lr_create2user) as UserCreated_Text,                                
  a.lr_coll_typ2coll_typ as CollectionType_Code,                                 
   dbo.jwf_fn_getAppListElm_Name(a.lr_coll_typ2coll_typ) as CollectionType_Text,                                
  a.lr_cor2bc_cust as Consignor_Code,                                 
   (select top 1 cust_name from tbl_bus_cust with(nolock) where row_id = a.lr_cor2bc_cust) as Consignor_Text,                                
  @IsWalkinConsignor as IsWalkinConsignor, @sWalkinConsignor as WalkinConsignor, @sWalkinConsignorPincode as WalkinConsignorPincode,                                
  @IsWalkinConsignee as IsWalkinConsignee, @sWalkinConsignee as WalkinConsignee, @sWalkinConsigneePincode as WalkinConsigneePincode,                                  
  a.lr_con2bc_cust as Consignee_Code,                                
   (select top 1 cust_name from tbl_bus_cust with(nolock) where row_id = a.lr_con2bc_cust) as Consignee_Text,                                
  a.lr_billingparty2bc_cust as BillingParty_Code,                 
   (select top 1 cust_name from tbl_bus_cust with(nolock) where row_id = a.lr_billingparty2bc_cust) as BillingParty_Text,                                
   (select top 1 billing_party_gst_no from tbl_bus_cust with(nolock) where row_id = a.lr_cor2bc_cust) as ConsignorGstNo,                                   
   (select top 1 billing_party_gst_no from tbl_bus_cust with(nolock) where row_id = a.lr_con2bc_cust) as ConsigneeGstNo,                                   
   (select top 1 billing_party_gst_no from tbl_bus_cust with(nolock) where row_id = a.lr_billingparty2bc_cust) as BillingPartyGstNo,                                   
  a.lr_frm2branch as FromBranch_Code,                                
   (select top 1 branch_name from tbl_branch with(nolock) where row_id = a.lr_frm2branch) as FromBranch_Text,                                
  (                                
   select top 1 address.address2state                                
   from tbl_branch branch, tbl_address address                                
   where branch.row_id = a.lr_frm2branch                                
   and   branch.br_primary_add2address = address.row_id                                
  ) as FromBranchStateRowId,                                 
  a.lr_to2branch as ToBranch_Code,                                
   (select top 1 branch_name from tbl_branch with(nolock) where row_id = a.lr_to2branch) as ToBranch_Text,                          
  (                                
   select top 1 address.address2state                                
   from tbl_branch branch with(nolock), tbl_address address  with(nolock)                               
   where branch.row_id = a.lr_to2branch                                
   and   branch.br_primary_add2address = address.row_id                                
  ) as ToBranchStateRowId,                                    
  a.lr_del_area2area as DeliveryArea_Code,                                
   (select top 1 name from tbl_area with(nolock) where row_id = a.lr_del_area2area) as DeliveryArea_Text,                                
  a.lr_colled_at2area as CollectionArea_Code,                                
   (select top 1 name from tbl_area with(nolock) where row_id = a.lr_colled_at2area)  as CollectionArea_Text,                                
  a.lr_created_at2branch as CreatedByBranch_Code,                                
   (select top 1 name from tbl_area with(nolock) where row_id = a.lr_created_at2branch) as CreatedByBranch_Text,                                
  a.lr_chrg2chrg_tmpl as ChargeTmpl_Code,                                
  (select top 1 tml_id from tbl_chrg_tmpl_def with(nolock) where row_id = a.lr_created_at2branch) as ChargeTmpl_text,
  a.lr_risk_type2app_elm as RiskType_Code,
  (Select top 1 name from TBL_APP_LIST_ELM with (nolock) where row_id = a.lr_risk_type2app_elm) as RiskType_Text,
  a.GSTNoStatus2app_elm as GSTNoStatus_Code,
  (Select top 1 name from TBL_APP_LIST_ELM with (nolock) where row_id = a.GSTNoStatus2app_elm) as GSTNoStatus_Text,
  a.lr_city2city as City_Code,
  (Select top 1 city_name from tbl_city with (nolock) where row_id = a.lr_city2city) as City_Text,
  a.lr_taxed2tax_tmpl as TaxTmpl_Code,                                
   (select top 1 tml_id from tbl_taxes_tmpl_def with(nolock) where row_id = a.lr_taxed2tax_tmpl) as TaxTmpl_Text,                                
  a.lr_vehicle_type2app_elm as VehicleType_Code,                                
   (select top 1 type_id from tbl_vehicle_type  with(nolock) where row_id = a.lr_vehicle_type2app_elm) as VehicleType_Text,            a.lr_del_typ2app_elm as DeliveryType_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_del_typ2app_elm) as DeliveryType_Text,                                
  a.lr_ops_status2app_elm as OperationalStatus_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_ops_status2app_elm) as OperationalStatus_Text,                                
  a.lr_type2app_elm as LrType_Code,                             
   dbo.jwf_fn_getAppListElm_Name(a.lr_type2app_elm) as LrType_Text,                                 
  a.lr_current_br2site as CurrentBranch_Code,                                
   (select top 1 branch_name from tbl_branch with(nolock) where row_id = a.lr_current_br2site) as CurrentBranch_Text,                                
  a.lr_payment_type2app_elm as PaymentType_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_payment_type2app_elm) as PaymentType_Text, 
   a.lr_payment_mode2app_elm as ModeOfPayment_Code,
   (select top 1 name from TBL_APP_LIST_ELM with(nolock) where row_id = a.lr_payment_mode2app_elm) as ModeOfPayment_Text,
  a.lr_created_for2account as CreatedForAccount_Code,                                
   (select top 1 name from tbl_bus_acc  with(nolock) where row_id = a.lr_created_for2account) as CreatedForAccount_Text,                                 
  a.lr_route2route_master as Route_Code,                                
   (select top 1 route_name from tbl_route_master with(nolock) where row_id = a.lr_route2route_master) as Route_Text,                                
  a.lr_billing_status2app_elm as BillingStatus_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_billing_status2app_elm) as BillingStatus_Text,                                
  a.lr_created2bus_dept as CreatedForBusDept_Code,                                
   (select top 1 name from tbl_bus_dept with(nolock) where row_id = a.lr_created2bus_dept) as CreatedForBusDept_Text,                                
  a.lr_coll_status2app_elm as CollectionStatus_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_coll_status2app_elm) as CollectionStatus_Text,                                
  a.lr_coll_addr2adderss as CollectionAddress_Code,                                
   --(select totaladdress from avw_address with(nolock) where row_id = a.lr_coll_addr2adderss) as CollectionAddress_Text, 
      (SELECT TOP 1 ISNULL(line1, '') + ' ' + ISNULL(line2, '') FROM TBL_ADDRESS  WHERE row_id = a.lr_coll_addr2adderss) AS CollectionAddress_Text,
  a.lr_del_addr2address as DeliveryAddress_Code,                                
   --(select totaladdress from avw_address with(nolock) where row_id = a.lr_del_addr2address ) as DeliveryAddress_Text,    
   (SELECT TOP 1 ISNULL(line1, '') + ' ' + ISNULL(line2, '') FROM TBL_ADDRESS  WHERE row_id = a.lr_del_addr2address) AS DeliveryAddress_Text,
  a.lr_state2app_elm as LrState_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_state2app_elm) as LrState_Text,                                
  a.billing_station2branch as BillingStationBranch_Code,                                
   (select top 1 branch_name from tbl_branch with(nolock) where row_id = a.billing_station2branch) as BillingStationBranch_Text,                                
  a.stax_applicable_to2app_elm as ServiceTaxPayableBy_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.stax_applicable_to2app_elm) as ServiceTaxPayableBy_Text,            
  a.insurance_by2app_elm as InsuranceBy_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.insurance_by2app_elm) as InsuranceBy_Text,                                
  a.insured_by2app_elm as InsuranceCompany_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.insured_by2app_elm) as InsuranceCompany_Text,                                
  a.lr_cntct2contact as Contact_Code,                                
   (select top 1 salutation + ' ' + fname + ' ' + lname from tbl_contact with(nolock) where row_id = a.lr_cntct2contact) as Contact_Text,                                
  a.lr_vehicle2vehicle as VehicleNo_Code, parking_id,                                  
   (select top 1 rto_no from tbl_vehicle_master with(nolock) where row_id = a.lr_vehicle2vehicle) as VehicleNo_Text,                                
  a.lr_payable2app_elm as PayableBy_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_payable2app_elm) as PayableBy_Text,              
  a.lr_gdn2branch as GowdownBranch_Code,                                
   (select top 1 branch_name from tbl_branch with(nolock) where row_id = a.lr_gdn2branch) as GowdownBranch_Text,                                
  a.lr_cc_type2app_elm as CCType_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_cc_type2app_elm) as CCType_Text,                                
  a.lr_tocity as ToCity_Code,                                
   (select top 1 city_name from tbl_city with(nolock) where row_id = a.lr_tocity) as ToCity_Text,                             
  a.lr_reciptmode2app_elm as ReceiptMode_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_reciptmode2app_elm) as ReceiptMode_Text,                                
  a.lr_transmode2app_elm as TransportMode_Code,                                
   dbo.jwf_fn_getAppListElm_Name(a.lr_transmode2app_elm) as TransportMode_Text,                                
  cast(a.specail_instruction as int) as ModificationReason_Code,                                 
   (                                
    select y.reason                                
    from tbl_reason_details x with(nolock), tbl_reason_master y with(nolock), tbl_document_types z  with(nolock)                               
    where x.reason_det2reasonhead = y.row_id                                
    and   x.reason_det2doctype = z.row_id                                
    and   x.row_id = cast(a.specail_instruction as int)                                 
    and   upper(z.doc_type) = 'LR'                                
   ) as ModificationReason_Text,                                
  a.lr_delat_addres                                
  , a.shipment_number                                
  --, a.parent2lr_head as ParentId_Code                              
  --,'' as ParentId_Text                              
                              
  , a.indentid2Indent_Head --as IndentId_Code                              
  ,cast(null as varchar(100)) as IndentNo /* indent removed for this client */                               
     ,a.pod_station as pod_station_Code, (select top 1 branch_name from tbl_branch where row_id = a.pod_station) as pod_station_Text
   ,a.location2location as Location_Code                                
  ,  (select top 1 c.[location] from tbl_location c with(nolock) where c.row_id  =a.location2location) as Location_Text                               
                                
   ,a.business_unit2business_unit as BusinessUnit_Code                                
  ,  (select top 1 c.[business_unit] from tbl_business_unit c with(nolock) where c.row_id  =a.business_unit2business_unit) as BusinessUnit_Text                                  
  ,a.cargo_ready_date                              
  , a.transporter2bus_cust as Transporter_Code,                                    
     (select top 1 cust_name from tbl_bus_cust with(nolock) where row_id = a.transporter2bus_cust) as Transporter_Text                               
                              
   ,a.tarrif_type2App_elm as TarrifType_Code                                 
   ,dbo.jwf_fn_getAppListElm_Name(a.tarrif_type2App_elm) as TarrifType_Text                                
                              
     ,a.movement_type2App_elm as MovementType_Code,                                     
   dbo.jwf_fn_getAppListElm_Name(a.movement_type2App_elm) as MovementType_Text                               
   ,a.expected_collection_date                                
    , a.customer2bus_cust as Customer_Code                                  
   ,(select top 1 cust_name from tbl_bus_cust with(nolock) where row_id = a.customer2bus_cust) as Customer_Text                              
    , a.threepl2bus_cust as ThreePL_Code                                
   ,(select top 1 cust_name from tbl_bus_cust with(nolock) where row_id = a.threepl2bus_cust) as ThreePL_Text                              
  , a.[route], a.distance                              
  ,(@sPrintUrl+'/LRPrint/FrmLrStationary.aspx?ID='+ a.lr_id + '&user='+@sLoginUserId) as PrintUrl                              
    ,isnull(is_express,0) as is_express ,isnull(is_express_transporter,0) as is_express_transporter                          
 ,(select  (fname +' '+ mname + ' ' + Lname)  from tbl_contact with(nolock)  where row_id = a.buyer2contact) as Buyer_Text                              
  , a.buyer2contact as Buyer_Code                                
  ,a.revised_schedule_date                            
  ,a.other_charge_remark                      
  ,a.TotalActual_CBM                        
  ,isnull(a.is_autolr,0) is_autolr                   
  ,cast(null as datetime) as ActualCollectionDate /* indent removed for this client */                
  ,cast(null as datetime) as ActualDeliveryDate, /* indent removed for this client */
  a.driver_name,
  a.driver_contact,
  a.createdBy,a.updatedBy,cast(null as varchar(100)) as Indent_id,
  a.inward_id2inward_head
                  
 from tbl_lr_head a  with(nolock) /* indent removed for this client */                           
 where a.row_id = @nEntityRowId ;                                 
                                
 /* Get LR charges */                                                          
 WITH FilteredCharges AS (

    -- ?? ACTUAL LR CHARGES (latest edited only)
    SELECT
        row_id,
        lr_chrg_item2lr_head,
        amount,
        paid_dt,
        ChargeCode,
        ChargeHead_Code,
        ChargeHead_Text,
        ChargeBusinessProcess_Code,
        ChargeBusinessProcess_Text,
        BusinessProcessOwner_Code,
        BusinessProcessOwner_Text,
        createdate,
        updatedate
    FROM (
        SELECT                                 
            lr_charges.row_id, 
            lr_charges.lr_chrg_item2lr_head,                                
            lr_charges.amount, 
            lr_charges.paid_dt,                                

            RIGHT(ch.chrg_code,3) AS ChargeCode,                                    
            lr_charges.lr_chrg_hd2chrg_hd AS ChargeHead_Code,                                
            ch.title AS ChargeHead_Text,   

            '268435565' AS ChargeBusinessProcess_Code,     
            'Booking'   AS ChargeBusinessProcess_Text,   

            lr_charges.lr_chrg_bp_owner2branch AS BusinessProcessOwner_Code,                                   
            br.branch_name AS BusinessProcessOwner_Text,                                

            lr_charges.createdate,                                
            lr_charges.updatedate,    

            ROW_NUMBER() OVER (
                PARTITION BY lr_charges.lr_chrg_hd2chrg_hd
                ORDER BY lr_charges.updatedate DESC, lr_charges.createdate DESC
            ) AS rn

        FROM tbl_lr_charges lr_charges
        JOIN tbl_chrg_head ch WITH (NOLOCK)
            ON ch.row_id = lr_charges.lr_chrg_hd2chrg_hd
        LEFT JOIN tbl_branch br WITH (NOLOCK)
            ON br.row_id = lr_charges.lr_chrg_bp_owner2branch

        WHERE ch.title NOT IN ('S tax', 'CGST', 'SGST', 'IGST', 'UGST')
          AND lr_charges.lr_chrg_item2lr_head = @nEntityRowId                                
          AND lr_charges.lr_chrg_bp2app_elm = @nBookingProcessRowId    
    ) x
    WHERE rn = 1
  
   
 
 union all                                
  select cast((row_number() over(order by b.chrg_tmpl_det2chrg_head asc)) as int) * -1 as row_id, @nEntityRowId lr_chrg_item2lr_head,                     
   null as amount, null as paid_dt,                                
   right(c.chrg_code,3) as ChargeCode,                                
   b.chrg_tmpl_det2chrg_head as ChargeHead_Code, c.title as ChargeHead_Text,                                
   ---1 as ChargeBusinessProcess_Code,   
   --null as ChargeBusinessProcess_Text,   
    '268435565' as ChargeBusinessProcess_Code,  'Booking' as ChargeBusinessProcess_Text,   
   -1 as BusinessProcessOwner_Code,   null as BusinessProcessOwner_Text,                                
   null as createdate, null as updatedate
  from tbl_chrg_tmpl_def a with(nolock), tbl_chrg_tmpl_det b with(nolock), tbl_chrg_head c with(nolock), tbl_bus_acc d  with(nolock)                               
  where c.title not in ('S tax')
  and	b.chrg_tmpl_det2chrg_tmpl_def = a.row_id                                
  and   b.chrg_tmpl_det2chrg_head = c.row_id                                
  and   a.row_id = d.lr_charges2chrg_tmpl                                
  and d.row_id = @nLoginBusAccRowId
      and not exists (
        select 1 
        from tbl_lr_charges lrc with(nolock)
        join tbl_chrg_head ch with(nolock) on ch.row_id = lrc.lr_chrg_hd2chrg_hd
        where lrc.lr_chrg_item2lr_head = @nEntityRowId
          and lrc.lr_chrg_bp2app_elm = @nBookingProcessRowId
          and (b.chrg_tmpl_det2chrg_head = lrc.lr_chrg_hd2chrg_hd)
  )
	),  OrderedCharges AS (
    SELECT 
        *,
        CASE 
            WHEN ChargeHead_Text = 'FREIGHT' THEN 1
            WHEN ChargeHead_Text = 'B C' THEN 2
            WHEN ChargeHead_Text = 'HANDLING' THEN 3
            WHEN ChargeHead_Text = 'CARTAIGE' THEN 4
            WHEN ChargeHead_Text = 'DOOR DEL' THEN 5
            WHEN ChargeHead_Text = 'OTHERS' THEN 6
            WHEN ChargeHead_Text = 'BULKY' THEN 7
            WHEN ChargeHead_Text = 'CGST' THEN 8
            WHEN ChargeHead_Text = 'SGST' THEN 9
            WHEN ChargeHead_Text = 'IGST' THEN 10
            WHEN ChargeHead_Text = 'UGST' THEN 11
            WHEN ChargeHead_Text = 'COVID CHARGES' THEN 12
            WHEN ChargeHead_Text = 'HAMALI' THEN 13
            WHEN ChargeHead_Text = 'INS CHG' THEN 14
            WHEN ChargeHead_Text = 'RE BK CHG' THEN 15
            WHEN ChargeHead_Text = 'LC CHG' THEN 16
            WHEN ChargeHead_Text = 'B EXPS' THEN 17
            WHEN ChargeHead_Text = 'SUR CHG AOC' THEN 18
            WHEN ChargeHead_Text = 'BALANCE' THEN 19
            WHEN ChargeHead_Text = 'EWB CHG' THEN 20
            ELSE 99
           -- ELSE 99
        END AS SortOrder
    FROM FilteredCharges
)
SELECT * FROM OrderedCharges ORDER BY SortOrder;                               
                                  
 /* Get LR item details */                                
 select lr_dtls.row_id, lr_dtls.lr_details2lr_head,                                
  lr_dtls.item_rate,                                
  lr_dtls.item_qty,                                
  lr_dtls.item_act_wt,                                
  lr_dtls.item_charged_wt,                                
  lr_dtls.invoice_no,                                
  lr_dtls.invoice_amt,                               
  lr_dtls.job_no,                                
  lr_dtls.hawb_no,                                
  lr_dtls.be_no,                                  
  lr_dtls.distance,                                
  lr_dtls.item_length,                                
  lr_dtls.item_height,                                
  lr_dtls.item_width,                                
  lr_dtls.lr_consgmt_charges,                                
  lr_dtls.cntr_coll_chrg,                                
  lr_dtls.cntr_delv_chrg,                                
  lr_dtls.cntr_godwn_chrg,                                
  lr_dtls.item2itemmaster as Part_Code,                                
  lr_dtls.partno as Part_Text,           
  lr_dtls.partno,                                
  lr_dtls.lr_items2app_elm as ItemType_Code,                                
   dbo.jwf_fn_getAppListElm_Name(lr_dtls.lr_items2app_elm) as ItemType_Text, item_desc,                 
  lr_dtls.lr_pkg_type2app_elm as PackingType_Code,                                
   dbo.jwf_fn_getAppListElm_Name(lr_dtls.lr_pkg_type2app_elm) as PackingType_Text,                          
  lr_dtls.lr_gen_units2app_elm as GeneralUnits_Code,                                
   dbo.jwf_fn_getAppListElm_Name(lr_dtls.lr_gen_units2app_elm) as GeneralUnits_Text,                                   
  lr_dtls.invoicedate, lr_dtls.pieces, lr_dtls.edi_no,                                   
  lr_dtls.createdate, lr_dtls.updatedate  ,  lr_dtls.po_no ,                              
  lr_dtls.eway_bill_no, lr_dtls.eway_bill_date, lr_dtls.eway_bill_validupto                      
  ,lr_dtls.Actual_CBM                          
 from tbl_lr_details lr_dtls with(nolock)                                
 where lr_dtls.lr_details2lr_head = @nEntityRowId;                                
                                
Normal_Or_Error_Exit:                                
                                
end try                                
begin catch                                 
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                                
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;           
end catch;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_GetPartyDetailsByGst') is not null drop function dbo.[lgt_sp_GetPartyDetailsByGst];
go
CREATE PROCEDURE lgt_sp_GetPartyDetailsByGst
    @json NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        JSON_VALUE(@json, '$.PartyDetails.gstin')      AS GstCustWise,
        JSON_VALUE(@json, '$.PartyDetails.tradeName')  AS CustName,
        JSON_VALUE(@json, '$.PartyDetails.address1')   AS Line1,
        JSON_VALUE(@json, '$.PartyDetails.address2')   AS Line2,
        JSON_VALUE(@json, '$.PartyDetails.pinCode')    AS PinCode,
        JSON_VALUE(@json, '$.PartyDetails.stateCode')  AS StateCode,
		JSON_VALUE(@json, '$.PartyDetails.txpType')    AS TaxType
END
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_GetSeriesNumber_LR') is not null drop function dbo.[lgt_sp_GetSeriesNumber_LR];
go
/*
	SWAYAMBHUUAT version of lgt_sp_GetSeriesNumber_LR.

	The legacy app is still booking LRs on this database, so CNs saved from the
	Angular / Ionic app must come out of the SAME series, not a second one.
	This reproduces the 'autonum' branch of the legacy Insert_LR_SP exactly:

	  * counter row : tbl_num_sch where src_tbl_id = 20 and des_row_id = branch
	                  and rel_nm = 'lr_frm2branch' (des_tbl_id = 12)
	  * number      : branch_id (3 chars) + zero padding to 12 + current cntr,
	                  e.g. BWD000117922; year + branch_id + cntr once the
	                  counter no longer fits (legacy quirk: year - 1)
	  * then        : cntr = cntr + 1 for that branch's src 20 rows
	  * no row yet  : one is added with cntr = 1, row_id from sp_CreateRowID
	                  tbl_id 66, as the legacy code does

	The counter row is read with updlock, holdlock. The caller
	(lgt_sp_postSaveLrEntity) runs inside the ORM save transaction, so the lock
	is held until commit and a legacy save on the same branch waits instead of
	taking the same number. A number that already exists in tbl_lr_head is
	skipped, never reused.

	Signature unchanged: @LoginBrachID is the CN's lr_created_at2branch.
*/
create procedure dbo.lgt_sp_GetSeriesNumber_LR
	@LoginBrachID int,
	@SeriesNumber varchar(15) output
as
begin
	set nocount on;

	declare @nSerLen int = 12,             -- legacy Insert_LR_SP: set @serLen = 12
	        @sBranchId varchar(3),
	        @nCntr int,
	        @sCntr varchar(10),
	        @nPad int,
	        @sYear char(2),
	        @nNumSchRowId bigint,
	        @nGuard int = 0;

	select @sBranchId = branch_id from tbl_branch with (nolock) where row_id = @LoginBrachID;
	if isnull(ltrim(rtrim(@sBranchId)), '') = ''
	begin
		raiserror('Branch %d has no branch_id; cannot number the LR.', 16, 1, @LoginBrachID);
		return;
	end;

	select @nCntr = cntr
	from tbl_num_sch with (updlock, holdlock)
	where src_tbl_id = 20 and des_row_id = @LoginBrachID and rel_nm = 'lr_frm2branch';

	if isnull(@nCntr, 0) = 0
	begin
		if not exists (select 1 from tbl_num_sch with (updlock, holdlock)
		               where src_tbl_id = 20 and des_tbl_id = 12 and rel_nm = 'lr_frm2branch'
		                 and des_row_id = @LoginBrachID)
		begin
			exec sp_CreateRowID 1, 66, @nNumSchRowId output;
			insert into tbl_num_sch (row_id, src_tbl_id, des_tbl_id, rel_nm, des_row_id, cntr, createdate, updatedate)
			values (@nNumSchRowId, 20, 12, 'lr_frm2branch', @LoginBrachID, 1, getdate(), getdate());
		end;
		set @nCntr = 1;
	end;

	while 1 = 1
	begin
		set @sCntr = ltrim(cast(@nCntr as varchar(10)));
		set @nPad = @nSerLen - (len(@sBranchId) + len(@sCntr));

		if @nPad > 0
			set @SeriesNumber = @sBranchId + replicate('0', @nPad) + @sCntr;
		else
		begin
			set @sYear = cast(right(year(getdate()), 2) - 1 as varchar(2));
			set @SeriesNumber = @sYear + @sBranchId + @sCntr;
		end;
		set @SeriesNumber = substring(ltrim(@SeriesNumber), 1, 12);

		-- consume this number exactly as the legacy code does
		update tbl_num_sch set cntr = cntr + 1, updatedate = getdate()
		where src_tbl_id = 20 and des_row_id = @LoginBrachID;

		if not exists (select 1 from tbl_lr_head with (nolock) where lr_id = @SeriesNumber)
			break;

		set @nGuard = @nGuard + 1;
		if @nGuard >= 1000
		begin
			raiserror('LR number generation skipped 1000 numbers already in use for branch %d.', 16, 1, @LoginBrachID);
			return;
		end;
		set @nCntr = @nCntr + 1;
	end;
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_getSiteBranchesForControllingBranches') is not null drop function dbo.[lgt_sp_getSiteBranchesForControllingBranches];
go

create procedure lgt_sp_getSiteBranchesForControllingBranches(
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000),
	@sReturnAllSiteBranches varchar(1), 
	@sControllingBranchRowIds varchar(max),
	@sLoginUserRowId varchar(15),
	@sFilterUserAssignedBranches varchar(1),
	@sUserAssignedBranchesModelStatus varchar(1)
)   
as
begin 
	declare @nBranchActiveRowId  int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE'),
		@nControllingBranchTypeRowId int = dbo.rwf_fn_getAppListElmRowId('BRANCH_TYPES','CONTROLLING_BRANCH'),
		@lReturnAllSiteBranches bit = cast(@sReturnAllSiteBranches as bit),
		@lFilterUserAssignedBranches bit = cast(@sFilterUserAssignedBranches as bit);
	declare @aControllingBranches table (branch_row_id int primary key);	
	
	declare @aUserBranches table (branch_row_id int primary key, user_row_id int);

	insert into @aUserBranches
	select distinct coreqry.branch_row_id, coreqry.row_id 
	from (
		select site_branch.row_id as branch_row_id, login_user.row_id
		from tbl_user login_user 
			inner join tbl_contact contact on contact.contact_user2user = login_user.row_id 
			inner join tbl_cntct_wrkng_brnch workingbranch on workingbranch.wrkng_cntact2contact = contact.row_id  
			inner join tbl_branch site_branch on site_branch.row_id = workingbranch.wrk_branch2branch 
		where login_user.row_id = cast(@sLoginUserRowId as int)
		and   site_branch.branch_type2app_elm <> @nControllingBranchTypeRowId
	) coreqry;
	
	/* Scenario 1 - Called from page load of report criteria forms, so select all branches but also send is user assigned flag for client side filtering */
	if (@lReturnAllSiteBranches > 0) begin
		select cast(coreqry.branch_row_id as varchar) as Code, coreqry.Text,
			coreqry.BranchId, coreqry.ActiveStatus,	coreqry.BranchType,	coreqry.ControllingBranchCode, coreqry.ControllingBranchText,
			case when isnull(user_branches.branch_row_id,0) = 0 then 0 else 1 end as IsLoginUserAssigned
		from (
			select 
				a.row_id as branch_row_id, a.branch_name as Text, a.branch_id as BranchId, 
				case when a.branch_status2app_elm = @nBranchActiveRowId then 1 else 0 end as ActiveStatus,		
					b.elm_ref as BranchType, cast(a.rep_branch2branch as varchar) as ControllingBranchCode, cb.branch_name as ControllingBranchText
			from tbl_branch a, tbl_app_list_elm b, tbl_branch cb
			where a.branch_type2app_elm = b.row_id
			and   a.rep_branch2branch = cb.row_id
			and   a.branch_type2app_elm <> @nControllingBranchTypeRowId
		) coreqry
		left outer join @aUserBranches user_branches on coreqry.branch_row_id = user_branches.branch_row_id
		order by coreqry.Text;		
	end else begin
		insert into @aControllingBranches (branch_row_id)
		select cast(val as int) 
		from dbo.fn_String_To_Table(@sControllingBranchRowIds, ',', 1); 
		
		/* Scenario 2 - Called from page load of report criteria forms, from branch dialog icon click - filter on logged in user */
		if (@lFilterUserAssignedBranches = 1)
			select top (@nTopRows)
				cast(a.row_id as varchar) as Code, a.branch_name as Text, a.branch_id as BranchId, 
				case when a.branch_status2app_elm = @nBranchActiveRowId then 1 else 0 end as ActiveStatus,		
					b.elm_ref as BranchType, cast(a.rep_branch2branch as varchar) as ControllingBranchCode, cb.branch_name as ControllingBranchText,
					0 as IsLoginUserAssigned
			from tbl_branch a, tbl_app_list_elm b, tbl_branch cb, @aUserBranches user_branches, @aControllingBranches cntr_branch
			where a.branch_type2app_elm = b.row_id
			and   a.rep_branch2branch = cb.row_id
			and   a.row_id = user_branches.branch_row_id
			and   a.rep_branch2branch = cntr_branch.branch_row_id
			and   a.branch_type2app_elm <> @nControllingBranchTypeRowId
			order by a.branch_name;
		
		/* Scenario 3 - Called from page load of report criteria forms, to branch dialog icon click - do not filter on logged in user */
		else 
			select top (@nTopRows)
				cast(a.row_id as varchar) as Code, a.branch_name as Text, a.branch_id as BranchId, 
				case when a.branch_status2app_elm = @nBranchActiveRowId then 1 else 0 end as ActiveStatus,		
					b.elm_ref as BranchType, cast(a.rep_branch2branch as varchar) as ControllingBranchCode, cb.branch_name as ControllingBranchText,
					0 as IsLoginUserAssigned
			from tbl_branch a, tbl_app_list_elm b, tbl_branch cb, @aControllingBranches cntr_branch
			where a.branch_type2app_elm = b.row_id
			and   a.rep_branch2branch = cb.row_id
			and   a.rep_branch2branch = cntr_branch.branch_row_id
			and   a.branch_type2app_elm <> @nControllingBranchTypeRowId
			order by a.branch_name;		
	end;	
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_getSiteBranchesForControllingBranchesCustom') is not null drop function dbo.[lgt_sp_getSiteBranchesForControllingBranchesCustom];
go
Create procedure lgt_sp_getSiteBranchesForControllingBranchesCustom(  
 @nTopRows int,  
 @sUserSearchText varchar(30),  
 @sUmbrellaSearchText varchar(30),  
 @sExcludeRowIds varchar(2000),  
 @sReturnAllSiteBranches varchar(1),   
 @sControllingBranchRowIds varchar(max),  
 @sDivision VARCHAR(2000) = '0',  
    @sZone VARCHAR(2000) = '0',  
 @sLoginUserRowId varchar(15),  
 @sFilterUserAssignedBranches varchar(1),  
 @sUserAssignedBranchesModelStatus varchar(1)  
)     
as  
  
BEGIN  
    SET NOCOUNT ON;  
  
    DECLARE @nBranchActiveRowId INT =  
        dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE'),  
        @nControllingBranchTypeRowId INT =  
        dbo.rwf_fn_getAppListElmRowId('BRANCH_TYPES','CONTROLLING_BRANCH');  
  
    SELECT  
  distinct  
        CAST(b.row_id AS VARCHAR) AS Code,  
        b.branch_name AS Text,  
        b.branch_id AS BranchId,  
  1 as ActiveStatus,  
  cast(cb.row_id as varchar) as ControllingBranchCode,   
  cb.branch_name as ControllingBranchText,  
  elm.elm_ref as BranchType,  
  dept.row_id as DivisionCode,  
  dept.name as DivisionText,  
  reg.row_id as ZoneCode,  
  reg.regionname as ZoneText  
   from TBL_BUS_DEPT  DEPT  INNER JOIN   
TBL_M2M_M2M_BRNCH2DEPT M2MD WITH (NOLOCK)  ON M2MD.row_id_102 = DEPT.row_id INNER JOIN   
tbl_branch  b  WITH (NOLOCK)  ON b.row_id = M2MD.row_id_12 inner join   
tbl_branch cb WITH (NOLOCK) ON  cb.row_id=b.rep_branch2branch  inner join   
  
TBL_REGION Reg with (nolock) on Reg.row_id = b.branch_region2region   
inner join tbl_app_list_elm elm with (nolock) on  elm.row_id=b.branch_type2app_elm  
    WHERE    
 (@sZone='0' or  
              EXISTS (  
                    SELECT 1  
                    FROM fn_String_To_Table(@sZone, ',', 1)  
                    WHERE val = Reg.row_id  
                )  
            )  
  
        -- Division Filter  
        AND (@sDivision='0' or  
                EXISTS (  
                    SELECT 1  
                    FROM fn_String_To_Table(@sDivision, ',', 1)  
                    WHERE val = DEPT.row_id  
                )  
            )  
    -- Division Filter  
        AND (@sControllingBranchRowIds='' or  
                EXISTS (  
                    SELECT 1  
                    FROM fn_String_To_Table(@sControllingBranchRowIds, ',', 1)  
                    WHERE val = cb.row_id  
                )  
            )  
   end
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_getVehicleVendors') is not null drop function dbo.[lgt_sp_getVehicleVendors];
go

create procedure lgt_sp_getVehicleVendors(
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000),
	@sSelectOnlyActive varchar(1)
)   
as
begin 
	declare @nActiveStatusRowId  int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');
	declare @nVehicleAgentRowId int = dbo.rwf_fn_getAppListElmRowId('ACCOUNT_TYPES','VEHICLE_AGENT');

	if (@sSelectOnlyActive = '1')
		select cast(a.row_id as varchar) as Code, a.cust_name as Text
		from tbl_bus_cust a
		where a.bc_type2app_elm = @nVehicleAgentRowId
		and   a.bc_status2app_elm = @nActiveStatusRowId
		order by a.cust_name;
	else 
		select cast(a.row_id as varchar) as Code, a.cust_name as Text
		from tbl_bus_cust a
		where a.bc_type2app_elm = @nVehicleAgentRowId
		order by a.cust_name;	
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_godown_stock_detail_grid') is not null drop function dbo.[lgt_sp_godown_stock_detail_grid];
go
CREATE procedure [dbo].[lgt_sp_godown_stock_detail_grid](    
     
 @sPayType varchar(200),    
 @sFromBranches varchar(max),     
 @sToBranches varchar(max),    
 @sUseAllData varchar(1)     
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
 declare @nDeliveredStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED');    
 declare @nCancelStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CANCELLED');    
 declare @nReturnStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','RETURNED');    
 declare @nClosedStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','LR_STATUS_CLOSED');    
 declare @nDeliveryPlannedStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERY_PLANNED');    
 declare @nDispatchedStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DISPATCHED');    
    
 declare @nBookingStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','Booking');    
 declare @nCrossingStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','Crossing');    
 declare @nUnloadedStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','unloaded');    
     
 declare @aFromBranches table (branch_row_id int primary key);    
 declare @aToBranches table (branch_row_id int primary key);    
 declare @aPayTypeRowIds table (app_elm_row_id int primary key);     
     
 declare @aSiteCntrBranches table (    
   site_row_id int primary key, site_branch_name varchar(100), cntr_row_id int, cntr_branch_name varchar(100)    
  );    
  if @sUseAllData='1'    
  begin    
    
  insert into @aFromBranches (branch_row_id)     
  select a.row_id    
  from tbl_branch a    
  where a.branch_status2app_elm=@nActiveStatusRowId    
     
 insert into @aToBranches (branch_row_id)     
 select a.row_id    
 from tbl_branch a    
 where a.branch_status2app_elm=@nActiveStatusRowId    
    
 insert into @aPayTypeRowIds (app_elm_row_id)     
 select b.row_id     
 from tbl_app_list a, tbl_app_list_elm b    
 where b.list_elm2app_list = a.row_id    
 and   a.list_ref = 'LR_PAYMENT_TYPES'    
     
 end    
 else    
 begin    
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
 end    
    
create TABLE #godownsotckdata     
(    
    lr_id nvarchar(500),    
 lr_row_id int,    
    lr_status          Nvarchar(200),    
 lr_status_row_id               int,    
 from_branch nvarchar(200),    
 from_branch_row_id int,    
 to_branch nvarchar(200),    
 to_branch_row_id int,    
 currunt_branch nvarchar(200),    
 currunt_branch_row_id int,     
 consignee nvarchar(500),    
 consignee_row_id int,    
 consignee_contact_no nvarchar(500),    
 consignor nvarchar(500),   
 consignor_row_id int,    
 consignor_contact_no nvarchar(500),    
 packaging_type nvarchar(500),    
 packaging_type_row_id int,    
 pay_type nvarchar(500),    
 pay_type_row_id int,    
 booking_type nvarchar(500),    
 booking_type_row_id int,    
 coll_type nvarchar(500),    
 coll_type_row_id int,    
 del_type nvarchar(500),    
 del_type_row_id int,    
 godown_branch nvarchar(500),    
 godown_branch_row_id int,     
 lr_create_date date,    
 item_qty int,    
 actual_wt nvarchar(1000),    
 charged_wt nvarchar(1000),    
      
 invoice_no nvarchar(1000),    
 invoice_value  nvarchar(1000),    
 lr_total_amount  nvarchar(1000),    
 currunt_lr_status nvarchar(200)    
);    
    
      
                                                                  
                                              
 INSERT INTO #godownsotckdata (    
   lr_status_row_id,from_branch_row_id,to_branch_row_id,currunt_branch_row_id,consignor_row_id,consignee_row_id,    
   packaging_type_row_id,pay_type_row_id,booking_type_row_id,coll_type_row_id,del_type_row_id,godown_branch_row_id,    
   lr_id,lr_row_id,lr_create_date,item_qty,actual_wt,charged_wt,invoice_no,invoice_value,lr_total_amount    
)    
SELECT     
   lr_ops_status2app_elm, lr_frm2branch , lr_to2branch, lr_current_br2site, lr_con2bc_cust, lr_cor2bc_cust,    
   lr_pkg_type2app_elm, lr_payment_type2app_elm, lr_type2app_elm, lr_coll_typ2coll_typ, lr_del_typ2app_elm, lr_gdn2branch,    
   lr_id,l.row_id,creation_dt,lrdet.item_qty,lrdet.item_act_wt,lrdet.item_charged_wt,lrdet.invoice_no,lrdet.invoice_amt,grand_total                                                                         
 from  tbl_LR_head l WITH (NOLOCK)    
inner JOIN TBL_LR_DETAILS lrdet with (nolock) ON lrdet.lr_details2lr_head = l .row_id     
inner join @aToBranches tobr ON tobr.branch_row_id=l.lr_to2branch     
inner join @aFromBranches fbr ON fbr.branch_row_id=l.lr_current_br2site    
    
inner join @aPayTypeRowIds pay_type on pay_type.app_elm_row_id=l.lr_payment_type2app_elm    
     
WHERE     
l.lr_ops_status2app_elm <> @nDeliveredStatusRowId    
   AND l.lr_ops_status2app_elm <> @nCancelStatusRowId    
   --AND l.lr_ops_status2app_elm <> @nReturnStatusRowId    
    AND l.lr_ops_status2app_elm <> @nClosedStatusRowId    
 and l.lr_ops_status2app_elm <>@nDispatchedStatusRowId    
 and l.lr_ops_status2app_elm <>@nDeliveryPlannedStatusRowId    
 AND (  
   l.lr_ops_status2app_elm = @nReturnStatusRowId    
   OR l.lr_ops_status2app_elm = @nBookingStatusRowId   
   OR l.lr_ops_status2app_elm = @nCrossingStatusRowId    
   OR l.lr_ops_status2app_elm = @nUnloadedStatusRowId   
  )  
and l.creation_dt > '2024/01/04'   
      
    
   ----     Update all app list elm     
   update gd    
   set gd.lr_status = lr_sts.name,    
   gd.pay_type=lr_pay_type.name,    
   gd.packaging_type=lr_pkg_type.name,    
   gd.booking_type=lr_booking_type.name,    
   gd.coll_type=lr_coll_type.name,    
   gd.del_type=lr_del_type.name,    
    gd.from_branch = fb.branch_name,    
   gd.to_branch = tb.branch_name,    
   gd.currunt_branch = cb.branch_name,    
   gd.godown_branch = gb.branch_name,    
      
   gd.consignee = cone.cust_name,    
   gd.consignee_contact_no=cone.cell_no,    
   gd.consignor=con.cust_name,    
   gd.consignor_contact_no=con.cell_no    
   from #godownsotckdata gd    
   left join tbl_app_list_elm lr_sts with(nolock) on lr_sts.row_id=gd.lr_status_row_id    
   left join tbl_app_list_elm lr_pay_type with(nolock) on lr_pay_type.row_id=gd.pay_type_row_id    
   left join tbl_app_list_elm lr_pkg_type with(nolock) on lr_pkg_type.row_id=gd.packaging_type_row_id    
   left join tbl_app_list_elm lr_booking_type with(nolock) on lr_booking_type.row_id=gd.booking_type_row_id    
   left join tbl_app_list_elm lr_coll_type with(nolock) on lr_coll_type.row_id=gd.coll_type_row_id    
   left join tbl_app_list_elm lr_del_type with(nolock) on lr_del_type.row_id=gd.del_type_row_id    
    left join tbl_branch fb with(nolock) on fb.row_id=gd.from_branch_row_id    
   left join tbl_branch cb with(nolock) on cb.row_id=gd.currunt_branch_row_id    
   left join tbl_branch tb with(nolock) on tb.row_id=gd.to_branch_row_id    
   left join tbl_branch gb with(nolock) on gb.row_id=gd.godown_branch_row_id    
    left join tbl_bus_cust cone with(nolock) on cone.row_id=gd.consignee_row_id    
   left join tbl_bus_cust con with(nolock) on con.row_id=gd.consignor_row_id    
   select distinct     
       
    ISNULL(lr_id, 0)                         AS GcNo,    
    ISNULL(lr_status, '')                    AS lr_status,    
    ISNULL(from_branch, '')                  AS from_branch,    
    ISNULL(to_branch, '')                    AS to_branch,    
    ISNULL(currunt_branch, '')               AS currunt_branch,    
    ISNULL(consignee, '')                    AS consignee,    
    ISNULL(consignee_contact_no, '')          AS consignee_contact_no,    
    ISNULL(consignor, '')                    AS consignor,    
    ISNULL(consignor_contact_no, '')          AS consignor_contact_no,    
    ISNULL(packaging_type, '')               AS packaging_type,    
    ISNULL(pay_type, '')                     AS pay_type,    
    ISNULL(booking_type, '')                 AS booking_type,    
    ISNULL(coll_type, '')                    AS coll_type,    
    ISNULL(del_type, '')                     AS del_type,    
    ISNULL(godown_branch, '')                AS godown_branch,    
    CONVERT(VARCHAR(10), lr_create_date, 120)               AS lr_create_date,    
    ISNULL(item_qty, 0)                      AS item_qty,    
    ISNULL(actual_wt, 0)                     AS actual_wt,    
    ISNULL(charged_wt, 0)                    AS charged_wt,    
    ISNULL(invoice_no, '')                   AS invoice_no,    
    ISNULL(invoice_value, 0)                 AS invoice_value,    
    ISNULL(lr_total_amount, 0)               AS lr_total_amount,    
    
    CASE     
        WHEN ISNULL(currunt_branch_row_id, 0) = ISNULL(from_branch_row_id, 0) THEN 'Booking'    
        WHEN ISNULL(currunt_branch_row_id, 0) = ISNULL(to_branch_row_id, 0)   THEN 'Delivery'    
        ELSE 'Crossing'    
    END AS currunt_lr_status    
    
FROM #godownsotckdata    
ORDER BY lr_status, lr_create_date;    
                                                                    
       
 print concat(cast(getdate() as varchar), ' Debug 04 report execution completed');      
final_exit:    
     
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_godown_stock_summary_grid') is not null drop function dbo.[lgt_sp_godown_stock_summary_grid];
go
CREATE procedure [dbo].[lgt_sp_godown_stock_summary_grid](    
     
 @sPayType varchar(200),    
 @sFromBranches varchar(max),     
 @sToBranches varchar(max),    
 @sUseAllData varchar(1),    
 @sLevel nvarchar(1)='1',    
 @sfilter1   nvarchar(max)='',    
 @sfilter2   nvarchar(max)='',    
 @sfilter3   nvarchar(max)='',    
 @sfilter4   nvarchar(max)=''    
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
 declare @nDeliveredStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED');    
 declare @nCancelStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CANCELLED');    
 declare @nReturnStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','RETURNED');    
 declare @nClosedStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CLOSED');    
 declare @nBookingStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','Booking');    
 declare @nCrossingStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','Crossing');    
 declare @nUnloadedStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','unloaded');    
     
 declare @aFromBranches table (branch_row_id int primary key);    
 declare @aToBranches table (branch_row_id int primary key);    
 declare @aPayTypeRowIds table (app_elm_row_id int primary key);     
     
     
 declare @aSiteCntrBranches table (    
   site_row_id int primary key, site_branch_name varchar(100), cntr_row_id int, cntr_branch_name varchar(100)    
  );    
  if @sUseAllData='1'    
  begin    
    
  insert into @aFromBranches (branch_row_id)     
  select a.row_id    
  from tbl_branch a    
  where a.branch_status2app_elm=@nActiveStatusRowId    
     
 insert into @aToBranches (branch_row_id)     
 select a.row_id    
 from tbl_branch a    
 where a.branch_status2app_elm=@nActiveStatusRowId    
    
 insert into @aPayTypeRowIds (app_elm_row_id)     
 select b.row_id     
 from tbl_app_list a, tbl_app_list_elm b    
 where b.list_elm2app_list = a.row_id    
 and   a.list_ref = 'LR_PAYMENT_TYPES'    
     
 end    
 else    
 begin    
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
 and   b.elm_ref in (select val from dbo.fn_String_To_Table(@sPayType, ',', 1))    
     
 end    
    
create TABLE #godownsotckdata     
(    
       
    lr_status          Nvarchar(200),    
 lr_status_row_id               int,    
 GcNo nvarchar(100),    
 from_branch nvarchar(200),    
 from_branch_row_id int,    
 to_branch nvarchar(200),    
 to_branch_row_id int,    
 currunt_branch nvarchar(200),    
 currunt_branch_row_id int,    
 pay_type nvarchar(500),    
 pay_type_row_id int,    
 total_item_qty int,    
 total_actual_wt Decimal(18,2),    
 total_lr_amount  Decimal(18,2)    
);    
    
      
                               
                                              
 INSERT INTO #godownsotckdata (    
   lr_status_row_id,GcNo,from_branch_row_id,to_branch_row_id,currunt_branch_row_id,pay_type_row_id,total_item_qty,total_actual_wt,total_lr_amount    
)    
SELECT     
   lr_ops_status2app_elm,lr_id, lr_frm2branch , lr_to2branch, lr_current_br2site,lr_payment_type2app_elm, lr_total_qty,lr_total_weight,grand_total                                                                         
 from  tbl_LR_head l WITH (NOLOCK)    
inner join @aToBranches tobr ON tobr.branch_row_id=l.lr_to2branch     
inner join @aFromBranches fbr ON fbr.branch_row_id=l.lr_current_br2site    
inner join @aPayTypeRowIds pay_type on pay_type.app_elm_row_id=l.lr_payment_type2app_elm    
     
WHERE     
 l.lr_ops_status2app_elm <> @nDeliveredStatusRowId    
   AND l.lr_ops_status2app_elm <> @nCancelStatusRowId    
    AND l.lr_ops_status2app_elm <> @nClosedStatusRowId    
   AND (  
   l.lr_ops_status2app_elm = @nReturnStatusRowId    
   OR l.lr_ops_status2app_elm = @nBookingStatusRowId   
   OR l.lr_ops_status2app_elm = @nCrossingStatusRowId    
   OR l.lr_ops_status2app_elm = @nUnloadedStatusRowId   
  )  
and l.creation_dt > '2024/01/04'  
    and     
 (@sLevel='1'     
 or (@sLevel='2' and  l.lr_ops_status2app_elm = @sfilter1)    
 or (@sLevel='3' and  l.lr_current_br2site = @sfilter2 and l.lr_ops_status2app_elm = @sfilter1))    
   
 ----     Update all app list elm     
   update gd    
   set gd.lr_status = lr_sts.name,    
   gd.pay_type=lr_pay_type.name,     
    gd.from_branch = fb.branch_name,    
   gd.to_branch = tb.branch_name,    
   gd.currunt_branch = cb.branch_name    
     
   from #godownsotckdata gd    
   left join tbl_app_list_elm lr_sts with(nolock) on lr_sts.row_id=gd.lr_status_row_id    
   left join tbl_app_list_elm lr_pay_type with(nolock) on lr_pay_type.row_id=gd.pay_type_row_id     
    left join tbl_branch fb with(nolock) on fb.row_id=gd.from_branch_row_id    
   left join tbl_branch cb with(nolock) on cb.row_id=gd.currunt_branch_row_id    
   left join tbl_branch tb with(nolock) on tb.row_id=gd.to_branch_row_id    
      
   if @slevel='3'    
  begin    
         
   SELECT     
    lr_status,currunt_branch as branch,from_branch,to_branch,    
 GcNo,    
    CONVERT(NVARCHAR(MAX),COUNT(1)) AS lr_count,    
    currunt_branch_row_id as _id,    
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'TBB'   THEN 1 ELSE 0 END)) AS pay_type_tbb,    
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'FOC'   THEN 1 ELSE 0 END)) AS pay_type_foc,    
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'PAID'  THEN 1 ELSE 0 END)) AS pay_type_paid,    
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'TO PAY' THEN 1 ELSE 0 END)) AS pay_type_topay,    
    
   SUM(total_item_qty)    AS total_item_qty,    
   SUM(total_actual_wt)    AS total_actual_wt,    
   SUM(total_lr_amount)    AS total_lr_amount    
FROM #godownsotckdata where currunt_branch_row_id=@sfilter2 and lr_status_row_id=@sfilter1    
GROUP BY lr_status,lr_status_row_id,currunt_branch,currunt_branch_row_id,from_branch,to_branch,GcNo    
ORDER BY lr_status;    
    end    
    
  if @slevel='2'    
  begin    
         
   SELECT     
    lr_status,currunt_branch as branch,    
    CONVERT(NVARCHAR(MAX),COUNT(1)) AS lr_count,    
    currunt_branch_row_id as _id,    
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'TBB'   THEN 1 ELSE 0 END)) AS pay_type_tbb,    
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'FOC'   THEN 1 ELSE 0 END)) AS pay_type_foc,    
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'PAID'  THEN 1 ELSE 0 END)) AS pay_type_paid,    
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'TO PAY' THEN 1 ELSE 0 END)) AS pay_type_topay,    
    
   SUM(total_item_qty)    AS total_item_qty,    
   SUM(total_actual_wt)    AS total_actual_wt,    
   SUM(total_lr_amount)    AS total_lr_amount    
FROM #godownsotckdata where lr_status_row_id=@sfilter1    
GROUP BY lr_status,lr_status_row_id,currunt_branch,currunt_branch_row_id    
ORDER BY lr_status;    
    end      
     
  if @slevel='1'    
  begin    
         
   SELECT     
    lr_status,lr_status_row_id as _id,    
    CONVERT(NVARCHAR(MAX),COUNT(1)) AS lr_count,    
        
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'TBB'   THEN 1 ELSE 0 END)) AS pay_type_tbb,    
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'FOC'   THEN 1 ELSE 0 END)) AS pay_type_foc,    
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'PAID'  THEN 1 ELSE 0 END)) AS pay_type_paid,    
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'TO PAY' THEN 1 ELSE 0 END)) AS pay_type_topay,    
    
   SUM(total_item_qty)    AS total_item_qty,    
   SUM(total_actual_wt)    AS total_actual_wt,    
   SUM(total_lr_amount)    AS total_lr_amount    
FROM #godownsotckdata    
GROUP BY lr_status,lr_status_row_id    
ORDER BY lr_status;    
    end    
       
 print concat(cast(getdate() as varchar), ' Debug 04 report execution completed');      
final_exit:    
     
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_home_dashboard') is not null drop function dbo.[lgt_sp_home_dashboard];
go
/*
    Procedure : dbo.lgt_sp_home_dashboard
    Purpose   : Supplies all Home dashboard widgets in six ordered result sets.
    Inputs    : Login branch, department, financial year, user and dashboard range.
    Outputs   : Kpis, BookingTrend, DeliveryStatus, PendingActions,
                RecentActivity and ModuleCounts.
    Author    : OpenAI Codex
    Date      : 2026-10-03

    Scope note: The current operational list procedures are branch-scoped. The
    department and financial-year parameters are retained in the public contract
    for session context, but deliberately retain the approved branch-only scope.
    Relationships follow USP_TMS_BRANCH_OPERATIONS_DASHBOARD: current branch
    work and origin branch commitments; never expand to controlling branches.
    Booking uses CN creation; transit uses GDM creation; delivered/POD uses the
    latest DELIVERED tracking event. Waiting work uses its latest status event
    (creation if no tracking exists). All windows are [From,To).
    POD completion accepts either flag or the billing customer's exemption.
    Six packets are retained; Result3 adds waiting buckets so an unconnected
    booking is not misrepresented as transit. No indexes are created here.
*/
CREATE PROCEDURE dbo.lgt_sp_home_dashboard
    @BranchCode        int,
    @DepartmentCode    int = NULL,
    @FinancialYearCode int = NULL,
    @LoginUser         int = NULL,
    @Range             varchar(10) = 'TODAY'
AS
BEGIN
    SET NOCOUNT ON;

    SET @Range = UPPER(ISNULL(@Range, 'TODAY'));
    IF @Range NOT IN ('TODAY', '7_DAYS', 'MONTH')
        SET @Range = 'TODAY';

    IF @BranchCode IS NULL OR @BranchCode <= 0
    BEGIN
        RAISERROR('A valid login branch is required.', 16, 1);
        RETURN;
    END;

    DECLARE
        @Today             date = CONVERT(date, GETDATE()),
        @From              datetime2(7),
        @To                datetime2(7),
        @PreviousFrom      datetime2(7),
        @PreviousTo        datetime2(7),
        @ActiveCn          bigint,
        @PreviousActiveCn  bigint,
        @PendingPod        bigint,
        @Dispatches        bigint;

    IF @Range = 'TODAY'
    BEGIN
        SET @From = CONVERT(datetime2(7), @Today);
        SET @To = DATEADD(day, 1, @From);
        SET @PreviousFrom = DATEADD(day, -1, @From);
        SET @PreviousTo = @From;
    END
    ELSE IF @Range = '7_DAYS'
    BEGIN
        SET @From = DATEADD(day, -6, CONVERT(datetime2(7), @Today));
        SET @To = DATEADD(day, 1, CONVERT(datetime2(7), @Today));
        SET @PreviousFrom = DATEADD(day, -7, @From);
        SET @PreviousTo = @From;
    END
    ELSE
    BEGIN
        SET @From = CONVERT(datetime2(7), DATEFROMPARTS(YEAR(@Today), MONTH(@Today), 1));
        SET @To = DATEADD(month, 1, @From);
        SET @PreviousFrom = DATEADD(month, -1, @From);
        SET @PreviousTo = @From;
    END;

    DECLARE @DeliveredStatus int, @CancelledStatus int;
    SELECT @DeliveredStatus = MAX(CASE WHEN elm.elm_ref = 'DELIVERED' THEN elm.row_id END),
           @CancelledStatus = MAX(CASE WHEN elm.elm_ref = 'CANCELLED' THEN elm.row_id END)
    FROM dbo.TBL_APP_LIST_ELM AS elm WITH (NOLOCK)
    JOIN dbo.TBL_APP_LIST AS list WITH (NOLOCK) ON list.row_id = elm.list_elm2app_list
    WHERE list.list_ref = 'LR_OPS_STATUS';
    IF @DeliveredStatus IS NULL OR @CancelledStatus IS NULL
    BEGIN
        RAISERROR('LR operational status configuration is missing.', 16, 1);
        RETURN;
    END;

    SELECT lr.row_id, lr.lr_id, lr.creation_dt, lr.lr_current_br2site,
           lr.lr_frm2branch, lr.lr_ops_status2app_elm, lr.lr_payment_type2app_elm,
           lr.lr_billingparty2bc_cust, lr.lr_cor2bc_cust, lr.lr_con2bc_cust,
           lr.is_pod_created, lr.is_pod_upload
    INTO #ScopedCn
    FROM dbo.TBL_LR_HEAD AS lr WITH (NOLOCK)
    WHERE lr.lr_current_br2site = @BranchCode OR lr.lr_frm2branch = @BranchCode
       OR (lr.lr_ops_status2app_elm NOT IN (@DeliveredStatus, @CancelledStatus) AND EXISTS
          (SELECT 1 FROM dbo.TBL_GDM_DETAILS AS detail WITH (NOLOCK)
           JOIN dbo.TBL_GDM_HEAD AS gdm WITH (NOLOCK) ON gdm.row_id = detail.gdm_det2gdm_head
           WHERE detail.lr_dispatched2lr_head = lr.row_id AND gdm.gdm_to_br2branch = @BranchCode
             AND gdm.create_date >= @From AND gdm.create_date < @To
             AND NOT EXISTS (SELECT 1 FROM dbo.TBL_LAR_HEAD AS lar WITH (NOLOCK)
                             WHERE lar.lar_gdm2gdm = gdm.row_id)));

    -- Aggregate the scoped tracking history once instead of scanning it twice
    -- for every CN. Dates are event dates, not document creation substitutes.
    SELECT t.lr_id2lr_head,
           MAX(CASE WHEN t.status2app_elm = @DeliveredStatus THEN t.createDate END) AS DeliveredAt,
           MAX(CASE WHEN t.status2app_elm = lr.lr_ops_status2app_elm THEN t.createDate END) AS StatusAt
    INTO #EventDates
    FROM dbo.tbl_lr_tracking AS t WITH (NOLOCK)
    JOIN #ScopedCn AS lr ON lr.row_id = t.lr_id2lr_head
    GROUP BY t.lr_id2lr_head;

    /* One row per CN. APPLY/EXISTS prevent multiple GDM/tracking/charge rows
       multiplying counts. Missing delivery tracking is NOT a delivery today. */
    SELECT lr.row_id, lr.lr_id, lr.creation_dt, lr.lr_current_br2site,
           lr.lr_frm2branch, lr.lr_ops_status2app_elm,
           ops.elm_ref AS StatusRef,
           COALESCE(NULLIF(cor.cust_name, ''), NULLIF(con.cust_name, ''), '') AS Party,
           CASE WHEN ISNULL(lr.is_pod_created, 0) = 1 OR ISNULL(lr.is_pod_upload, 0) = 1
                     OR ISNULL(billing.podnotrequired, 0) = 1 THEN 1 ELSE 0 END AS PodComplete,
           events.DeliveredAt,
           COALESCE(events.StatusAt, lr.creation_dt) AS StatusAt,
           transit.GdmRowId, transit.GdmNo, transit.DispatchedAt,
           CASE WHEN pay.elm_ref = 'TBB' AND NOT EXISTS
                     (SELECT 1 FROM dbo.TBL_LR_CHARGES AS charge WITH (NOLOCK)
                      WHERE charge.lr_chrg_item2lr_head = lr.row_id
                        AND charge.lr_chrg_challan2challen IS NOT NULL)
                THEN 1 ELSE 0 END AS PendingBilling
    INTO #CnContext
    FROM #ScopedCn AS lr
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS ops WITH (NOLOCK) ON ops.row_id = lr.lr_ops_status2app_elm
    LEFT JOIN dbo.TBL_APP_LIST_ELM AS pay WITH (NOLOCK) ON pay.row_id = lr.lr_payment_type2app_elm
    LEFT JOIN dbo.TBL_BUS_CUST AS billing WITH (NOLOCK) ON billing.row_id = lr.lr_billingparty2bc_cust
    LEFT JOIN dbo.TBL_BUS_CUST AS cor WITH (NOLOCK) ON cor.row_id = lr.lr_cor2bc_cust
    LEFT JOIN dbo.TBL_BUS_CUST AS con WITH (NOLOCK) ON con.row_id = lr.lr_con2bc_cust
    LEFT JOIN #EventDates AS events ON events.lr_id2lr_head = lr.row_id
    OUTER APPLY
    (
        SELECT TOP (1) gdm.row_id AS GdmRowId, gdm.gdm_id AS GdmNo,
                       gdm.create_date AS DispatchedAt
        FROM dbo.TBL_GDM_DETAILS AS detail WITH (NOLOCK)
        JOIN dbo.TBL_GDM_HEAD AS gdm WITH (NOLOCK) ON gdm.row_id = detail.gdm_det2gdm_head
        WHERE detail.lr_dispatched2lr_head = lr.row_id
          AND (lr.lr_frm2branch = @BranchCode OR gdm.gdm_to_br2branch = @BranchCode)
          AND gdm.create_date >= @From AND gdm.create_date < @To
          AND NOT EXISTS (SELECT 1 FROM dbo.TBL_LAR_HEAD AS lar WITH (NOLOCK)
                          WHERE lar.lar_gdm2gdm = gdm.row_id)
        ORDER BY gdm.create_date DESC, gdm.row_id DESC
    ) AS transit;

    /* Open CNs, without double-counting CN and Short GC. */
    SELECT @ActiveCn = COUNT_BIG(*)
    FROM #CnContext AS lr
    WHERE (lr.lr_current_br2site = @BranchCode OR lr.lr_frm2branch = @BranchCode)
      AND lr.lr_ops_status2app_elm NOT IN (@CancelledStatus, @DeliveredStatus)
      AND lr.creation_dt >= @From
      AND lr.creation_dt < @To;

    SELECT @PreviousActiveCn = COUNT_BIG(*)
    FROM #CnContext AS lr
    WHERE (lr.lr_current_br2site = @BranchCode OR lr.lr_frm2branch = @BranchCode)
      AND lr.lr_ops_status2app_elm NOT IN (@CancelledStatus, @DeliveredStatus)
      AND lr.creation_dt >= @PreviousFrom
      AND lr.creation_dt < @PreviousTo;

    /* Web inbound/outbound POD policy, limited to delivery events in range. */
    SELECT @PendingPod = COUNT_BIG(*)
    FROM #CnContext AS lr
    WHERE lr.lr_ops_status2app_elm = @DeliveredStatus AND lr.PodComplete = 0
      AND lr.DeliveredAt >= @From AND lr.DeliveredAt < @To;

    /* Dispatch DOCUMENT count, not LR count: linked GDM with LAR pending. */
    SELECT @Dispatches = COUNT_BIG(*)
    FROM dbo.TBL_GDM_HEAD AS gdm WITH (NOLOCK)
    WHERE gdm.create_date >= @From AND gdm.create_date < @To
      AND NOT EXISTS (SELECT 1 FROM dbo.TBL_LAR_HEAD AS lar WITH (NOLOCK)
                      WHERE lar.lar_gdm2gdm = gdm.row_id)
      AND EXISTS (SELECT 1 FROM dbo.TBL_GDM_DETAILS AS detail WITH (NOLOCK)
                  JOIN dbo.TBL_LR_HEAD AS lr WITH (NOLOCK) ON lr.row_id = detail.lr_dispatched2lr_head
                  WHERE detail.gdm_det2gdm_head = gdm.row_id
                    AND (lr.lr_frm2branch = @BranchCode OR gdm.gdm_to_br2branch = @BranchCode)
                    AND lr.lr_ops_status2app_elm NOT IN (@DeliveredStatus, @CancelledStatus));

    /* Result set 1: Kpis */
    SELECT
        CONVERT(int, @ActiveCn) AS ActiveCn,
        CONVERT(decimal(10, 2),
            CASE WHEN @PreviousActiveCn = 0 THEN NULL
                 ELSE ((@ActiveCn - @PreviousActiveCn) * 100.0) / @PreviousActiveCn
            END) AS ActiveCnChangePercent,
        CONVERT(int, @PendingPod) AS PendingPod,
        CONVERT(int, @Dispatches) AS Dispatches;

    /* Result set 2: BookingTrend. Calendar rows keep zero-count days visible. */
    ;WITH CalendarDays AS
    (
        SELECT CONVERT(date, @From) AS [Date]
        UNION ALL
        SELECT DATEADD(day, 1, [Date])
        FROM CalendarDays
        WHERE DATEADD(day, 1, [Date]) < CONVERT(date, @To)
    ), BookingCounts AS
    (
        SELECT CONVERT(date, lr.creation_dt) AS [Date], COUNT_BIG(*) AS [Count]
        FROM dbo.TBL_LR_HEAD AS lr WITH (NOLOCK)
        WHERE lr.lr_created_at2branch = @BranchCode
          AND lr.creation_dt >= @From
          AND lr.creation_dt < @To
        GROUP BY CONVERT(date, lr.creation_dt)
    )
    SELECT days.[Date], CONVERT(int, ISNULL(bookings.[Count], 0)) AS [Count]
    FROM CalendarDays AS days
    LEFT JOIN BookingCounts AS bookings ON bookings.[Date] = days.[Date]
    ORDER BY days.[Date]
    OPTION (MAXRECURSION 40);

    /* Result set 3: exclusive operational buckets. Transit is actual GDM/LAR
       relationship, not every open CN. Delivered rows use delivery event date. */
    SELECT lr.*,
           CASE WHEN StatusRef = 'DELIVERED' AND PodComplete = 0 THEN 'PendingPod'
                WHEN StatusRef = 'DELIVERED' THEN 'Delivered'
                WHEN GdmRowId IS NOT NULL THEN 'InTransit'
                WHEN StatusRef IN ('BOOKING', 'CROSSING') THEN 'PendingConnection'
                WHEN StatusRef IN ('UNLOADED', 'RETURNED') THEN 'PendingDelivery'
                WHEN StatusRef IN ('DELIVERY_PLANNED', 'OUT_FOR_DELIVERY') THEN 'OutForDelivery'
                ELSE 'Other' END AS Bucket,
           CASE WHEN StatusRef = 'DELIVERED' THEN DeliveredAt
                WHEN GdmRowId IS NOT NULL THEN DispatchedAt ELSE StatusAt END AS EventAt
    INTO #Lifecycle
    FROM #CnContext AS lr
    WHERE ISNULL(StatusRef, '') <> 'CANCELLED';

    SELECT CONVERT(int, COUNT(CASE WHEN Bucket = 'Delivered' THEN 1 END)) AS Delivered,
           CONVERT(int, COUNT(CASE WHEN Bucket = 'InTransit' THEN 1 END)) AS InTransit,
           CONVERT(int, COUNT(CASE WHEN Bucket = 'PendingPod' THEN 1 END)) AS PendingPod,
           CONVERT(int, COUNT(CASE WHEN Bucket = 'PendingConnection' THEN 1 END)) AS PendingConnection,
           CONVERT(int, COUNT(CASE WHEN Bucket = 'PendingDelivery' THEN 1 END)) AS PendingDelivery,
           CONVERT(int, COUNT(CASE WHEN Bucket = 'OutForDelivery' THEN 1 END)) AS OutForDelivery,
           CONVERT(int, COUNT(CASE WHEN Bucket = 'Other' THEN 1 END)) AS Other
    FROM #Lifecycle WHERE EventAt >= @From AND EventAt < @To;

    /* Result set 4: one primary action per CN, oldest action event first.
       Billing is a fallback after physical movement/POD work. CN entry is the
       real mobile record drill-down; no web-only routes are returned. */
    ;WITH Actions AS
    (
        SELECT row_id, lr_id, Party, EventAt,
               CASE WHEN Bucket = 'PendingPod' THEN 'POD pending'
                    WHEN Bucket = 'PendingConnection' AND lr_current_br2site = @BranchCode THEN 'Connect to hub / GDM'
                    WHEN Bucket = 'PendingDelivery' AND lr_current_br2site = @BranchCode THEN 'Delivery / DRS pending'
                    WHEN Bucket = 'OutForDelivery' AND lr_current_br2site = @BranchCode THEN 'Settlement pending'
                    WHEN PendingBilling = 1 AND lr_current_br2site = @BranchCode THEN 'Billing pending'
               END AS ActionType
        FROM #Lifecycle
        WHERE EventAt >= @From AND EventAt < @To
    )
    SELECT TOP (5) lr_id AS Id, Party, ActionType,
           DATEDIFF(day, EventAt, GETDATE()) AS AgeDays,
           CONCAT('/domain/CNEntry?EntityRowId=', row_id) AS TargetRoute
    FROM Actions WHERE ActionType IS NOT NULL
    ORDER BY EventAt ASC, row_id ASC, ActionType ASC;

    /* Result set 5: RecentActivity across the core, non-duplicated modules. */
    ;WITH Activity AS
    (
        SELECT lr.row_id AS SortId, lr.lr_id AS Id, CAST('CN' AS varchar(20)) AS Module,
               COALESCE(NULLIF(cor.cust_name, ''), NULLIF(con.cust_name, ''), '') AS Party,
               lr.creation_dt AS CreatedAt,
               CONCAT('/domain/CNEntry?EntityRowId=', lr.row_id) AS TargetRoute
        FROM dbo.TBL_LR_HEAD AS lr WITH (NOLOCK)
        LEFT JOIN dbo.TBL_BUS_CUST AS cor WITH (NOLOCK) ON cor.row_id = lr.lr_cor2bc_cust
        LEFT JOIN dbo.TBL_BUS_CUST AS con WITH (NOLOCK) ON con.row_id = lr.lr_con2bc_cust
        WHERE lr.lr_created_at2branch = @BranchCode AND lr.creation_dt >= @From AND lr.creation_dt < @To

        /* indent removed for this client */

        UNION ALL
        SELECT lar.row_id, lar.lar_numer, 'LAR', '', lar.create_dt,
               CONCAT('/domain/LAREntry?EntityRowId=', lar.row_id)
        FROM dbo.TBL_LAR_HEAD AS lar WITH (NOLOCK)
        WHERE lar.lar_created2branch = @BranchCode AND lar.SaveThrAngularPage = 1
          AND lar.create_dt >= @From AND lar.create_dt < @To

        UNION ALL
        SELECT ds.row_id, ds.ds_id, 'Delivery', '', ds.ds_date,
               CONCAT('/domain/DeliveryEntry?EntityRowId=', ds.row_id)
        FROM dbo.TBL_DS_HEAD AS ds WITH (NOLOCK)
        WHERE ds.ds_head2branch = @BranchCode AND ds.ds_date >= @From AND ds.ds_date < @To

        UNION ALL
        SELECT drs.row_id, drs.temposheet_no, 'DRS', '', drs.createdatetime,
               CONCAT('/domain/DRSEntry?EntityRowId=', drs.row_id)
        FROM dbo.TBL_TEMPOSHEET_HEAD AS drs WITH (NOLOCK)
        WHERE drs.ts_from2branch = @BranchCode AND drs.SaveThrAngularPage = 1
          AND drs.createdatetime >= @From AND drs.createdatetime < @To
    )
    SELECT TOP (5) Id, Module, Party, CreatedAt, TargetRoute
    FROM Activity
    ORDER BY CreatedAt DESC, SortId DESC, Module ASC;

    /* Result set 6: ModuleCounts. TodayCount retains the agreed packet name;
       the value follows the selected dashboard range. */
    -- NCC approvals are optional in older dev databases. Missing storage is
    -- reported as NULL, never as a fabricated zero or a missing card badge.
    DECLARE @NccLhsCount bigint = NULL;
    IF OBJECT_ID('dbo.tbl_LHS_Approvel', 'U') IS NOT NULL
        SELECT @NccLhsCount = COUNT_BIG(*)
        FROM dbo.tbl_LHS_Approvel WITH (NOLOCK)
        WHERE requested_branch2branch = @BranchCode
          AND requested_at >= @From AND requested_at < @To;

    SELECT Module, CONVERT(int, TodayCount) AS TodayCount,
           CASE WHEN Module = 'Park Dispatch' THEN 'pending' ELSE 'new' END AS CountLabel
    FROM
    (
        SELECT 1 AS DisplayOrder, 'CN' AS Module, COUNT_BIG(*) AS TodayCount
        FROM dbo.TBL_LR_HEAD WITH (NOLOCK)
        WHERE lr_created_at2branch = @BranchCode AND creation_dt >= @From AND creation_dt < @To
        UNION ALL
        SELECT 2, 'Short GC', COUNT_BIG(*)
        FROM dbo.TBL_LR_HEAD WITH (NOLOCK)
        WHERE lr_created_at2branch = @BranchCode AND creation_dt >= @From AND creation_dt < @To
        UNION ALL
        SELECT 3, 'Indent', CAST(NULL AS bigint) /* indent removed for this client */
        UNION ALL
        SELECT 4, 'LAR', COUNT_BIG(*)
        FROM dbo.TBL_LAR_HEAD WITH (NOLOCK)
        WHERE lar_created2branch = @BranchCode AND SaveThrAngularPage = 1 AND create_dt >= @From AND create_dt < @To
        UNION ALL
        SELECT 5, 'Delivery', COUNT_BIG(*)
        FROM dbo.TBL_DS_HEAD WITH (NOLOCK)
        WHERE ds_head2branch = @BranchCode AND ds_date >= @From AND ds_date < @To
        UNION ALL
        SELECT 6, 'DRS', COUNT_BIG(*)
        FROM dbo.TBL_TEMPOSHEET_HEAD WITH (NOLOCK)
        WHERE ts_from2branch = @BranchCode AND SaveThrAngularPage = 1 AND createdatetime >= @From AND createdatetime < @To
        UNION ALL
        SELECT 7, 'LHS', COUNT_BIG(*)
        FROM dbo.TBL_LHS_HEAD WITH (NOLOCK)
        WHERE lhs_org_br2branch = @BranchCode AND create_dt >= @From AND create_dt < @To
          AND ISNULL(lhs_type2app_list_elm, 0) NOT IN
              (dbo.rwf_fn_getAppListElmRowId('LHS_TYPE', 'FTL_LHS'),
               dbo.rwf_fn_getAppListElmRowId('LHS_TYPE', 'FLEET_LHS'))
        UNION ALL
        SELECT 8, 'NCC LHS', @NccLhsCount
        UNION ALL
        SELECT 9, 'GDM', COUNT_BIG(*)
        FROM dbo.TBL_GDM_HEAD WITH (NOLOCK)
        WHERE gdm_create2branch = @BranchCode AND create_date >= @From AND create_date < @To
        UNION ALL
        SELECT 10, 'Settlement', COUNT_BIG(*)
        FROM dbo.TBL_Settlement_Head WITH (NOLOCK)
        WHERE set_createdby2branch = @BranchCode AND SaveThrAngularPage = 1
          AND create_dt >= @From AND create_dt < @To
        UNION ALL
        SELECT 12, 'Park Dispatch', COUNT_BIG(*)
        FROM dbo.TBL_LHS_HEAD AS lhs WITH (NOLOCK)
        INNER JOIN dbo.TBL_APP_LIST_ELM AS status_elm WITH (NOLOCK)
            ON status_elm.row_id = lhs.lhs_status2app_elm
        WHERE lhs.lhs_curr_br2branch = @BranchCode AND status_elm.elm_ref = 'PARKED'
          AND lhs.create_dt >= @From AND lhs.create_dt < @To
          AND EXISTS
          (
              SELECT 1 FROM dbo.TBL_LHS_DET AS detail WITH (NOLOCK)
              INNER JOIN dbo.TBL_GDM_HEAD AS gdm WITH (NOLOCK) ON gdm.row_id = detail.lhs_gdm2gdm_head
              WHERE detail.lhs_det2lhs_head = lhs.row_id AND gdm.gdm_to_br2branch = @BranchCode
          )
    ) AS counts
    ORDER BY DisplayOrder;
END;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_lcm_register_detail_grid') is not null drop function dbo.[lgt_sp_lcm_register_detail_grid];
go

CREATE PROCEDURE lgt_sp_lcm_register_detail_grid
(
    @sFromDate      DATE,
    @sToDate        DATE,
    @sFromBranches  VARCHAR(MAX),
    @sFromAreas     VARCHAR(MAX),
    @sUseAllData    VARCHAR(10) = '0'
)
AS
BEGIN
    SET NOCOUNT ON;

    /*============================================
      STEP 0 : TEMP TABLE
    ============================================*/
    IF OBJECT_ID('tempdb..#LCM_Register') IS NOT NULL
        DROP TABLE #LCM_Register;

    CREATE TABLE #LCM_Register
    (
        coll_row_id        INT PRIMARY KEY,

        lcm_no             VARCHAR(50),
        lcm_date           DATE,
        entry_time         DATETIME,
        from_branch        VARCHAR(150),

        cn_no              VARCHAR(50),
        cn_date            DATE,
        consignor          VARCHAR(200),
        consignee          VARCHAR(200),

        pincode            VARCHAR(10),
        coll_address       VARCHAR(300),
        coll_area          VARCHAR(150),

        distance           DECIMAL(10,2),

        vehicle_type       VARCHAR(100),
        vehilce_no         VARCHAR(50),
        vehilce_vendor     VARCHAR(200),
        driver             VARCHAR(150),

        total_wt           DECIMAL(18,3),

        std_frt            DECIMAL(18,2),
        basic_frt          DECIMAL(18,2),
        total_pur_chrg     DECIMAL(18,2),
        total_frt          DECIMAL(18,2),
        advance            DECIMAL(18,2),
        bal_frt            DECIMAL(18,2)
    );

    /*============================================
      STEP 1 : INSERT ONLY ROW IDS (FILTER ONCE)
    ============================================*/
    INSERT INTO #LCM_Register (coll_row_id)
    SELECT DISTINCT ch.row_id
    FROM dbo.TBL_COLL_HEAD ch WITH (NOLOCK)
    INNER JOIN dbo.TBL_BRANCH br WITH (NOLOCK)
        ON ch.coll_from_br2site = br.row_id
    WHERE
        CONVERT(DATE, ch.create_dt) BETWEEN @sFromDate AND @sToDate
        AND EXISTS (
            SELECT 1 FROM fn_String_To_Table(@sFromBranches, ',', 1)
            WHERE val = br.row_id
        )
        AND EXISTS (
            SELECT 1 FROM fn_String_To_Table(@sFromAreas, ',', 1)
            WHERE val = ch.coll_to2area
        );

    /*============================================
      STEP 2 : BASIC LCM + BRANCH DATA
    ============================================*/
    UPDATE L
    SET
        L.lcm_no      = ch.coll_no,
        L.lcm_date    = CONVERT(DATE, ch.entry_date),
        L.entry_time  = ch.entry_date,
        L.from_branch = br.branch_name,
        L.std_frt     = ISNULL(ch.std_freight,0)
    FROM #LCM_Register L
    INNER JOIN dbo.TBL_COLL_HEAD ch WITH (NOLOCK)
        ON ch.row_id = L.coll_row_id
    INNER JOIN dbo.TBL_BRANCH br WITH (NOLOCK)
        ON ch.coll_from_br2site = br.row_id;

    /*============================================
      STEP 3 : LR + PARTY DATA
    ============================================*/
    UPDATE L
    SET
        L.cn_no     = lr.lr_id,
        L.cn_date   = CONVERT(DATE, lr.creation_dt),

        L.consignor = CASE
                          WHEN bc2.cust_name = 'WALK IN'
                          THEN wp.walkinconsignor
                          ELSE bc2.cust_name
                      END,

        L.consignee = CASE
                          WHEN bc1.cust_name = 'WALK IN'
                          THEN wp.walkinconsignee
                          ELSE bc1.cust_name
                      END
    FROM #LCM_Register L
    INNER JOIN dbo.TBL_COLL_DIRECT_DETAILS cd WITH (NOLOCK)
        ON cd.coll_details2coll_head = L.coll_row_id
    INNER JOIN dbo.TBL_LR_HEAD lr WITH (NOLOCK)
        ON lr.row_id = cd.coll_lnk2lr_head
    INNER JOIN dbo.TBL_BUS_CUST bc1 WITH (NOLOCK)
        ON lr.lr_con2bc_cust = bc1.row_id
    INNER JOIN dbo.TBL_BUS_CUST bc2 WITH (NOLOCK)
        ON lr.lr_cor2bc_cust = bc2.row_id
    LEFT JOIN dbo.TBL_WALKIN_PARTY wp WITH (NOLOCK)
        ON wp._f_row_id = lr.row_id;

    /*============================================
      STEP 4 : ADDRESS + AREA
    ============================================*/
    UPDATE L
    SET
        L.pincode      = ar.pincode,
        L.coll_address = ad.line1 + ISNULL(' ' + ad.line2,''),
        L.coll_area    = ar.name
    FROM #LCM_Register L
    INNER JOIN dbo.TBL_COLL_DIRECT_DETAILS cd WITH (NOLOCK)
        ON cd.coll_details2coll_head = L.coll_row_id
    INNER JOIN dbo.TBL_LR_HEAD lr WITH (NOLOCK)
        ON lr.row_id = cd.coll_lnk2lr_head
    LEFT JOIN dbo.TBL_ADDRESS ad WITH (NOLOCK)
        ON lr.lr_del_addr2address = ad.row_id
    LEFT JOIN dbo.TBL_AREA ar WITH (NOLOCK)
        ON ad.address2area = ar.row_id;

    /*============================================
      STEP 5 : VEHICLE + DRIVER
    ============================================*/
    UPDATE L
    SET
        L.vehicle_type    = vt.type_id,
        L.vehilce_no      = ch.veh_no,
        L.vehilce_vendor  = bc.cust_name,
        L.driver          = ch.driver_name
    FROM #LCM_Register L
    INNER JOIN dbo.TBL_COLL_HEAD ch WITH (NOLOCK)
        ON ch.row_id = L.coll_row_id
    INNER JOIN dbo.TBL_VEHICLE_TYPE vt WITH (NOLOCK)
        ON ch.coll_veh_type2vehicle_type = vt.row_id
    INNER JOIN dbo.TBL_BUS_CUST bc WITH (NOLOCK)
        ON ch.coll_vendor2bus_cust = bc.row_id;

    /*============================================
      STEP 6 : WEIGHT (LR DETAILS)
    ============================================*/
    UPDATE L
    SET L.total_wt = d.actwt
    FROM #LCM_Register L
    INNER JOIN (
        SELECT cd.coll_details2coll_head,
               SUM(ld.item_act_wt) actwt
        FROM dbo.TBL_COLL_DIRECT_DETAILS cd
        INNER JOIN dbo.tbl_lr_details ld
            ON ld.lr_details2lr_head = cd.coll_lnk2lr_head
        GROUP BY cd.coll_details2coll_head
    ) d ON d.coll_details2coll_head = L.coll_row_id;

    /*============================================
      STEP 7 : CHARGES
    ============================================*/
    UPDATE L
    SET
        L.basic_frt      = c.freight,
        L.advance        = c.advance,
        L.total_pur_chrg= c.other_charges,
        L.total_frt      = ISNULL(L.std_frt,0) + ISNULL(c.freight,0),
        L.bal_frt        = (ISNULL(L.std_frt,0) + ISNULL(c.freight,0))
                            - ISNULL(c.advance,0)
    FROM #LCM_Register L
    LEFT JOIN (
        SELECT
            coll_chrg_item2coll_head,
            SUM(CASE WHEN title = 'Freight' THEN amount ELSE 0 END) AS freight,
            SUM(CASE WHEN title = 'Advance' THEN amount ELSE 0 END) AS advance,
            SUM(CASE WHEN title NOT IN ('Advance','Balance','Freight') THEN amount ELSE 0 END) AS other_charges
        FROM dbo.vrpt_CollectionCharges WITH (NOLOCK)
        GROUP BY coll_chrg_item2coll_head
    ) c ON c.coll_chrg_item2coll_head = L.coll_row_id;

    /*============================================
      FINAL OUTPUT
    ============================================*/
    SELECT
    ISNULL(lcm_no,'')                                      AS lcm_no,
    ISNULL(CONVERT(VARCHAR(10), lcm_date, 120),'')        AS lcm_date,
    ISNULL(CONVERT(VARCHAR(8), entry_time, 108),'')       AS entry_time,   -- only time

    ISNULL(from_branch,'')                                AS from_branch,

    ISNULL(cn_no,'')                                      AS cn_no,
    ISNULL(CONVERT(VARCHAR(10), cn_date, 120),'')         AS cn_date,

    ISNULL(consignor,'')                                  AS consignor,
    ISNULL(consignee,'')                                  AS consignee,

    ISNULL(pincode,'')                                    AS pincode,
    ISNULL(coll_address,'')                               AS coll_address,
    ISNULL(coll_area,'')                                  AS coll_area,

    ISNULL(distance,0)                                    AS distance,

    ISNULL(vehicle_type,'')                               AS vehicle_type,
    ISNULL(vehilce_no,'')                                 AS vehilce_no,
    ISNULL(vehilce_vendor,'')                             AS vehilce_vendor,
    ISNULL(driver,'')                                     AS driver,

    ISNULL(total_wt,0)                                    AS total_wt,

    ISNULL(std_frt,0)                                     AS std_frt,
    ISNULL(basic_frt,0)                                   AS basic_frt,
    ISNULL(total_pur_chrg,0)                              AS total_pur_chrg,
    ISNULL(total_frt,0)                                   AS total_frt,
    ISNULL(advance,0)                                     AS advance,
    ISNULL(bal_frt,0)                                     AS bal_frt
FROM #LCM_Register
ORDER BY
    lcm_date,
    lcm_no,
    cn_no;


END
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_lhs_register_grid') is not null drop function dbo.[lgt_sp_lhs_register_grid];
go

create procedure lgt_sp_lhs_register_grid(
	@sFromDate varchar(10), 
	@sToDate varchar(10),
	@sUseAllData varchar(1),	
	@sFromBranchRowIds varchar(max), 
	@sToBranchRowIds varchar(max),
	@sVendorRowIds varchar(max),
	@sVehicleRowIds varchar(max)	
)   
as
begin 
	declare @nToPayRowId int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY'),
		 @nPaidRowId int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID'),
		 @nTbbRowId int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TBB');
	declare @nBookingBpRowId int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');
	declare @lSelectAllVehicleVendors bit = (select case when @sVendorRowIds = '-1' then 1 else 0 end); 
	declare @lSelectAllVehicleNos bit = (select case when @sVehicleRowIds = '-1' then 1 else 0 end); 
	declare @nVehicleAgentRowId int = dbo.rwf_fn_getAppListElmRowId('ACCOUNT_TYPES','VEHICLE_AGENT');

	declare @nFrtRowId int = (select row_id from tbl_chrg_head where chrg_code = '@FRT'),
		@nAdvRowId int = (select row_id from tbl_chrg_head where chrg_code = '@ADV'),
		@nBalRowId int = (select row_id from tbl_chrg_head where chrg_code = '@BAL');

	declare @aAllBranches table 
		(site_branch_row_id int primary key, site_branch_name varchar(100), cntr_branch_row_id int, cntr_branch_name varchar(100));
	
	declare @aFromBranches table (branch_row_id int primary key);
	declare @aToBranches table (branch_row_id int primary key);
	declare @aVehicleVendors table (vendor_row_id int primary key, vehicle_vendor_name varchar(400));
	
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
	select lhs_head.row_id, 1, lhs_head.lhs_no, lhs_head.create_dt, isnull(lhs_head.remarks,''),
		site_from.cntr_branch_row_id, site_from.cntr_branch_name, from_branch.branch_row_id, site_from.site_branch_name, 
		site_to.cntr_branch_row_id,site_to.cntr_branch_name, to_branch.branch_row_id, site_to.site_branch_name,
		lhs_head.lhs_veh_vendor2bus_cust, '',
		lhs_head.veh_no2vehicle_master, '', 		
		vehicle_type.type_id, vehicle_type.carry_capacity,
		0,0,0,0, 0,0,0,0, 0,0,0,0
	from tbl_lhs_head lhs_head, @aFromBranches from_branch, @aToBranches to_branch, 
		@aAllBranches site_from, @aAllBranches site_to,	tbl_vehicle_type vehicle_type
	where lhs_head.lhs_org_br2branch = from_branch.branch_row_id
	and   lhs_head.lhs_final_br2branch = to_branch.branch_row_id
	and   from_branch.branch_row_id = site_from.site_branch_row_id
	and   to_branch.branch_row_id = site_to.site_branch_row_id
	and   lhs_head.lhs_veh_type2vehicle_type = vehicle_type.row_id
	and   lhs_head.create_dt between @sFromDate and @sToDate;
	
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
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_login_user_branches') is not null drop function dbo.[lgt_sp_login_user_branches];
go

create procedure lgt_sp_login_user_branches(
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000),
	@sLoginUserRowId int
)   
as
begin 
	select top (@nTopRows)
		cast(site_branch.row_id as varchar) as Code, site_branch.branch_name as Text, login_user.login_id as LoginUser
	from tbl_user login_user 
		inner join tbl_contact contact on contact.contact_user2user = login_user.row_id 
		inner join tbl_cntct_wrkng_brnch workingbranch on workingbranch.wrkng_cntact2contact = contact.row_id  
		inner join tbl_branch site_branch on site_branch.row_id = workingbranch.wrk_branch2branch 
	where login_user.row_id = cast(@sLoginUserRowId as int)
	order by site_branch.branch_name; 
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_lr_getSearchBrowseResult') is not null drop function dbo.[lgt_sp_lr_getSearchBrowseResult];
go
         
-- exec lgt_sp_lr_getSearchBrowseResult null,null,null,-1,-1,null,268436231,'Open',268436373,'','',1
CREATE PROCEDURE [dbo].[lgt_sp_lr_getSearchBrowseResult](                  
 @sLrId varchar(50) = null,    
 @reference_no varchar(50) = null,     
 @dCreatedDate Datetime2(7) = null,                  
 @sConsignor int = -1, 
 @sConsignee int = -1,
 @sLrOpsStatus varchar(50) = null ,   
 @nLoginUser int = null  ,
 @TabChoice varchar(50) ,
 --@sVehicleNo VARCHAR(50) = null
 @nUserLoginBranch int = null,
 @dFromDate date,
 @dToDate date
 --@bIsFromApp bit=null 
)                   
as                  
begin            
    
  
declare  @sBillingParty varchar(50) = null,   
 @sToCity varchar(50) = null,                  
 @sFromBranch varchar(50) = null,   
 @dCreatedDateTo varchar(50) = null ,                
 @sFromSiteId varchar(50) = null  ,               
 @sToSiteId varchar(50) = null,     
 @dCollectionDate Datetime2(7) = null    
  
             
declare @sLrIdSniffed varchar(50) = isnull(@sLrId, '%');                  
declare @sBillingPartySniffed varchar(50) = isnull(@sBillingParty, '%');            
declare @dCreatedDateSniffed  Datetime2(7) = isnull(@dCreatedDate, '2013-01-01');           
declare @dCollectionDateSniffed  Datetime2(7) = @dCollectionDate;           
          
declare @sToCitySniffed varchar(50) = isnull(@sToCity, '%');            
declare @sFromBranchSniffed varchar(50) = isnull(@sFromBranch, '%');                 
--declare @sConsignorSniffed varchar(200) = isnull(@sConsignor, -1);                  
--declare @sConsigneeSniffed varchar(200) = isnull(@sConsignee, -1);                  
--declare @sLrOpsStatusSniffed varchar(50) = isnull(@sLrOpsStatus, -1);              
declare @dCreatedDateToSniffed  varchar(50)= isnull(@dCreatedDateTo, '9999-01-01');            
--declare @sFromSiteIdSniffed  varchar(50)= isnull(@sFromSiteId, '%');                  
--declare @sToSiteIdSniffed  varchar(50)= isnull(@sToSiteId, '%');                  
declare @nLoginUserRowIdSniffed int=@nLoginUser;          
          
  ---Fetch logged in user access class            
 declare @access_class_row_id int, @sAccessClass varchar(100);               
 
 select @access_class_row_id = user_role_map2user_role from TBL_USER_ROLE_MAPPING WITH (NOLOCK)  where user_role_map2user=@nLoginUserRowIdSniffed                                  
 select @sAccessClass = upper(role) from TBL_USER_ROLE WITH (NOLOCK)  where row_id = @access_class_row_id           
             
 --Fetch party row_id associated with loggedin user            
 Declare @nLoginBusCust int=null, @nFM3PLBusCust int;          
 select @nLoginBusCust = contact_primary2bus_cust from tbl_contact WITH (NOLOCK) where contact_user2user=@nLoginUser            
            
         
            
--declare @nPageSizeSniffed int=@nPageSize;          
  IF OBJECT_ID('tempdb..#T_LR_ID') IS NOT NULL                                           
BEGIN                                           
  DROP TABLE #T_LR_ID                          
END                            
create table #T_LR_ID(row_id int);          
          
          
INSERT INTO #T_LR_ID          
select            
 a.row_id           
from           
 tbl_lr_head a WITH (NOLOCK)   
 left join  tbl_bus_cust cor WITH (NOLOCK)  on  a.lr_cor2bc_cust  = cor.row_id             
 left join  tbl_bus_cust con WITH (NOLOCK)  on  a.lr_con2bc_cust  = con.row_id             
 left join tbl_app_list_elm j WITH (NOLOCK)   on a.lr_ops_status2app_elm = j.row_id              
 left join tbl_branch fb WITH (NOLOCK)  on a.lr_created_at2branch  = fb.row_id 
 LEFT OUTER JOIN TBL_VEHICLE_MASTER vm WITH (NOLOCK) ON a.lr_vehicle2vehicle = vm.row_id

          
 where               
  (
        (@TabChoice = 'Closed' 
            and  (a.lr_ops_status2app_elm IN ( 268435478, 268435477 ))
        )
        OR 
        (@TabChoice = 'Open' 
           and  (a.lr_ops_status2app_elm  NOT IN ( 268435478,268435477 ))
        )
	 )
	 --And (
  --      (@dFromDate is null And @dToDate is null)
  --  or  (@dFromDate is NOT null And @dToDate is null  And a.creation_dt >= @dFromDate)
  --  or  (@dFromDate is null And @dToDate is not null  And a.creation_dt <= @dToDate)
  --  or  (a.creation_dt between @dFromDate And @dToDate)
  --  )
  And (
    (@dFromDate is null And @dToDate is null)
    or  (@dFromDate is NOT null And @dToDate is null  And a.creation_dt >= @dFromDate)
    or  (@dFromDate is null And @dToDate is not null  And a.creation_dt < DATEADD(DAY, 1, @dToDate))
    or  (a.creation_dt >= @dFromDate And a.creation_dt < DATEADD(DAY, 1, @dToDate))
)
	and	(@dFromDate is not null or a.creation_dt >= '2023-01-01')   -- floor only when no From date; an explicit range can reach older CNs
  
  --AND  CAST(a.lr_id AS VARCHAR) = @sLrIdSniffed OR a.reference_no LIKE '%' + @sLrIdSniffed + '%'
 AND (@sLrIdSniffed = '%' OR CAST(a.lr_id AS VARCHAR) LIKE @sLrIdSniffed OR a.reference_no LIKE '%' + @sLrIdSniffed + '%' OR vm.rto_no LIKE '%' + @sLrIdSniffed + '%')

  --and ( @sConsignor =-1 or cor.row_id = @sConsignor)
  --and ( @sConsignee =-1 or con.row_id = @sConsignee)
  --and (a.lr_ops_status2app_elm = @sLrOpsStatus or -1= @sLrOpsStatus ) 
  and (@sConsignor = -1 or cor.row_id = @sConsignor)
and (@sConsignee = -1 or con.row_id = @sConsignee)
and (@sLrOpsStatus = -1 or a.lr_ops_status2app_elm = @sLrOpsStatus)

 -- and   a.creation_dt >= ISNULL(@dCreatedDate, '2023-01-01')

 and   a.creation_dt >= case when @dCreatedDatesniffed='1900-01-01 00:00:00.0000000' then '2025-01-01' else @dCreatedDatesniffed end                 
 and   a.creation_dt <= @dCreatedDateTosniffed   
 and   a.lr_created_at2branch = @nUserLoginBranch
 --and (@bIsFromApp is null or a.IsFromApp = @bIsFromApp)

   order by a.row_id desc          
CREATE CLUSTERED INDEX ix_TBL_INDENT_ROW_ID ON #T_LR_ID (row_id);          
             
 
SELECT TOP 200--(@nPageSizeSniffed)                
    a.row_id AS RowId, 
    a.lr_id AS [CN ID],    
	ISNULL(a.reference_no, '') AS [Manual CN ID	],
    '' AS [Indent Id], /* indent removed for this client */ 
    ISNULL(vm.rto_no, '') AS VehicleNo,    
	ISNULL(a.creation_dt, '') AS [Date],       
	ISNULL(a.expected_collection_date, '') AS ExpectedCollectionDate,  
	ISNULL(loc.[location], '') AS [Location],   
	ISNULL(bu.[business_unit], '') AS BusinessUnit,   
	ISNULL(cor.cust_name, '') AS Consignor,              
    ISNULL(con.cust_name, '') AS Consignee,            
    ISNULL(trans.cust_name, '') AS Transporter,
    ISNULL(a.location_source, 'None') AS [Status Source],
	ISNULL(a.gps_datetime, '') AS [Status Date Time], 
	Isnull(area.name,'') as CollectionAddress,
	Isnull(area1.name,'') as DeliveryAddress,
    ISNULL(j.[name], '') AS [Status], /* indent removed for this client */          
	 cast('' as datetime) AS [Actual Collection Date],        
     cast('' as datetime) AS [Actual Delivery Date] ,
	 '' AS [Action], 
	'' AS [Show POD],
   '' AS [url]           
 
 from #T_LR_ID lrrow join          
 tbl_lr_head a WITH (NOLOCK)  on lrrow.row_id=a.row_id          
 /* indent removed for this client */
 --inner join Carrier_data i WITH (NOLOCK)  on  a.indentid2Indent_Head = i.indent_rowid2indent_head           
 left join  tbl_bus_cust cor WITH (NOLOCK)  on  a.lr_cor2bc_cust  = cor.row_id           
  left join  tbl_bus_cust con WITH (NOLOCK)  on con.row_id = a.lr_con2bc_cust           
   inner join tbl_app_list_elm j WITH (NOLOCK)   on a.lr_ops_status2app_elm = j.row_id              
 inner join tbl_branch fb WITH (NOLOCK)  on a.lr_created_at2branch  = fb.row_id       
 left outer join TBL_VEHICLE_MASTER vm with(nolock) on a.lr_vehicle2vehicle  = vm.row_id     
  left outer join tbl_bus_cust trans WITH (NOLOCK)  on trans.row_id = a.transporter2bus_cust           
 left outer join tbl_business_unit bu WITH (NOLOCK)  on bu.row_id  =a.business_unit2business_unit           
 left outer join tbl_location loc WITH (NOLOCK)  on loc.row_id  =a.location2location           
           left join tbl_area area With (nolock) On area.row_id = a.lr_colled_at2area
		   left join tbl_area area1 with (nolock) On area1.row_id =a.lr_del_area2area
  /* indent removed for this client */
     left join TBL_APP_LIST_ELM ale WITH (NOLOCK)  on ale.row_id=a.tarriftype_trans2app_elm and  ale.list_elm2app_list=998435570  
	 --left join TBL_LHS_DET lhd with (nolock) on lhd.row_id2lr_head = a.row_id
	 --left join TBL_LAR_DETAILS lrd with (nolock) on lrd.lar_details2lR_head = a.row_id
 order by lrrow.row_id desc     
  
  

end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_lr_tracking_grid') is not null drop function dbo.[lgt_sp_lr_tracking_grid];
go
                                  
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
	select 
		lr_head.row_id, lr_head.lr_id, lr_head.creation_dt, cast(remarks as varchar),
		site_from.cntr_branch_row_id, site_from.cntr_branch_name, from_branch.branch_row_id, site_from.site_branch_name,
		to_branch.branch_row_id, site_to.site_branch_name,
		isnull(lr_head.lr_del_area2area,0), '',
		lr_head.lr_billingparty2bc_cust, '', lr_head.lr_cor2bc_cust, '', lr_head.lr_con2bc_cust, '',
		lr_head.invoice_no, lr_head.invoice_value, lr_head.grand_total, lr_head.lr_total_weight, lr_head.lr_total_qty, 
		del_type.elm_ref, login_user.login_id
	from tbl_lr_head lr_head, 
		@aFromBranches from_branch, @aToBranches to_branch, @aAllBranches site_from, @aAllBranches site_to,
		tbl_app_list_elm del_type, tbl_user login_user
	where lr_head.lr_create2user = login_user.row_id
	and   lr_head.lr_del_typ2app_elm = del_type.row_id
	and   lr_head.lr_frm2branch = from_branch.branch_row_id
	and   lr_head.lr_to2branch = to_branch.branch_row_id
	and   from_branch.branch_row_id = site_from.site_branch_row_id
	and   to_branch.branch_row_id = site_to.site_branch_row_id
	and   lr_head.creation_dt between @sFromDate and @sToDate;	
	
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
		lr_row_id, lr_id, isnull(format(lr_date, @sRwfDateFormat),'') as lr_date,
		from_cntr_row_id, from_cntr_branch_name, from_site_row_id, from_site_branch_name, to_branch_row_id, to_branch_branch_name, 
		delivery_area_row_id, delivery_area_name, billing_party_row_id, billing_party_name, consignor_row_id, consignor_name, consignee_row_id, consignee_name, pay_type_name, invoice_no, invoice_value, remarks, grand_total, login_id, delivery_type_name, lr_total_weight, lr_total_qty, 
		gdm_row_id, gdm_id, isnull(format(gdm_date, @sRwfDateFormat),'') as gdm_date, 
		gdm_from_branch_row_id, gdm_from_branch_name, gdm_to_branch_row_id, gdm_to_branch_name, 
		lhs_row_id, lhs_no, isnull(format(lhs_date, @sRwfDateFormat),'') as lhs_date, 
		lhs_orginal_branch_row_id, lhs_orginal_branch_name, lar_number, isnull(format(lar_date, @sRwfDateFormat),'') as lar_date, lar_branch_row_id, lar_branch_name, 
		vasuli_no, isnull(format(vasuli_date, @sRwfDateFormat),'') as vasuli_date, 
		vasuli_from_branch_row_id, vasuli_from_branch_name, vasuli_to_branch_row_id, vasuli_to_branch_name, 
		cs_branch_row_id, cs_branch_name, cs_no, isnull(format(cs_date, @sRwfDateFormat),'') as cs_date, 
		bill_branch_row_id, bill_branch_name, bill_number, isnull(format(bill_date, @sRwfDateFormat),'') as bill_date 	
	from @aResultData;
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_postSaveLrEntity') is not null drop function dbo.[lgt_sp_postSaveLrEntity];
go
CREATE PROCEDURE [dbo].[lgt_sp_postSaveLrEntity]                  
(    
 @nRowId int,  
@lIsNewEntry int= 1,  
@nLoginBranchRowId int,  
@sFinancialYear int,     
@sAddedRowIds varchar(max)= '0',   
@sDeletedRowIds varchar(max)= '',  
@sJsonEntity varchar(max),
@sIsManualCN BIT
)    
as                  
begin       
  
declare  @nGcIdScheme tinyint=2,                  
 @nFromBranchRowId int=268436380,                  
 @sAlfaCode varchar(10)='LR',                  
 @nNewLrRowId int=@nRowId,                  
 @sTempLrId varchar(50),                    
 @sUserEntryLrId varchar(50) = null,                   
 @sWalkinConsignor varchar(250) = null,                  
 @sWalkinConsignorPincode varchar(6) = null,                  
 @sWalkinConsignee varchar(250) = null,                  
 @sWalkinConsigneePincode varchar(6) = null,                   
 @nConsignorRowId int = null,                  
 @sConsignorGstNo varchar(15) = null,                  
 @nConsigneeRowId int = null,                  
 @sConsigneeGstNo varchar(15) = null,                   
 @nBillingPartyRowId int = null,                     
 @sBillingPartyGstNo varchar(15) = null,                    
 @lDirectPrint bit = 0,                  
 @sUserLoginId varchar(75) = null    
              
declare @nBr int             
  
BEGIN TRY                   
                  
   select @nBr = lr_created_at2branch from tbl_lr_head where row_id=@nNewLrRowId;   --lr_created_at2branch
   
   PRINT @nBr
 
  -- EXEC [dbo].[USP_TRACKING_SYSTEM] @nNewLrRowId ,@sUserLoginId ,  @nFromBranchRowId,@dept_id ,'BOOKING';              
END TRY              
BEGIN CATCH              
END CATCH  
   declare @nNewRowId int = 0;                  
     declare    @sNewLrId VARCHAR(30), @sNextLrIdHint  VARCHAR(30)           
                  
insert_linked_data:                  
   if (@lIsNewEntry = 1 )   
   begin  
    PRINT 'TEST'
 /* New LR id generated by way of GC scheme and now update it */        
    --declare @DOCNO varchar(20),@lrDt datetime= getdate();  
declare @GeneratedSeriesNumber VARCHAR(30), @IsManualCN BIT = 0, @ManualLrId VARCHAR(50);
  SELECT @IsManualCN = JSON_VALUE(@sJsonEntity, '$.LrHead.IsManualCN'), @ManualLrId = JSON_VALUE(@sJsonEntity, '$.LrHead.LrId');
PRINT @nBr
	if (@IsManualCN = 1)
     begin
         set @sNewLrId = @ManualLrId;
     end
	 else
	 begin
		exec lgt_sp_GetSeriesNumber_LR @nBr,@GeneratedSeriesNumber out
		PRINT @GeneratedSeriesNumber
		select @sNewLrId =@GeneratedSeriesNumber; 
	end
	if (@sNewLrId is null or ltrim(rtrim(@sNewLrId)) = '')
    begin
        raiserror('LR_ID generation failed. Cannot save.', 16, 1);
        return;
    end
	print 'test1'
 update tbl_lr_head                  
  set lr_id =  @sNewLrId    , 
  lr_created_for2account=268435457,
  --createdDate =  getdate () ,                
  --creation_dt = case when isnull(is_autolr,0)=1 then creation_dt else CAST( getdate () as date)    end    
 -- lr_created_at2branch=(select  branch_id2branch from tbl_location loc where loc.row_id=location2location),
  lr_state2app_elm = 268435468,
  lr_ops_status2app_elm=268435473  
 where row_id = @nNewLrRowId;                
             	print 'test1'
				print 'Final LR_ID saved into tbl_lr_head: ' + @sNewLrId;

   end          
       PRINT 'TEST1'    
/* indent removed for this client */
           
                  
 if (len(isNull(@sConsignorGstNo, '')) > 0)                  
  update tbl_bus_cust                  
  set billing_party_gst_no = @sConsignorGstNo , updateDate = sysdatetime()                  
  where row_id = @nConsignorRowId;                     
                  
 if (len(isNull(@sConsigneeGstNo, '')) > 0)                  
update tbl_bus_cust                  
  set billing_party_gst_no = @sConsigneeGstNo , updateDate = sysdatetime()                  
  where row_id = @nConsigneeRowId;                     
                    
 if (len(isNull(@sBillingPartyGstNo, '')) > 0)                  
  update tbl_bus_cust                  
  set billing_party_gst_no = @sBillingPartyGstNo , updateDate = sysdatetime()                  
  where row_id = @nBillingPartyRowId;   
  
--update tbl_lr_head
--set lr_current_br2site = lr_to2branch
--where row_id = @nNewLrRowId
--  and lr_current_br2site is null;


                  
 --if (@lIsShowParkedVehicles > 0) exec jwf_sp_lr_updateParkingMaster @nLrRowId = @nNewLrRowId;                   
                 
   --Apply coontract rate              
 --exec jwf_sp_lr_ApplyContract  @nLrRowId= @nNewLrRowId              
    -- exec usp_update_Stuff_Col_data 'LR',@nNewLrRowId           
normal_exit:                  
 select @sNewLrId as SavedGcId, @sNextLrIdHint as NextGcIdHint;                   
  /* indent removed for this client */
       
            
               
              
--begin               
--exec  [dbo].[sp_InsertUpdateLog_LrEntry]   @scall_type='LR', @nLrEntryRowId=@nNewLrRowId             
 --exec jwf_sp_lr_ewaybill_inser_update @nNewLrRowId ;            
--end              
    --exec jwf_lr_remove_duplicate_charges @nLrRowId= @nNewLrRowId                 
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_ResolveEwayBillEntities') is not null drop function dbo.[lgt_sp_ResolveEwayBillEntities];
go

/*
	lgt_sp_ResolveEwayBillEntities

	Takes the Data node of an /api/ExternalAPI/GetEwayBill response and turns the
	free-text party names the portal returns into the Code + Text object
	references the CN Entry screen binds to. Item product names are returned as
	PartNo values and are deliberately not inserted into an item master.

	Consignor and consignee are matched on GSTIN first (that is the only value the
	portal guarantees is stable), then on trimmed name. A party that matches
	nothing is created in tbl_bus_cust with its address in tbl_address, both
	stamped IsAutoCreatedFromEway = 1 so these rows stay separable from the ones a
	human keyed in.

	Returns two result sets:
	  1. one head row
	  2. one row per ItemList entry

	@json is serialized PascalCase, matching EwayBillUtility.Core's EwayBillDetails.

	-- exec lgt_sp_ResolveEwayBillEntities '{"EwayBillNo":"242212276606"}', 268435457, 268436362, 1
*/
create procedure lgt_sp_ResolveEwayBillEntities
(
	@json nvarchar(max),
	@nBusAccRowId int,
	@nLoginBranchRowId int = 0,
	@lCreateMissingParties bit = 1
)
as
set nocount on;
begin try

	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint;

	declare @nActiveRowId int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');
	declare @dNow datetime2 = sysdatetime();

	/* A party arriving from an eway bill is a walk-in until someone reviews it, so
	   it is created as WALK-IN_ENQ.

	   bc_type2app_elm has to hold a real tbl_app_list_elm row:
	   lgt_sp_Select_ConsignorParty and its consignee twin INNER JOIN that table,
	   so a party created with a null type is stored correctly and is still
	   invisible in every consignor / consignee combo - which looks exactly like
	   the insert never happened.

	   The elm_ref is looked up directly as well as through the CUSTOMER_TYPES
	   list, because the list that owns this element is not named CUSTOMER_TYPES in
	   every deployment. */
	declare @nAutoPartyTypeRowId int = dbo.rwf_fn_getAppListElmRowId('CUSTOMER_TYPES','WALK-IN_ENQ.');

	if @nAutoPartyTypeRowId <= 0
	begin
		select top (1) @nAutoPartyTypeRowId = e.row_id
		from tbl_app_list_elm e
		where ltrim(rtrim(isnull(e.elm_ref,''))) = 'WALK-IN_ENQ.'
		order by e.row_id;
	end;

	/* Last resort: whatever the parties already on this account use, which is by
	   definition a value the combos accept. */
	if isnull(@nAutoPartyTypeRowId, 0) <= 0
	begin
		select top (1) @nAutoPartyTypeRowId = bc.bc_type2app_elm
		from tbl_bus_cust bc
		inner join tbl_app_list_elm e on bc.bc_type2app_elm = e.row_id
		where bc.cust_belongs2bus_ac = @nBusAccRowId
		group by bc.bc_type2app_elm
		order by count(*) desc;
	end;

	if isnull(@nAutoPartyTypeRowId, 0) <= 0 set @nAutoPartyTypeRowId = null;

	----------------------------------------------------------------------------
	-- 1. Shred the head
	----------------------------------------------------------------------------
	declare
		@sEwayBillNo varchar(30), @sEwayBillDate varchar(40), @sValidUpto varchar(40),
		@sDocNo varchar(50), @sDocDate varchar(40),
		@nTotInvValue float,
		@sFromGstin varchar(50), @sFromTrdName varchar(200),
		@sFromAddr1 varchar(500), @sFromAddr2 varchar(500),
		@sFromPlace varchar(200), @sFromPincode varchar(10),
		@sToGstin varchar(50), @sToTrdName varchar(200),
		@sToAddr1 varchar(500), @sToAddr2 varchar(500),
		@sToPlace varchar(200), @sToPincode varchar(10),
		@sTransporterId varchar(50), @sTransporterName varchar(200),
		@sVehicleNo varchar(50), @sStatus varchar(50);

	/* json_value, not openjson ... with: openjson needs database compatibility
	   level 130, and older client databases (WEBTRANS_SWAYAMBHUUAT is 100) reject
	   the whole procedure. json_value works at any level. */
	select
		@sEwayBillNo = ltrim(rtrim(isnull(json_value(@json, '$.EwayBillNo'),''))),
		@sEwayBillDate = json_value(@json, '$.EwayBillDate'),
		@sValidUpto = json_value(@json, '$.ValidUpto'),
		@sDocNo = ltrim(rtrim(isnull(json_value(@json, '$.DocNo'),''))),
		@sDocDate = json_value(@json, '$.DocDate'),
		@nTotInvValue = cast(json_value(@json, '$.TotInvValue') as float),
		@sFromGstin = upper(ltrim(rtrim(isnull(json_value(@json, '$.FromGstin'),'')))),
		@sFromTrdName = ltrim(rtrim(isnull(json_value(@json, '$.FromTrdName'),''))),
		@sFromAddr1 = ltrim(rtrim(isnull(json_value(@json, '$.FromAddr1'),''))),
		@sFromAddr2 = ltrim(rtrim(isnull(json_value(@json, '$.FromAddr2'),''))),
		@sFromPlace = ltrim(rtrim(isnull(json_value(@json, '$.FromPlace'),''))),
		@sFromPincode = ltrim(rtrim(isnull(json_value(@json, '$.FromPincode'),''))),
		@sToGstin = upper(ltrim(rtrim(isnull(json_value(@json, '$.ToGstin'),'')))),
		@sToTrdName = ltrim(rtrim(isnull(json_value(@json, '$.ToTrdName'),''))),
		@sToAddr1 = ltrim(rtrim(isnull(json_value(@json, '$.ToAddr1'),''))),
		@sToAddr2 = ltrim(rtrim(isnull(json_value(@json, '$.ToAddr2'),''))),
		@sToPlace = ltrim(rtrim(isnull(json_value(@json, '$.ToPlace'),''))),
		@sToPincode = ltrim(rtrim(isnull(json_value(@json, '$.ToPincode'),''))),
		@sTransporterId = ltrim(rtrim(isnull(json_value(@json, '$.TransporterId'),''))),
		@sTransporterName = ltrim(rtrim(isnull(json_value(@json, '$.TransporterName'),''))),
		@sVehicleNo = ltrim(rtrim(isnull(json_value(@json, '$.VehicleNo'),''))),
		@sStatus = ltrim(rtrim(isnull(json_value(@json, '$.Status'),'')));

	if isnull(@sEwayBillNo,'') = ''
	begin
		raiserror('Eway bill payload carries no EwayBillNo.', 16, 1) with nowait;
		return;
	end;

	/* The portal writes 'URP' (unregistered person) where a party has no GST
	   registration. That is a marker, not a number: matching on it would tie
	   every unregistered consignee in the system to the same party record, and
	   storing it would put 'URP' in billing_party_gst_no. Anything that is not
	   15 characters is treated the same way. */
	if @sFromGstin = 'URP' or len(@sFromGstin) <> 15 set @sFromGstin = '';
	if @sToGstin = 'URP' or len(@sToGstin) <> 15 set @sToGstin = '';

	----------------------------------------------------------------------------
	-- 2. Resolve (and if asked, create) the two parties
	--    Both sides go through one table so the match/create rules cannot drift
	--    apart between consignor and consignee.
	----------------------------------------------------------------------------
	create table #aParties
	(
		Side varchar(3) primary key,      -- COR = consignor, CON = consignee
		Gstin varchar(50),
		TrdName varchar(200),
		Addr1 varchar(500),
		Addr2 varchar(500),
		Place varchar(200),
		Pincode varchar(10),
		PartyCode int null,
		PartyText varchar(200) null,
		AddressCode int null,
		AreaCode int null,
		AreaText varchar(100) null,
		IsNewParty bit not null default(0)
	);

	insert into #aParties (Side, Gstin, TrdName, Addr1, Addr2, Place, Pincode)
	values
		('COR', @sFromGstin, @sFromTrdName, @sFromAddr1, @sFromAddr2, @sFromPlace, @sFromPincode),
		('CON', @sToGstin,  @sToTrdName,  @sToAddr1,  @sToAddr2,  @sToPlace,  @sToPincode);

	/* Match on GSTIN. nchar(160) is a non-breaking space; the portal and some
	   legacy imports both leave them inside stored GST numbers. */
	update p
		set p.PartyCode = bc.row_id,
			p.PartyText = bc.cust_name,
			p.AddressCode = bc.bc2primary_addr
	from #aParties p
	cross apply
	(
		select top (1) bc.row_id, bc.cust_name, bc.bc2primary_addr
		from tbl_bus_cust bc
		where bc.cust_belongs2bus_ac = @nBusAccRowId
		  and isnull(bc.bc_status2app_elm, @nActiveRowId) = @nActiveRowId
		  and p.Gstin <> ''
		  and upper(replace(ltrim(rtrim(isnull(bc.billing_party_gst_no,''))), nchar(160), '')) = p.Gstin
		order by bc.row_id
	) bc;

	/* Fall back to an exact name match for parties recorded before GST capture. */
	update p
		set p.PartyCode = bc.row_id,
			p.PartyText = bc.cust_name,
			p.AddressCode = bc.bc2primary_addr
	from #aParties p
	cross apply
	(
		select top (1) bc.row_id, bc.cust_name, bc.bc2primary_addr
		from tbl_bus_cust bc
		where bc.cust_belongs2bus_ac = @nBusAccRowId
		  and isnull(bc.bc_status2app_elm, @nActiveRowId) = @nActiveRowId
		  and p.TrdName <> ''
		  and ltrim(rtrim(isnull(bc.cust_name,''))) = p.TrdName
		order by bc.row_id
	) bc
	where p.PartyCode is null;

	----------------------------------------------------------------------------
	-- 2b. Create whatever is still unmatched
	----------------------------------------------------------------------------
	if @lCreateMissingParties = 1
	   and exists (select 1 from #aParties where PartyCode is null and (TrdName <> '' or Gstin <> ''))
	begin
		/* Refuse to write a party the combos would then hide, rather than leave a
		   row that looks stored but never appears. */
		if @nAutoPartyTypeRowId is null
		begin
			raiserror('Cannot create a party from this eway bill: no usable customer type exists. Populate the CUSTOMER_TYPES app list.', 16, 1) with nowait;
			return;
		end;

		declare @sSide varchar(3), @nNewPartyRowId int, @nNewAddressRowId int;
		declare @sName varchar(200), @sGst varchar(50), @sL1 varchar(500), @sL2 varchar(500), @sPin varchar(10);
		declare @nAreaRowId int, @nCityRowId int, @nDistrictRowId int, @nStateRowId int, @nCountryRowId int;

		declare oPartyCursor cursor local fast_forward for
			select Side, TrdName, Gstin, Addr1, Addr2, Pincode
			from #aParties
			where PartyCode is null
			  and (TrdName <> '' or Gstin <> '');

		open oPartyCursor;
		fetch next from oPartyCursor into @sSide, @sName, @sGst, @sL1, @sL2, @sPin;

		while @@fetch_status = 0
		begin
			if @sName = '' set @sName = @sGst;

			select
				@nAreaRowId = null, @nCityRowId = null,
				@nDistrictRowId = null, @nStateRowId = null, @nCountryRowId = null;

			select top (1)
				@nAreaRowId = area.row_id,
				@nCityRowId = city.row_id,
				@nDistrictRowId = district.row_id,
				@nStateRowId = state.row_id,
				@nCountryRowId = country.row_id
			from TBL_AREA area
			left join TBL_CITY city on area.area_belongs2city = city.row_id
			left join TBL_DISTRICT district on city.city2district = district.row_id
			left join TBL_STATE state on district.district2state = state.row_id
			left join TBL_COUNTRY country on state.state2country = country.row_id
			where @sPin <> '' and area.pincode = @sPin
			order by area.row_id;

			exec rwf_sp_getNewRowId @sSeqObjectName = 'seq_bus_cust', @nNewRowId = @nNewPartyRowId output;
			exec rwf_sp_getNewRowId @sSeqObjectName = 'seq_address',  @nNewRowId = @nNewAddressRowId output;

			/* address2bus_cust is what the consignee combo joins on, bc2primary_addr
			   what the consignor combo joins on, so both are set and point at each
			   other. */
			insert into tbl_address
			(
				row_id, line1, line2, pincode,
				address2area, address2city, address2district, address2state, address2country,
				address2bus_cust, party2bus_cust,
				isprimary, isbilling, active, gst_cust_wise,
				IsAutoCreatedFromEway, createdate, updatedate
			)
			values
			(
				@nNewAddressRowId, nullif(@sL1,''), nullif(@sL2,''), nullif(@sPin,''),
				@nAreaRowId, @nCityRowId, @nDistrictRowId, @nStateRowId, @nCountryRowId,
				@nNewPartyRowId, @nNewPartyRowId,
				1, 1, 'ACTIVE', nullif(@sGst,''),
				1, @dNow, @dNow
			);

			/* is_sbp must be 0, not null: the consignee combo filters on
			   isnull(is_sbp,0) < 1 and the flags below are read by the combos and
			   the billing logic, so they are set explicitly rather than left null
			   for something downstream to interpret. An eway-bill walk-in gets no
			   credit until a human reviews it.

			   tbl_bus_cust.gst_cust_wise is an int flag (0 on existing parties), not
			   the GST number - writing the GSTIN there failed with "Conversion failed
			   when converting the varchar value ... to data type int". The GSTIN goes
			   to billing_party_gst_no and to tbl_address.gst_cust_wise (varchar). */
			insert into tbl_bus_cust
			(
				row_id, cust_name, cust_name_lgl,
				bc2primary_addr, bc_billing2address,
				bc_type2app_elm, bc_status2app_elm,
				cust_belongs2bus_ac, bus_cust_belongs2branch,
				billing_party_gst_no, gst_cust_wise, is_gst_applicable,
				is_sbp, iscreditallowed, is_contract, cash_on_sale,
				stax_app_to2app_elm, credit_period, credit_amount,
				IsAutoCreatedFromEway, createdate, updatedate
			)
			values
			(
				@nNewPartyRowId, @sName, @sName,
				@nNewAddressRowId, @nNewAddressRowId,
				@nAutoPartyTypeRowId, @nActiveRowId,
				@nBusAccRowId, nullif(@nLoginBranchRowId,0),
				nullif(@sGst,''), 0, case when @sGst <> '' then 1 else 0 end,
				0, 0, 0, 0,
				0, 0, 0,
				1, @dNow, @dNow
			);

			update #aParties
				set PartyCode = @nNewPartyRowId,
					PartyText = @sName,
					AddressCode = @nNewAddressRowId,
					IsNewParty = 1
			where Side = @sSide;

			fetch next from oPartyCursor into @sSide, @sName, @sGst, @sL1, @sL2, @sPin;
		end;

		close oPartyCursor;
		deallocate oPartyCursor;
	end;

	/* Collection / delivery area comes off the pincode regardless of whether the
	   party was matched or created, so an existing party still drives the route. */
	/* From Location comes from the consignor's pincode, To Location from the
	   consignee's - FromPincode / ToPincode on the eway bill, matched against
	   TBL_AREA.pincode.

	   Several areas commonly share one pincode, so the portal's FromPlace /
	   ToPlace breaks the tie: an exact area-name match wins, then a name that
	   starts with the place, and only then the lowest row_id for that pincode.
	   Without this, 440023 silently resolved to whichever Nagpur area happened to
	   have the smallest row_id. */
	update p
		set p.AreaCode = area.row_id,
			p.AreaText = ltrim(rtrim(isnull(area.name,'')))
	from #aParties p
	cross apply
	(
		select top (1) area.row_id, area.name
		from TBL_AREA area
		where p.Pincode <> '' and area.pincode = p.Pincode
		order by
			case
				when p.Place <> '' and ltrim(rtrim(isnull(area.name,''))) = p.Place then 0
				when p.Place <> '' and ltrim(rtrim(isnull(area.name,''))) like p.Place + '%' then 1
				when p.Place <> '' and p.Place like ltrim(rtrim(isnull(area.name,''))) + '%' then 2
				else 3
			end,
			area.row_id
	) area;

	----------------------------------------------------------------------------
	-- 3. Head result set
	----------------------------------------------------------------------------
	select
		@sEwayBillNo                                     as EwayBillNo,
		case when isdate(@sEwayBillDate) = 1 then convert(datetime2, @sEwayBillDate) end           as EwayBillDate,
		case when isdate(@sValidUpto) = 1 then convert(datetime2, @sValidUpto) end              as EwayBillValidupto,
		@sDocNo                                          as DocNo,
		case when isdate(@sDocDate) = 1 then convert(datetime2, @sDocDate) end                as DocDate,
		isnull(@nTotInvValue, 0)                         as TotalInvoiceValue,
		@sTransporterId                                  as TransporterId,
		@sTransporterName                                as TransporterName,
		@sVehicleNo                                      as VehicleNo,
		@sStatus                                         as EwayBillStatus,

		cor.PartyCode                                    as ConsignorCode,
		cor.PartyText                                    as ConsignorText,
		cor.Gstin                                        as ConsignorGstNo,
		cor.IsNewParty                                   as ConsignorIsNew,
		cor.AddressCode                                  as ConsignorAddressCode,
		ltrim(rtrim(cor.Addr1 + ' ' + cor.Addr2))        as ConsignorAddress,
		cor.AreaCode                                     as CollectionAreaCode,
		cor.AreaText                                     as CollectionAreaText,
		cor.Pincode                                      as ConsignorPincode,
		cor.Place                                        as ConsignorPlace,

		con.PartyCode                                    as ConsigneeCode,
		con.PartyText                                    as ConsigneeText,
		con.Gstin                                        as ConsigneeGstNo,
		con.IsNewParty                                   as ConsigneeIsNew,
		con.AddressCode                                  as ConsigneeAddressCode,
		ltrim(rtrim(con.Addr1 + ' ' + con.Addr2))        as ConsigneeAddress,
		con.AreaCode                                     as DeliveryAreaCode,
		con.AreaText                                     as DeliveryAreaText,
		con.Pincode                                      as ConsigneePincode,
		con.Place                                        as ConsigneePlace
	from (select * from #aParties where Side = 'COR') cor
	cross join (select * from #aParties where Side = 'CON') con;

	----------------------------------------------------------------------------
	-- 4. Items. ProductName is the CN detail PartNo. No item master/list rows are
	-- created from external E-Way Bill data.
	----------------------------------------------------------------------------
	create table #aItems
	(
		ItemNo int,
		ProductName varchar(500),
		ProductDesc varchar(500),
		HsnCode varchar(30),
		Quantity float,
		QtyUnit varchar(30),
		TaxableAmount float
	);

	-- One json_query per array element instead of openjson (compatibility level 130).
	declare @nItem int = 0, @sItem nvarchar(max);
	while 1 = 1
	begin
		set @sItem = json_query(@json, '$.ItemList[' + cast(@nItem as varchar(10)) + ']');
		if @sItem is null break;

		insert into #aItems (ItemNo, ProductName, ProductDesc, HsnCode, Quantity, QtyUnit, TaxableAmount)
		values
		(
			cast(json_value(@sItem, '$.ItemNo') as int),
			json_value(@sItem, '$.ProductName'),
			json_value(@sItem, '$.ProductDesc'),
			json_value(@sItem, '$.HsnCode'),
			cast(json_value(@sItem, '$.Quantity') as float),
			json_value(@sItem, '$.QtyUnit'),
			cast(json_value(@sItem, '$.TaxableAmount') as float)
		);

		set @nItem = @nItem + 1;
	end;

	select
		@sEwayBillNo                                  as EwayBillNo,
		t.ItemNo                                      as ItemNo,
		ltrim(rtrim(isnull(nullif(ltrim(rtrim(isnull(t.ProductName,''))),''), isnull(t.ProductDesc,'')))) as PartNo,
		ltrim(rtrim(isnull(nullif(ltrim(rtrim(isnull(t.ProductDesc,''))),''), isnull(t.ProductName,'')))) as ItemDescription,
		t.HsnCode                                     as HsnCode,
		isnull(t.Quantity, 0)                         as ItemQty,
		@sDocNo                                       as InvoiceNo,
		isnull(t.TaxableAmount, 0)                    as InvoiceAmount
	from #aItems t
	order by t.ItemNo;

	drop table #aItems;
	drop table #aParties;

end try
begin catch
	if cursor_status('local','oPartyCursor') >= 0
	begin
		close oPartyCursor;
		deallocate oPartyCursor;
	end;
	select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
	raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_Select_ConsignorParty') is not null drop function dbo.[lgt_sp_Select_ConsignorParty];
go
-- lgt_sp_Select_ConsignorParty    200 ,'%','%%','','',268436333,268435457
CREATE procedure lgt_sp_Select_ConsignorParty              
(            
    @nTopRows int ,                           
    @sUserSearchText varchar(30),       
    @sUmbrellaSearchText varchar(30),                          
    @sExcludeRowIds varchar(2000),    
    @nCustomer int = 0 ,  
    @sLoginBranchRowId int   =0,    
    @nLoggedInBusAccRowId int = 268435457         
)                 
as      
set NoCount on;
begin try  
if @nTopRows <=0  set @nTopRows= 1000;

    Declare @nActiveRowId int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');  
	Declare @nCorporateRowId int = dbo.rwf_fn_getAppListElmRowId('CUSTOMER_TYPES','CORPORATE_CUSTOMER');
    Declare @nWalkInRowId int = dbo.rwf_fn_getAppListElmRowId('CUSTOMER_TYPES','WALK-IN_ENQ.');
    --Declare @nCustRowId int = dbo.rwf_fn_getAppListElmRowId('CUSTOMER_TYPES','CORPORATE_CUSTOMER');

    Declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                    
    Declare @nRowCount int = 0, @nStartRow int = 0, @nEndRow int = 0, @nNoOfPages int = 0, @nEffectivePageNo int = 0;               
    Declare @nAreaRowId int = 0, @nDistrictRowId int = 0; 

   Create table #aResultData 
        (
            Code int primary key,
            Text varchar(200),
            OrderText varchar(10),
            CustType varchar(50),
            AddressCode int,
            AddressText varchar(400),
            AreaText varchar(100),
            AreaCode int,
            CityText varchar(100),
            CityCode int,
            BillingStationCode int,
            IsCreditAllowed bit,
            ServiceTaxByCode int,
            BillingPartyGstNo varchar(50)
        );

        insert into #aResultData
        (
            Code,Text,OrderText,CustType,AddressCode,AddressText,AreaCode,AreaText,CityCode,CityText,
            BillingStationCode,
            IsCreditAllowed,
            ServiceTaxByCode,
            BillingPartyGstNo	
        )
        select top (2000)
				bc.row_id,                     
				bc.cust_name,                  
				left(bc.cust_name, 3),         
				a.name,            
				bc.bc2primary_addr,            -- AddressCode
				NULL,                          -- AddressText
				NULL,                          -- AreaCode
				NULL,                          -- AreaText
				NULL,                          -- CityCode
				NULL,                          -- CityText
				bc.billing_station2branch,     
				bc.iscreditallowed,            
				isnull(bc.stax_app_to2app_elm,0), 
				bc.billing_party_gst_no        
        from tbl_bus_cust bc
		inner join TBL_APP_LIST_ELM a on bc.bc_type2app_elm=a.row_id
        where bc.bc_status2app_elm = @nActiveRowId
          and bc.cust_belongs2bus_ac = @nLoggedInBusAccRowId
          and ( @sUserSearchText is null  or @sUserSearchText = '' or bc.cust_name LIKE @sUserSearchText + '%')
        order by bc.cust_name;

		

						update r
							set
								AddressText = isnull(a.line1, '') + isnull(a.line2, ''),
								AreaCode    = a.address2area,
								AreaText    = ar.name,
								CityCode    = a.address2city,
								CityText    = c.city_name
							from #aResultData r
							inner join tbl_address a
								on a.row_id = r.AddressCode
							left join tbl_area ar
								on ar.row_id = a.address2area
							left join tbl_city c
								on c.row_id = a.address2city;


        select
            Code,
            Text,
            OrderText,
            CustType,
            AddressCode,
            AddressText,
            AreaText,
            AreaCode,
            CityText,
            CityCode,
            BillingStationCode,
            IsCreditAllowed,
            ServiceTaxByCode,
            BillingPartyGstNo
        from #aResultData
        order by Text;
  
    goto Normal_Exit;                                    
  
Custom_Error_Exit:                    
    raiserror (@sCustomErrMsg, 0, 0) with nowait;                      
  
Normal_Exit:                            
end try         
begin catch           
    select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();         
    raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;          
end catch;  

 IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectConsignorParty') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_SelectConsignorParty;
END
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_selectArea_Party_Master') is not null drop function dbo.[lgt_sp_selectArea_Party_Master];
go
CREATE procedure [dbo].[lgt_sp_selectArea_Party_Master]     --- lgt_sp_selectArea_Party_Master 12000,'%SAYYED NAGAR HADAPSAR 411028%','',''      
(                          
 @nTopRows int,                          
 @sUserSearchText varchar(30)='%',                          
 @sUmbrellaSearchText varchar(30)='%',                          
 @sExcludeRowIds varchar(2000)                     
 --@sRowId int                      
)        
                     
as                              
begin try                              
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                      
    
 select top 2000                          
  a.row_id as Code,     
  (a.name +' '+ a.pincode) as Text ,    
  -- +isnull( a.pincode ,'')as pincode,    
  a.pincode as pincode,    
  d.row_id as district_Code,    
  d.district_name as districtname_Text,    
  st.row_id as state_Code,    
  st.state_name as state_Text,    
  ct.row_id as city_Code,    
  ct.city_name as cityname_Text,    
  country.row_id as country_Code,    
  country.country_name as country_Text    
    
    
  from tbl_area a    
          
    inner  JOIN     --left      
            TBL_CITY ct ON a.area_belongs2city  = ct.row_id   
     inner JOIN        --left   
            TBL_DISTRICT d ON ct.city2district = d.row_id    
 inner join     --left    
   tbl_state st on d.district2state = st.row_id     
 inner join     --left    
   TBL_COUNTRY country on st.state2country = country.row_id    
      
 where ( @sUserSearchText = '' or @sUserSearchText = '%' or a.name LIKE '%' + @sUserSearchText + '%' or a.pincode LIKE '%' + @sUserSearchText + '%')              
  order by name              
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
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_SelectBranch') is not null drop function dbo.[lgt_sp_SelectBranch];
go
-- lgt_sp_SelectBranch 200,'%','','',''       
CREATE PROCEDURE lgt_sp_SelectBranch        
  @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000),              
 @sLoginBranchRowId int =null      
AS        
                   
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
      
 select top (@nTopRows)                  
  row_id as Code, branch_name as Text  from TBL_BRANCH       
  where      
     branch_name like @sUserSearchText        
  order by branch_name    
      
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
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_SelectBranch_Vehicle_Tat') is not null drop function dbo.[lgt_sp_SelectBranch_Vehicle_Tat];
go
CREATE procedure [dbo].[lgt_sp_SelectBranch_Vehicle_Tat]  
(                  
 @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000)            
-- @sLoginBranchRowId int              
)                  
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
      declare @branch_type2app_elm int;  
 select top (@nTopRows)                  
  row_id as Code, branch_name as Text  from TBL_BRANCH       
  where       
     branch_name like @sUserSearchText        
  order by branch_name      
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
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_SelectCollArea') is not null drop function dbo.[lgt_sp_SelectCollArea];
go
create procedure lgt_sp_SelectCollArea(  
 @nTopRows int,  
 @sUserSearchText varchar(30),  
 @sUmbrellaSearchText varchar(30),  
 @sExcludeRowIds varchar(2000),
 @sFromDate Date,
 @sToDate Date,
 @sFromBranches varchar(2000)
)     
as  
begin   
declare @aFromBranches table (branch_row_id int primary key);
insert into @aFromBranches (branch_row_id) 
	select a.row_id
	from tbl_branch a
	where exists (
		select cast(val as int) 
		from dbo.fn_String_To_Table(@sFromBranches, ',', 1) 
		where cast(val as int) = a.row_id
	);
  select distinct a.row_id as Code,name as Text
  from TBL_COLL_HEAD HD 
  inner join @aFromBranches b on b.branch_row_id=HD.coll_from_br2site
LEFT OUTER JOIN TBL_AREA a
ON a.row_id =HD.coll_to2area

where (HD.create_dt between @sFromDate and @sToDate )




end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_SelectConsigneeParty') is not null drop function dbo.[lgt_sp_SelectConsigneeParty];
go
-- lgt_sp_SelectConsigneeParty 2000,'%','%%','','',268436333,268435457
CREATE procedure lgt_sp_SelectConsigneeParty              
(            
    @nTopRows int,                           
    @sUserSearchText varchar(30),       
    @sUmbrellaSearchText varchar(30),                          
    @sExcludeRowIds varchar(2000),    
    @nCustomer int = 0 ,  
    @sLoginBranchRowId int   =0,    
    @nLoggedInBusAccRowId int = 268435457         
)                 
as              
begin try            
        
    declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                    
    declare @nRowCount int = 0, @nStartRow int = 0, @nEndRow int = 0, @nNoOfPages int = 0, @nEffectivePageNo int = 0;               
    declare @nAreaRowId int = 0, @nDistrictRowId int = 0;              
    declare @nActiveRowId int = (
        select TOP 1 b.row_id
        from tbl_app_list_elm b
        where b.elm_ref = 'ACTIVE'
    );                             
  
    declare @aCustTypes table (RowId int, CustType varchar(1));                 
        
    insert into @aCustTypes (RowId, CustType)    
    select row_id,
       CASE WHEN elm_ref = 'CORPORATE_CUSTOMER' THEN 'C'
            WHEN elm_ref = 'WALK-IN_ENQ.' THEN 'W'
       END
from tbl_app_list_elm
where elm_ref in ('WALK-IN_ENQ.','CORPORATE_CUSTOMER');                  
              
      ;WITH CustTypeLookup AS
    (
        SELECT CustType,
               MIN(RowId) AS RowId      -- guarantees only ONE RowId per type
        FROM @aCustTypes
        GROUP BY CustType
    )
    select top (2000)     
        a.row_id as Code,   
        a.cust_name as Text,     
        left(a.cust_name,3) as OrderText,             
        case               
            when (a.bc_type2app_elm = (select TOP 1 RowId from @aCustTypes where CustType = 'C')) then 'Corporate'              
            when (a.bc_type2app_elm = (select TOP 1 RowId from @aCustTypes where CustType = 'W')) then 'Walk In'              
        end as CustType,                       
        b.row_id as AddressCode,   
       -- b.line1 as AddressText,   
     RTRIM(
    COALESCE(b.line1, '') +
    CASE WHEN b.line1 IS NOT NULL AND b.line2 IS NOT NULL THEN ', ' ELSE '' END +
    COALESCE(b.line2, '')
) AS AddressText
,  
  area.name AS AreaText,   
  area.row_id AS AreaCode,   
  city.city_name as CityText,  
  city.row_id as CityCode,  
  
        a.billing_station2branch as BillingStationCode,   
        a.iscreditallowed as IsCreditAllowed,   
        isnull(a.stax_app_to2app_elm,0) as ServiceTaxByCode,              
        a.billing_party_gst_no as BillingPartyGstNo,              
        (select top 1 isnull(d.name,'')   
         from tbl_app_list_elm d   
         where d.row_id = a.buss_type2app_list_elm) as PartyBusinessType,              
        a.bus_cust_belongs2branch as Branch_code,  
  branch.branch_name as Branch_Text  
  FROM tbl_bus_cust a  
    LEFT JOIN TBL_ADDRESS b ON b.address2bus_cust = a.row_id  -- Join with address based on party2bus_cust  
    LEFT JOIN TBL_AREA area ON area.row_id = b.address2area -- Join to fetch Area Address  
 LEFT JOIN TBL_CITY city ON city.row_id = b.address2city  
 LEFT JOIN TBL_BRANCH branch ON branch.row_id = a.bus_cust_belongs2branch  
    JOIN tbl_app_list_elm c ON a.bc_status2app_elm = c.row_id                
    where isnull(a.is_sbp, 0) < 1              
      and c.row_id = @nActiveRowId    
   AND (a.party_belongsto_customer = @nCustomer OR @nCustomer = 0)  -- Show all data if @nCustomer is 0  
      and a.cust_belongs2bus_ac = @nLoggedInBusAccRowId    
   and a.bc_type2app_elm in (select RowId from @aCustTypes where CustType in ('W', 'C'))  
      and a.cust_name like @sUserSearchText;            
  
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
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_SelectCustomerMulti') is not null drop function dbo.[lgt_sp_SelectCustomerMulti];
go
-- exec [lgt_sp_SelectCustomerMulti] 200,'%','','',0,'268435552,268575195'
CREATE procedure [dbo].[lgt_sp_SelectCustomerMulti]        
(                        
 @nTopRows int,                        
 @sUserSearchText varchar(30),                        
 @sUmbrellaSearchText varchar(30),                        
 @sExcludeRowIds varchar(2000) ,                 
 @LoginUserRowId  int =0 ,
 @ExcludeCode VARCHAR(max) = ''
)      
                   
as                            
begin try                            
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                    
   declare @CustRowId int;
  select @CustRowId= row_id from TBL_APP_LIST_ELM where name like '%Corporate Customer%'
  --select @CustRowId
	  select  a.row_id as Code, a.cust_name as Text from tbl_bus_cust a  
	    -- left JOIN tbl_app_list_elm c ON a.bc_type2app_elm = c.row_id   

	  where  a.row_id in (select warehouse2bus_cust from tbl_warehouseStock) and a.bc_type2app_elm = @CustRowId
	      and (
            ISNULL(@ExcludeCode, '') = ''
            OR a.row_id NOT IN (
                SELECT TRY_CAST(items AS INT) FROM dbo.Split(@ExcludeCode, ',')
                WHERE ISNUMERIC(items) = 1
            )
        )
       
        AND a.cust_name LIKE @sUserSearchText
    ORDER BY a.cust_name;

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
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_SelectItemsCn') is not null drop function dbo.[lgt_sp_SelectItemsCn];
go
-- lgt_sp_SelectItemsCn 500,'%','','',''       
  
CREATE PROCEDURE lgt_sp_SelectItemsCn        
  @nTopRows int,                  
 @sUserSearchText varchar(30),                  
 @sUmbrellaSearchText varchar(30),                  
 @sExcludeRowIds varchar(2000),              
 @sLoginBranchRowId int =null      
AS        
                   
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
      
 select top (@nTopRows)                  
  applst.row_id as Code, applst.name as Text  
  from TBL_APP_LIST_ELM applst         
  where      
     applst.name like @sUserSearchText 
	 And applst.list_elm2app_list = 268435480
  order by applst.name    
      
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
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_SelectPartyForIndent') is not null drop function dbo.[lgt_sp_SelectPartyForIndent];
go
-- lgt_sp_SelectPartyForIndent 1500,'%','%%','','',268436333,268435457
CREATE PROCEDURE lgt_sp_SelectPartyForIndent            
(          
    @nTopRows INT,                         
    @sUserSearchText VARCHAR(30),     
    @sUmbrellaSearchText VARCHAR(30),                        
    @sExcludeRowIds VARCHAR(2000),  
    @nCustomer INT = 0,
    @sLoginBranchRowId INT = 0,  
    @nLoggedInBusAccRowId INT = 268435457       
)               
AS            
BEGIN TRY          
      
    DECLARE @sErrMsg NVARCHAR(1000), @nErrServ SMALLINT, @nErrState SMALLINT, @sCustomErrMsg VARCHAR(255) = '';                                  
    DECLARE @nRowCount INT = 0, @nStartRow INT = 0, @nEndRow INT = 0, @nNoOfPages INT = 0, @nEffectivePageNo INT = 0;             
    DECLARE @nAreaRowId INT = 0, @nDistrictRowId INT = 0;            

    DECLARE @nActiveRowId INT = ( 
        SELECT top 1 b.row_id   
        FROM tbl_app_list_elm b
        JOIN tbl_app_list a ON b.list_elm2app_list = a.row_id  
        WHERE b.elm_ref = 'ACTIVE'
		AND a.name = 'Object Status'
    );             

    DECLARE @aCustTypes TABLE (RowId INT, CustType VARCHAR(1));               
      
    INSERT INTO @aCustTypes  
    SELECT top 1 b.row_id, LEFT(b.elm_ref, 1)  
    FROM tbl_app_list a
    JOIN tbl_app_list_elm b ON b.list_elm2app_list = a.row_id            
    WHERE a.name = 'Account Types'          
      AND b.elm_ref IN ('CORPORATE_CUSTOMER');                

    SELECT TOP (@nTopRows)   
        a.row_id AS Code, 
        a.cust_name AS Text,   
        LEFT(a.cust_name, 3) AS OrderText,           
        CASE             
            WHEN (a.bc_type2app_elm In (SELECT top 1 RowId FROM @aCustTypes WHERE CustType = 'C')) THEN 'Corporate'            
        END AS CustType,                     
        b.row_id AS AddressCode, 
        LTRIM(RTRIM(ISNULL(b.line1, '') + CASE WHEN b.line2 IS NULL OR b.line2 = '' THEN '' ELSE ', ' + b.line2 END)) AS AddressText,
        area.name AS AreaText, 
        area.row_id AS AreaCode, 
        city.city_name AS CityText,
        city.row_id AS CityCode,
        a.billing_station2branch AS BillingStationCode, 
        a.iscreditallowed AS IsCreditAllowed, 
        ISNULL(a.stax_app_to2app_elm, 0) AS ServiceTaxByCode,            
        a.billing_party_gst_no AS BillingPartyGstNo,            
        (SELECT TOP 1 ISNULL(d.name, '') 
         FROM tbl_app_list_elm d 
         WHERE d.row_id = a.buss_type2app_list_elm) AS PartyBusinessType,            
        a.bus_cust_belongs2branch AS Branch_code,
        branch.branch_name AS Branch_Text
    FROM tbl_bus_cust a
    LEFT JOIN TBL_ADDRESS b ON b.row_id = a.bc2primary_addr  
    LEFT JOIN TBL_AREA area ON area.row_id = b.address2area
    LEFT JOIN TBL_CITY city ON city.row_id = area.area_belongs2city
    LEFT JOIN TBL_BRANCH branch ON branch.row_id = a.bus_cust_belongs2branch
    JOIN tbl_app_list_elm c ON a.bc_status2app_elm = c.row_id              
    WHERE ISNULL(a.is_sbp, 0) < 1            
        AND c.row_id = @nActiveRowId  
      --AND (a.party_belongsto_customer = @nCustomer OR @nCustomer = 0)  
      --AND a.cust_belongs2bus_ac = @nLoggedInBusAccRowId  
      AND a.bc_type2app_elm IN (SELECT RowId FROM @aCustTypes WHERE CustType = 'C')
	  And a.bc_type2app_elm is Not Null
      AND a.cust_name LIKE @sUserSearchText;          
    GOTO Normal_Exit;                                  

Custom_Error_Exit:                  
    ;RAISERROR (@sCustomErrMsg, 0, 0) WITH NOWAIT;                    

Normal_Exit:                          
END TRY       
BEGIN CATCH         
    SELECT @sErrMsg = ERROR_MESSAGE(), @nErrServ = ERROR_SEVERITY(), @nErrState = ERROR_STATE();       
    ;RAISERROR (@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;        
END CATCH;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_SelectSupplierParts') is not null drop function dbo.[lgt_sp_SelectSupplierParts];
go
-- lgt_sp_SelectSupplierParts  500,'%','%%','',''      
CREATE procedure lgt_sp_SelectSupplierParts (                              
 @nTopRows int,                              
 @sUserSearchText varchar(30),                              
 @sUmbrellaSearchText varchar(30),                              
 @sExcludeRowIds varchar(2000),        
 @nPartyRowId int = 0                   
)                              
as                                  
begin try              
                           
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                              
               
  select --top (1500)          
  row_id as Code, part_no as Text,         
  discription part_discription ,        
  part_no2bus_cust partyRowId          
  from TBL_PART_MASTER          
  where       
  (part_no2bus_cust=0 or part_no2bus_cust=@nPartyRowId)   and      
   (part_no like @sUmbrellaSearchText+'%' )  or      
   (discription like @sUmbrellaSearchText+'%' )        
              
          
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
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_SelectVehicleNos') is not null drop function dbo.[lgt_sp_SelectVehicleNos];
go

create procedure [dbo].[lgt_sp_SelectVehicleNos] (
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)
as    
begin
	select top (@nTopRows)
		a.row_id as Code, a.rto_no as Text, 
		b.type_id as VehicleType,  c.elm_ref as VehicleNature, d.cust_name as VehicleVendor
	from tbl_vehicle_master a, tbl_vehicle_type b, tbl_app_list_elm c, tbl_bus_cust d
	where a.vehicle2vehicle_type = b.row_id 
	and   a.vehicle_ownership2app_elm = c.row_id
	and   a.veh_vendor2account = d.row_id
	order by a.rto_no;
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_SelectVehicleNumber') is not null drop function dbo.[lgt_sp_SelectVehicleNumber];
go
-- lgt_sp_SelectVehicleNumber 500,'%','%%','',268436333
CREATE PROCEDURE [dbo].[lgt_sp_SelectVehicleNumber]   
(  
    @nTopRows INT = 10,                      
    @sUserSearchText VARCHAR(30) = '',                      
    @sUmbrellaSearchText VARCHAR(30) = '',                      
    @sExcludeRowIds VARCHAR(2000) = NULL,                 
    @sLoginBranchRowId INT = 0               
)                      
AS                          
BEGIN TRY      
    -- Declare error handling variables  
    DECLARE @sErrMsg NVARCHAR(1000),   
            @nErrServ SMALLINT,   
            @nErrState SMALLINT;  
  
    -- Validate input  
    IF @nTopRows <= 0  
    BEGIN  
       set @nTopRows =500  
    END;  
    -- Fetch the top rows with vehicle details  
    SELECT TOP (@nTopRows)                      
        vm.row_id AS Code,   
        vm.rto_no AS Text,   
        vt.type_id AS VehicleType_Text,  
          vt.row_id AS VehicleType_Code,  
  
        bt.cust_name AS VehicleVendor_Text,  
          bt.row_id AS VehicleVendor_Code  
  
    FROM   
        TBL_VEHICLE_MASTER vm  
    LEFT JOIN   
        TBL_VEHICLE_TYPE vt   
        ON vm.vehicle2vehicle_type = vt.row_id  
    LEFT JOIN   
        TBL_BUS_CUST bt   
        ON vm.veh_vendor2account = bt.row_id  
    WHERE           
        vm.rto_no LIKE '%' + @sUserSearchText + '%'  
        --AND   
        --(bt.bc_type2app_elm = 268435514 OR bt.bc_type2app_elm IS NULL)  
        AND   
        (@sExcludeRowIds IS NULL OR ',' + REPLACE(@sExcludeRowIds, ' ', '') + ',' NOT LIKE '%,' + CAST(vm.row_id AS VARCHAR(20)) + ',%') /* no STRING_SPLIT: compatibility level 100 */  
    ORDER BY   
        vm.rto_no;  
END TRY                          
BEGIN CATCH                           
    -- Handle errors  
    SELECT @sErrMsg = ERROR_MESSAGE(),   
           @nErrServ = ERROR_SEVERITY(),   
           @nErrState = ERROR_STATE();  
    RAISERROR(@sErrMsg, @nErrServ, @nErrState);  
END CATCH;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_SelectVehicleType') is not null drop function dbo.[lgt_sp_SelectVehicleType];
go
CREATE procedure lgt_sp_SelectVehicleType (                      
 @nTopRows int,                      
 @sUserSearchText varchar(30),                      
 @sUmbrellaSearchText varchar(30),                      
 @sExcludeRowIds varchar(2000)                 
 ,@sLoginBranchRowId int   =0               
)                      
as                          
begin try      
                   
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                      
      declare @vehicle_status2app_elm int;      
 select top (@nTopRows)                      
  row_id as Code, type_id as Text  from TBL_VEHICLE_TYPE         
  where           
     type_id like @sUserSearchText            
  order by type_id          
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
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_to_pay_paid_pending_detail_grid') is not null drop function dbo.[lgt_sp_to_pay_paid_pending_detail_grid];
go
CREATE procedure lgt_sp_to_pay_paid_pending_detail_grid(  
   
 @sPayType varchar(200),  
 @sToDate varchar(10),  
 @sToBranches varchar(max),  
 @sUseAllData varchar(1)   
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
 declare @nDeliveredStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED');  
 declare @nCancelStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CANCELLED');  
 declare @nReturnStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','RETURNED');  
 declare @nClosedStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','LR_STATUS_CLOSED');  
 declare @nDeliveryPlannedStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERY_PLANNED');  
 declare @nDispatchedStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DISPATCHED');  
  
  
   
   
 declare @aToBranches table (branch_row_id int primary key);  
 declare @aPayTypeRowIds table (app_elm_row_id int primary key);   
 declare @aBilledRowIds table (row_id int primary key);   
   
 declare @aSiteCntrBranches table (  
   site_row_id int primary key, site_branch_name varchar(100), cntr_row_id int, cntr_branch_name varchar(100)  
  );  
  if @sUseAllData='1'  
  begin  
  
 SET @sToDate = CONVERT(VARCHAR(10), GETDATE(), 120);  
 insert into @aToBranches (branch_row_id)   
 select a.row_id  
 from tbl_branch a  
 where a.branch_status2app_elm=@nActiveStatusRowId  
  
 insert into @aPayTypeRowIds (app_elm_row_id)   
 select b.row_id   
 from tbl_app_list a, tbl_app_list_elm b  
 where b.list_elm2app_list = a.row_id  
 and   a.list_ref = 'LR_PAYMENT_TYPES'  
   
 end  
 else  
 begin  
   
   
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
 and   b.elm_ref in (select val from dbo.fn_String_To_Table(@sPayType, ',',1))  
   
 end  
  
             
             
;WITH CTE_BilledRowIds AS  
(  
    SELECT L.ROW_ID  
    FROM dbo.TBL_LR_HEAD L WITH (NOLOCK)  
    INNER JOIN TBL_LR_CHARGES LC WITH (NOLOCK)  
        ON LC.lr_chrg_item2lr_head = L.row_id  
   INNER JOIN @aPayTypeRowIds pay_type  
    ON pay_type.app_elm_row_id = l.lr_payment_type2app_elm  
    INNER JOIN TBL_CHALLEN_HEAD C WITH (NOLOCK)  
        ON C.row_id = LC.lr_chrg_challan2challen  
       AND C.chal_sale_sub_type IN ('CS','CR')  
       AND (C.chal_note <> 'Cash Bill Create from Temposheet, return from tempo settlement'  
            OR C.chal_note IS NULL)  
    INNER JOIN TBL_APP_LIST_ELM AA WITH (NOLOCK)  
        ON AA.row_id = LC.lr_chrg_bp2app_elm  
       AND AA.elm_ref IN ('TEMPOSHEET','BILLING_BP')  
  
    UNION ALL  
  
    SELECT L.ROW_ID  
    FROM dbo.TBL_LR_HEAD L WITH (NOLOCK)  
    INNER JOIN TBL_LR_CHARGES LC WITH (NOLOCK)  
        ON LC.lr_chrg_item2lr_head = L.row_id  
    INNER JOIN @aPayTypeRowIds pay_type  
    ON pay_type.app_elm_row_id = l.lr_payment_type2app_elm  
    INNER JOIN TBL_CHALLEN_HEAD C WITH (NOLOCK)  
        ON C.row_id = LC.lr_chrg_challan2challen  
       AND C.chal_sale_sub_type IN ('CS','CR')  
       AND (C.chal_note <> 'Cash Bill Create from Temposheet, return from tempo settlement'  
            OR C.chal_note IS NULL)  
    INNER JOIN TBL_APP_LIST_ELM AA WITH (NOLOCK)  
        ON AA.row_id = LC.lr_chrg_bp2app_elm  
       AND AA.elm_ref IN ('TEMPOSHEET','BILLING_BP','BOOKING_BP')  
  
    UNION ALL  
  
    SELECT lr.row_id  
    FROM tbl_lr_head lr WITH (NOLOCK)  
    INNER JOIN TBL_settlement_detail sd WITH (NOLOCK)  
        ON sd.lr2lr_head = lr.row_id  
    INNER JOIN TBL_APP_LIST_ELM ap WITH (NOLOCK)  
        ON ap.row_id = sd.payment_status2app_elm  
    WHERE ap.elm_ref IN ('NEFT_BILL','RTGS','CASH','CHEQUE')  
  
    UNION ALL  
  
    SELECT lr.row_id  
    FROM tbl_lr_head lr WITH (NOLOCK)  
    INNER JOIN TBL_CHALLEN_DETAILS_SALES sd WITH (NOLOCK)  
        ON sd.chal_for2challr_head = lr.row_id  
    INNER JOIN tbl_challen_head_sales ch WITH (NOLOCK)  
        ON ch.row_id = sd.chal_for2chal_head  
  INNER JOIN @aPayTypeRowIds pay_type  
    ON pay_type.app_elm_row_id = lr.lr_payment_type2app_elm  
    WHERE  ISNULL(ch._f_obj_id,0) IN (20,1001,0)  
      AND ISNULL(ch.isfinal,0) = 1  
)  
  
INSERT INTO @aBilledRowIds (row_id)  
SELECT DISTINCT row_id  
FROM CTE_BilledRowIds;  
  
          
  
  
create TABLE #topaypaidpendingdata   
(  
    lr_id nvarchar(500),  
 lr_row_id int,  
    lr_status          Nvarchar(2000),  
 lr_status_row_id               int,  
 from_branch nvarchar(200),  
 from_branch_row_id int,  
 to_branch nvarchar(200),  
 to_branch_row_id int,  
 currunt_branch nvarchar(200),  
 currunt_branch_row_id int,   
 consignee nvarchar(500),  
 consignee_row_id int,   
 consignor nvarchar(500),  
 consignor_row_id int,   
 billing_party nvarchar(500),  
 billing_party_row_id int,  
 billing_station nvarchar(500),  
 billing_station_row_id int,  
 delivery_type nvarchar(500),  
 delivery_type_row_id int,  
 pay_type nvarchar(500),  
 pay_type_row_id int,  
 lr_type nvarchar(500),  
 lr_type_row_id int,    
 lr_create_date date,  
 lar_no nvarchar(500),  
 lar_date date,  
 cs_no nvarchar(500),  
 cs_date date,  
 lr_total_amount  nvarchar(1000)  
);  
  
    
                                                                
                                            
 INSERT INTO #topaypaidpendingdata (  
   lr_status_row_id,from_branch_row_id,to_branch_row_id,currunt_branch_row_id,consignor_row_id,consignee_row_id,billing_party_row_id  
   ,pay_type_row_id,lr_type_row_id,billing_station_row_id,delivery_type_row_id,  
   lr_id,lr_row_id,lr_create_date,lr_total_amount,lar_no,lar_date  
)  
SELECT distinct  
    l.lr_ops_status2app_elm,  
    l.lr_frm2branch,  
    l.lr_to2branch,  
    l.lr_current_br2site,  
    l.lr_con2bc_cust,  
    l.lr_cor2bc_cust,  
    l.lr_billingparty2bc_cust,  
    l.lr_payment_type2app_elm,  
    l.lr_type2app_elm,  
    l.billing_station2branch,  
    l.lr_del_typ2app_elm,  
    l.lr_id,  
    l.row_id,  
    l.creation_dt,  
    l.grand_total,  
 '' lar_numer,  
 '' TUR_Date  
FROM tbl_LR_head l  
  
INNER JOIN @aToBranches tobr  
    ON tobr.branch_row_id =  
       CASE   
           WHEN l.lr_payment_type2app_elm = @nToPayRowId  
           THEN l.lr_current_br2site  
           ELSE l.lr_frm2branch  
       END  
  
INNER JOIN @aPayTypeRowIds pay_type  
    ON pay_type.app_elm_row_id = l.lr_payment_type2app_elm  
  
LEFT JOIN @aBilledRowIds vb   
    ON vb.row_id = l.row_id  
  
WHERE vb.row_id IS NULL AND  
    l.creation_dt <= @sToDate ;  
  
  
        
       
       
      
    
  
    
  
   ----     Update all app list elm   
   update gd  
   set   
   gd.pay_type=lr_pay_type.name,    
   gd.lr_type=lr_type.name,  
   gd.from_branch = fb.branch_name,  
   gd.to_branch = tb.branch_name,  
   gd.currunt_branch = cb.branch_name,  
   gd.billing_station = bs.branch_name,   
   gd.consignee = cone.cust_name,    
   gd.consignor=con.cust_name,  
   gd.billing_party=con.cust_name,  
   gd.delivery_type=del_type.name,  
  gd.lr_status=st.name  
   from #topaypaidpendingdata gd  
     
   left join tbl_app_list_elm lr_pay_type with(nolock) on lr_pay_type.row_id=gd.pay_type_row_id  
   left join tbl_app_list_elm st with(nolock) on st.row_id=gd.lr_status_row_id  
   left join tbl_app_list_elm lr_type with(nolock) on lr_type.row_id=gd.lr_type_row_id  
    left join tbl_app_list_elm del_type with(nolock) on del_type.row_id=gd.delivery_type_row_id  
   left join tbl_branch fb with(nolock) on fb.row_id=gd.from_branch_row_id  
   left join tbl_branch cb with(nolock) on cb.row_id=gd.currunt_branch_row_id  
   left join tbl_branch tb with(nolock) on tb.row_id=gd.to_branch_row_id  
   left join tbl_branch bs with(nolock) on bs.row_id=gd.billing_station_row_id  
    left join tbl_bus_cust cone with(nolock) on cone.row_id=gd.consignee_row_id  
   left join tbl_bus_cust con with(nolock) on con.row_id=gd.consignor_row_id  
    left join tbl_bus_cust bill with(nolock) on bill.row_id=gd.billing_party_row_id  
     
   select     
   d.lr_id as GcNo,  
     
 CONVERT(VARCHAR(10), lr_create_date, 120) as lr_create_date,  
 from_branch ,  
 to_branch ,  
 currunt_branch ,   
 consignee ,   
 consignor,  
 billing_party,  
 isnull(d.billing_station,'') as billing_station,  
 delivery_type,  
 d.lr_type,  
 pay_type,  
 lr_status,  
  isnull(lar_no,'') as lar_no,  
 isnull(CONVERT(VARCHAR(10), lar_date, 120),'') as lar_date,  
   
 lr_total_amount   
   
  FROM #topaypaidpendingdata d   
  
  
ORDER BY d.lr_status, d.lr_create_date;                                                                 
     
 print concat(cast(getdate() as varchar), ' Debug 04 report execution completed');    
final_exit:  
   
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.rwf_sp_getActiveReportConfiguration') is not null drop function dbo.[rwf_sp_getActiveReportConfiguration];
go

create procedure rwf_sp_getActiveReportConfiguration(
	@sReportId varchar(200), 
	@nReportType int	
)   
as
begin 
	declare @nReportRowId int = (select row_id from s_report_config	where report_id = @sReportId and report_type = @nReportType and active = 1);
	
	select row_id, report_id, report_type, active, title, logical_sql_id, pageload_method_name, comments, create_date, modify_date
	from s_report_config
	where row_id = @nReportRowId;
	
	select row_id, column_config2report, version, active, column_definations, report_unique_column, comments, create_date, modify_date
	from s_report_column_config
	where column_config2report = @nReportRowId
	and   active = 1;		
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.rwf_sp_getActualSqlObjectNameOrQuery') is not null drop function dbo.[rwf_sp_getActualSqlObjectNameOrQuery];
go

create procedure rwf_sp_getActualSqlObjectNameOrQuery(
	@sLogicalSqlId varchar(200)
)   
as
begin 
	select 
		row_id, sql_logical_id, version, active, sql_actual_name, sql_type, 
		isnull(version_comments,'') as version_comments, isnull(sql_query,'') as sql_query,
		create_date, modify_date
	from s_logical_sql_config 
	where sql_logical_id = @sLogicalSqlId 
	and active = 1;
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.rwf_sp_getAllReportTypeWiseConfigurations') is not null drop function dbo.[rwf_sp_getAllReportTypeWiseConfigurations];
go

create procedure rwf_sp_getAllReportTypeWiseConfigurations(
	@nReportType int	
)   
as
begin 
	select row_id, report_id, report_type, active, title, logical_sql_id, pageload_method_name, comments, create_date, modify_date
	from s_report_config
	where report_type = @nReportType;
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.rwf_sp_getAppVariables') is not null drop function dbo.[rwf_sp_getAppVariables];
go

create procedure rwf_sp_getAppVariables(
	@sAppVarNames varchar(2000),
	@sAccessClassRowId varchar(15)='-1'
)	
as 
begin
	declare @aAppVars table (
		row_id int primary key,
		var_name varchar(100),
		is_scalar bit
	);	
	
	declare @aUnmappedAppVars table (
		row_id int primary key,
		var_name varchar(100)
	);		
	
	/* Dummy app variables area */
	declare @nOdcBranchRowId int = (  
		select row_id from tbl_branch   
		where branch_name = (select def_value from tbl_app_config_var where var_name = 'ODC_BRANCH')  
	);  
	declare @sRwfOdcBranch varchar(800) = '';  
   
	set @nOdcBranchRowId = isnull(@nOdcBranchRowId, -2);  
	if (@nOdcBranchRowId < 0)   
		set @sRwfOdcBranch = '-2,ODC Branch Not Found';  
	else   
		set @sRwfOdcBranch = (select concat(cast(row_id as varchar),',',branch_name) from tbl_branch where row_id = @nOdcBranchRowId);  
  
	/* get all passed app variables as scalar or non scalar flags */
  	insert into @aAppVars
		select a.row_id, upper(a.var_name), 
			case when b.elm_ref = 'LIST_OF_STRINGS' then 0 else 1 end as is_scalar
			from tbl_app_config_var a, tbl_app_list_elm b,
				(select upper(val) as value from dbo.fn_String_To_Table(@sAppVarNames, ',',1)) c
		where a.datatypes2app_elm = b.row_id
		and 	upper(a.var_name) = upper(c.value)
		and   len(ltrim(rtrim(a.var_name))) > 0;  
		
	insert into @aUnmappedAppVars
		select appvar.row_id, appvar.var_name
		from @aAppVars as appvar
		where appvar.is_scalar = 0
		and appvar.row_id not in (
			select distinct a.row_id
			from tbl_app_config_var a, tbl_config_var_access_cls b, tbl_access_class c, @aAppVars d
			where b.shared_var2app_cfg_var = a.row_id
			and   b.shared2access_cls = c.row_id
			and   a.row_id = d.row_id
			and   d.is_scalar = 0
			and   c.row_id = cast(@sAccessClassRowId as int)
		);	
  
	select coreqry.* from 
	(  
			select a.def_value as app_var_value, upper(a.var_name) as app_var_name   
			from tbl_app_config_var a, @aAppVars b
			where a.row_id = b.row_id
			and   b.is_scalar = 1
		union all  			
			select b.def_value as app_var_value, upper(a.var_name) as app_var_name   
			from tbl_app_config_var a, tbl_config_var_access_cls b, tbl_access_class c, @aAppVars d
			where b.shared_var2app_cfg_var = a.row_id
			and   b.shared2access_cls = c.row_id
			and   a.row_id = d.row_id
			and   d.is_scalar = 0
			and   c.row_id = cast(@sAccessClassRowId as int)
		union all
			select a.def_value as app_var_value, upper(a.var_name) as app_var_name   
			from tbl_app_config_var a, @aUnmappedAppVars b
			where a.row_id = b.row_id
		union all  
			select @sRwfOdcBranch as app_var_value, 'RWF_ODC_BRANCH' as app_var_name  
	) coreqry   
	order by coreqry.app_var_name;  
end
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.rwf_sp_getLegacySessionData') is not null drop function dbo.[rwf_sp_getLegacySessionData];
go

create procedure rwf_sp_getLegacySessionData(
	@sLegacySessionId varchar(200)
)	
as 
begin  
	select legacy_session_id, legacy_session_data		
	from s_legacy_session_data
	where legacy_session_id = @sLegacySessionId;
end
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.rwf_sp_getNewRowId') is not null drop function dbo.[rwf_sp_getNewRowId];
go
create procedure rwf_sp_getNewRowId(@sSeqObjectName varchar(500), @nNewRowId int output)
as
begin
	declare @sSqlQry nvarchar(500) = '', @sRowIdParam nvarchar(100) = '@nNewRowId int output';

	set @sSqlQry = replace('set @nNewRowId = (next value for {0});','{0}', @sSeqObjectName);
	exec sp_executesql @sSqlQry, @sRowIdParam, @nNewRowId = @nNewRowId output;
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.rwf_sp_getPageDropdownLists') is not null drop function dbo.[rwf_sp_getPageDropdownLists];
go
  
create procedure rwf_sp_getPageDropdownLists
(  
 @sAppListRefNames varchar(2000),
 @lFilterOnActive bit = 0	
)   
as   
begin   
	declare @nListRowId int = 0, @lIsAppListDataCleaned bit = (select cast(def_value as bit) from TBL_APP_CONFIG_VAR where upper(var_name) = 'RWF_IS_APPLIST_ACTIVE_FLAG_CLEANED');	

	declare @aDropdownLists table (    
		AppListRowId int null,    
		AppListName varchar(150) null,    
		Code int null,    
		Text varchar(150) null,    
		RefText varchar(150) null,  
		IsDefault int null, 
		Position  int null 
	 ); 
	
	/* Either app variable not present in DB or value is null */
	set @lIsAppListDataCleaned = isnull(@lIsAppListDataCleaned,0);
	
	if (@lFilterOnActive = 1 and @lIsAppListDataCleaned = 1)
		insert into @aDropdownLists
			select  
			a.row_id as AppListRowId, a.list_ref as AppListName, b.row_id as Code, b.name as Text,
			b.elm_ref as RefText, cast(is_default as bit) as IsDefault, b.pos as Position  
			from tbl_app_list a, tbl_app_list_elm b  
			where b.list_elm2app_list = a.row_id  
			and isnull(b.active,1) = 1
			and a.list_ref in (select val from dbo.fn_String_To_Table(@sAppListRefNames, ',',1))  
			and a.list_ref not in ('VEHICLE_TYPES');
	else 
		insert into @aDropdownLists
			select  
			a.row_id as AppListRowId, a.list_ref as AppListName, b.row_id as Code, b.name as Text,
			b.elm_ref as RefText, cast(is_default as bit) as IsDefault, b.pos as Position  
			from tbl_app_list a, tbl_app_list_elm b  
			where b.list_elm2app_list = a.row_id  	
			and a.list_ref in (select val from dbo.fn_String_To_Table(@sAppListRefNames, ',',1))  
			and a.list_ref not in ('VEHICLE_TYPES');
	
 if charindex('BRANCH', @sAppListRefNames) > 0    
  insert into @aDropdownLists     
   select @nListRowId as RowId, 'BRANCH' as ListName, row_id as Code, branch_name as Text, null as RefText  ,0 as IsDefault,1 as Position   
   from tbl_branch
   where branch_status2app_elm = 268435547
 --  where row_id in (    
 --   select distinct a.billing_station2branch     
 --   from tbl_bus_cust a, tbl_app_list_elm b    
 --   where  branch_status2app_elm = 268435547
	----a.bc_status2app_elm = b.row_id    
 --  -- and   b.elm_ref = 'ACTIVE'    
 --   --and   a.billing_station2branch > 0    
 --   );    
    
      IF CHARINDEX('PO_NUMBER', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'PO_NUMBER' As ListName,
	 row_id As Code,
	 po_number As Text,
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_PURCHASE_ORDER_HEAD
end;


if charindex('DOC_TYPE', @sAppListRefNames) > 0 
begin

SET @nListRowId = @nListRowId + 1;
	insert into @aDropdownLists  
	select 
		@nListRowId as RowId, 
		'DOC_TYPE' as ListName,
		doc.row_id as Code, 
		CASE 
        WHEN doc.row_id = 268435633 THEN 'DRS' 
        ELSE doc.doc_type 
    END AS Text, 
		null as RefText,
		0 as IsDefault, 
		1 as Position
	from 
		TBL_DOCUMENT_TYPES doc
		where
		doc.row_id in (268435577, 268435574,268435633)
	end;

	if charindex('MONTH', @sAppListRefNames) > 0    
 begin    
  set @nListRowId = @nListRowId + 1;    
  insert into @aDropdownLists    
   select @nListRowId as RowId, 'MONTH' as ListName,Month_No as Code, Month_Name as Text, upper(Month_Name) as RefText  ,0 as IsDefault,1 as Position   
          from dbo.Fun_Get_ALL_Months 
 end;
IF CHARINDEX('SUPPLIER', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'SUPPLIER' As ListName,
	 row_id As Code,
	cust_name As Text,
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_BUS_CUST
end;
IF CHARINDEX('SUPPLIER', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'SUPPLIER' As ListName,
	 row_id As Code,
	cust_name As Text,
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_BUS_CUST
	end;
IF CHARINDEX('SUPPLIER', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'SUPPLIER' As ListName,
	 row_id As Code,
	cust_name As Text,
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_BUS_CUST

end;
    
 if charindex('CONTRACT_CHARGE_HEADS', @sAppListRefNames) > 0    
 begin    
  set @nListRowId = @nListRowId + 1;      
  insert into @aDropdownLists     
   select @nListRowId as RowId, 'CONTRACT_CHARGE_HEADS' as ListName, row_id as Code, title as Text, null as RefText ,0 as IsDefault,1 as Position    
   from tbl_chrg_head     
   where row_id not in (    
    select c.row_id    
    from tbl_chrg_tmpl_det a, tbl_chrg_tmpl_def b, tbl_chrg_head c    
    where a.chrg_tmpl_det2chrg_tmpl_def = b.row_id    
    and   a.chrg_tmpl_det2chrg_head = c.row_id    
    and   upper(b.tml_id) = 'CONTRACT'    
    );    
 end;        
     
 if charindex('LR_CHARGE_HEADS', @sAppListRefNames) > 0    
 begin    
  set @nListRowId = @nListRowId + 1;     
  insert into @aDropdownLists     
   select @nListRowId as RowId, 'LR_CHARGE_HEADS' as ListName, row_id as Code, title as Text, title as RefText   ,0 as IsDefault,1 as Position  
   from tbl_chrg_head     
   where row_id in (    
    select c.row_id    
    from tbl_chrg_tmpl_det a, tbl_chrg_tmpl_def b, tbl_chrg_head c, tbl_bus_acc d    
    where a.chrg_tmpl_det2chrg_tmpl_def = b.row_id    
    and   a.chrg_tmpl_det2chrg_head = c.row_id    
   -- and   d.row_id = @nLoginBusAccRowId    
    and   d.lr_charges2chrg_tmpl = b.row_id    
    );    
 end;    
      
 if charindex('VEHICLE_TYPES', @sAppListRefNames) > 0    
 begin    
  set @nListRowId = @nListRowId + 1;    
  insert into @aDropdownLists    
   select 0 as RowId, 'VEHICLE_TYPES' as ListName, a.row_id as Code, a.type_id as Text, a.row_id as RefText     ,0 as IsDefault,1 as Position 
  -- select @nListRowId as RowId, 'VEHICLE_TYPES' as ListName, a.row_id as Code,  (a.type_id +' | '+ cast(a.carry_capacity as varchar)) as Text, null as RefText     
   from tbl_vehicle_type a, tbl_app_list_elm b    
   where a.vehicle_status2app_elm = b.row_id    
   and   b.elm_ref = 'ACTIVE';    
 end;    
  
  if charindex('VEHICLE_TYPES_CAPACITY', @sAppListRefNames) > 0    
 begin    
  set @nListRowId = @nListRowId + 1;    
  insert into @aDropdownLists    
   select @nListRowId as RowId, 'VEHICLE_TYPES_CAPACITY' as ListName, a.row_id as Code,  cast(a.carry_capacity as varchar) as Text, a.row_id as RefText  ,0 as IsDefault,1 as Position    
   from tbl_vehicle_type a, tbl_app_list_elm b    
   where a.vehicle_status2app_elm = b.row_id    
   and   b.elm_ref = 'ACTIVE';    
 end;  
 if charindex('TDS_NATURE', @sAppListRefNames) > 0 
 BEGIN
	insert into @aDropdownLists  
	select @nListRowId as RowId, 'TDS_NATURE' as ListName,tds.row_id as Code, tds.tds_nature as Text,null as RefText  ,0 as IsDefault,1 as Position
	from 
		TBL_TDS_NATURE tds
	 join 
		TBL_APP_LIST_ELM b ON tds.tds_nature2app_elm = b.row_id
	where 
		LTRIM(RTRIM(upper(b.elm_ref))) = 'ACTIVE'
		end;
  
 if charindex('LR_MODIFICATION_REASONS', @sAppListRefNames) > 0    
 begin    
  set @nListRowId = @nListRowId + 1;    
  insert into @aDropdownLists    
   select @nListRowId as RowId, 'LR_MODIFICATION_REASONS' as ListName, a.row_id as Code, b.reason as Text, b.reason as RefText  ,0 as IsDefault,1 as Position   
   from tbl_reason_details a, tbl_reason_master b, tbl_document_types c    
   where a.reason_det2reasonhead = b.row_id    
   and   a.reason_det2doctype = c.row_id    
   and   upper(c.doc_type) = 'LR'    
 end;    
    
 if charindex('COUNTRY', @sAppListRefNames) > 0    
 begin    
  set @nListRowId = @nListRowId + 1;    
  insert into @aDropdownLists    
   select @nListRowId as RowId, 'COUNTRY' as ListName, row_id as Code, country_name as Text, upper(country_name) as RefText ,0 as IsDefault,1 as Position    
   from tbl_country    
 end;    
 --

    
 if charindex('STATE', @sAppListRefNames) > 0    
 begin    
  set @nListRowId = @nListRowId + 1;    
  insert into @aDropdownLists    
   select @nListRowId as RowId, 'STATE' as ListName, row_id as Code, state_name as Text, upper(state_name) as RefText  ,0 as IsDefault,1 as Position   
   from tbl_state    
 end;  
 

    
 if charindex('VEHICLE_AGENT', @sAppListRefNames) > 0    
 begin    
  set @nListRowId = @nListRowId + 1;    
  insert into @aDropdownLists    
   select @nListRowId as RowId, 'VEHICLE_AGENT' as ListName, a.row_id as Code, a.cust_name as Text, upper(a.cust_name) as RefText   ,0 as IsDefault,1 as Position  
   from tbl_bus_cust a, tbl_app_list_elm b    
   where a.bc_type2app_elm = b.row_id    
   and  a.bc_status2app_elm=268435547    
   and   b.row_id = (    
    select y.row_id     
    from tbl_app_list_elm y, tbl_app_list x    
    where y.list_elm2app_list = x.row_id    
    and   x.list_ref = 'ACCOUNT_TYPES'    
    and   y.elm_ref = 'VEHICLE_AGENT'    
   );       
 end;     
        
     
   if charindex('PAYMENT_MODE', @sAppListRefNames) > 0    
 begin    
  set @nListRowId = @nListRowId + 1;    
      insert into @aDropdownLists
    select
		@nListRowId as RowId, 
        'PAYMENT_MODE' as ListName,
		ale.row_id as Code,       
    ale.name as Text,         
    ale.elm_ref as RefText ,
	 0 AS IsDefault,
        1 AS Position
FROM 
    tbl_app_list_elm ale
JOIN 
    tbl_app_list al 
    ON ale.list_elm2app_list = al.row_id
WHERE 
    al.list_ref = 'BILL_RECEIPT_TYPES'  
    AND ale.active = 1
ORDER BY 
    ale.name;
 end;

IF CHARINDEX('DOC_NOT_OK', @sAppListRefNames) > 0
BEGIN
     print'DOC_NOT_OK'
   SET @nListRowId = @nListRowId + 1;

    INSERT INTO @aDropdownLists
    SELECT 
        @nListRowId AS RowId, 
        'DOC_NOT_OK' AS ListName, 
        ale.row_id AS Code,
        ale.name  AS Text,
        UPPER(ISNULL(ale.elm_ref, '')) AS RefText,
        0 AS IsDefault,
        1 AS Position
    from 
	
	TBL_APP_LIST_ELM ale 
	
	join 
	TBL_APP_LIST al 
	on al.row_id=ale.list_elm2app_list 
    WHERE 
         al.list_ref='REASON_TYPE' 
		 and ale.elm_ref in ('Damage','Wet') 
		 and ale.active=1   
		
		 
end;



IF CHARINDEX('DEPARTMENT', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'DEPARTMENT' As ListName,
	 row_id As Code,
	 name As Text,
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_BUS_DEPT

	 where [name] = 'TPT'
end;


IF CHARINDEX('ITEM_Unit', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

  INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'ITEM_Unit' As UnitName,
	 row_id As Code,
	 [name] As [Text],
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_APP_LIST_ELM

	 where 
	 	 list_elm2app_list =268435489
End;

IF CHARINDEX('LIST_ITEM', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

  INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'LIST_ITEM' As UnitName,
	 row_id As Code,
	 [name] As [Text],
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_APP_LIST_ELM
	 where 
	 	 row_id in (805308392,268435657)
End;

IF CHARINDEX('DOCUMENT_TYPE', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

  INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'DOCUMENT_TYPE' As ListName,
	 row_id As Code,
	 doc_type As [Text],
	 '' As refText,
	 0 As IsDefault,
	 1 As Position

	 from TBL_DOCUMENT_TYPES
	 
End;


--IF CHARINDEX('PO_STATUS', @sAppListRefNames) > 0 
--BEGIN

--SET @nListRowId = @nListRowId + 1;

--INSERT INTO @aDropdownLists
--    SELECT 
--	 @nListRowId AS RowId,
--	 'PO_STATUS' As ListName,
--	 row_id As Code,
--	 [name] As Text,
--	 '' As refText,
--	 0 As IsDefault,
--	 1 As Position
--	 from TBL_APP_LIST_ELM

--	 where 
--	-- elm_ref in('APPROVED','INITIATED','REJECTED','APPROVAL_PENDING')
--	list_elm2app_list in ( 268435669,268435466)
--end;  

IF CHARINDEX('Unit', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

  INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'Unit' As UnitName,
	 row_id As Code,
	 [name] As [Text],
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_APP_LIST_ELM

	 where 
	 	 list_elm2app_list =268435489
end;

IF CHARINDEX('NATURE', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

  INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'NATURE' As UnitName,
	 row_id As Code,
	 [name] As [Text],
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_APP_LIST_ELM
	 where 
	 	 list_elm2app_list = 268435472
end;

IF CHARINDEX('STATUS', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

  INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'STATUS' As UnitName,
	 row_id As Code,
	 [name] As [Text],
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_APP_LIST_ELM
	 where 
	 	 list_elm2app_list = 268435477
end;

IF CHARINDEX('ENGINE_TYPE', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

  INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'ENGINE_TYPE' As UnitName,
	 row_id As Code,
	 [name] As [Text],
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_APP_LIST_ELM
	 where 
	 	 list_elm2app_list = 805306584
end;


IF CHARINDEX('DEDUCTION_REASON', @sAppListRefNames) > 0 
BEGIN
    SET @nListRowId = @nListRowId + 1;

    INSERT INTO @aDropdownLists
    SELECT 
        @nListRowId AS RowId,
        'DEDUCTION_REASON' AS ListName,
        rs.row_id AS Code,
        rs.reason AS Text,
        '' AS refText,
        0 AS IsDefault,
        1 AS Position
    FROM TBL_REASON_MASTER rs
    INNER JOIN TBL_REASON_DETAILS rd ON rs.row_id = rd.reason_det2reasonhead
    INNER JOIN tbl_document_types d ON rd.reason_det2doctype = d.row_id
    WHERE d.doc_type = 'RECPAY';
END;

IF CHARINDEX('COMPANY', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'COMPANY' As ListName,
	 row_id As Code,
	 name As Text,
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_BUS_ACC
End;

IF CHARINDEX('CONTROLLINGBRANCH', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;
Declare @nControllingBranchTypeId int;

Select top 1 @nControllingBranchTypeId = row_id 
    From TBL_APP_LIST_ELM 
    where name = 'Controlling Branch';

INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'CONTROLLINGBRANCH' As ListName,
	 row_id As Code,
	 branch_name As Text,
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_BRANCH
	  where branch_type2app_elm = @nControllingBranchTypeId;
End;


IF CHARINDEX('CORPORATE_CUSTOMER', @sAppListRefNames) > 0
BEGIN
    SET @nListRowId = @nListRowId + 1;

    INSERT INTO @aDropdownLists
    SELECT
        @nListRowId AS RowId,
        'CORPORATE_CUSTOMER' AS ListName,
        bc.row_id AS Code,
        bc.cust_name + '  (' + CAST(bc.user_def_id AS NVARCHAR(50)) + ')' AS Text,
        '' AS refText,
        0 AS IsDefault,
        1 AS Position
    FROM TBL_BUS_CUST bc
    INNER JOIN TBL_APP_LIST_ELM elm ON elm.row_id = bc.bc_type2app_elm

    WHERE bc.bc_type2app_elm = 268435515;

END;


      IF CHARINDEX('CURRENCY', @sAppListRefNames) > 0 
BEGIN

SET @nListRowId = @nListRowId + 1;

INSERT INTO @aDropdownLists
    SELECT 
	 @nListRowId AS RowId,
	 'CURRENCY' As ListName,
	 row_id As Code,
	 currency_name As Text,
	 '' As refText,
	 0 As IsDefault,
	 1 As Position
	 from TBL_CURRENCY
end;


   select * from @aDropdownLists order by AppListName, Position;   

end  
  -- exec rwf_sp_getPageDropdownLists @sAppListRefNames = 'DOCUMENT_TYPE','SUPPLIER,TDS_NATURE,DEPARTMENT,ACCOUNT_TYPES,METRICS,GST_REMARK,VEHICLE_OWNER_TYPE,GDM_STATE,GDM_OPS_STATUS,VASULI_MEMO_TYPE';
  -- exec rwf_sp_getPageDropdownLists @sAppListRefNames = 'PO_STATUS,Unit';
  -- exec rwf_sp_getPageDropdownLists @sAppListRefNames = 'Unit'
  -- exec rwf_sp_getPageDropdownLists @sAppListRefNames = 'ENGINE_TYPE'
  -- exec rwf_sp_getPageDropdownLists @sAppListRefNames = 'MONTH'
  -- exec rwf_sp_getPageDropdownLists @sAppListRefNames = 'CURRENCY'
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.rwf_sp_getSearchDataComboDialogConfig') is not null drop function dbo.[rwf_sp_getSearchDataComboDialogConfig];
go

create procedure rwf_sp_getSearchDataComboDialogConfig(
	@sConfigId varchar(80), 
	@nComboDialogMode int
)	
as
begin
	declare @nRowCount int = (select count(*) from s_combo_dialog_config where id = @sConfigId and combo_dialog_mode = @nComboDialogMode); 

	/* if no dialog configuration found then override input parm and look for combo configuration */
	if (@nRowCount = 0 and @nComboDialogMode = 1) begin
		print 'overriding input parm and will look for combo configuration ..';
		set @nComboDialogMode = 0;
	end;		
	
	select
		id, combo_dialog_mode, is_dual_setup, version, active, title,
		user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
		data_view_columns,
		method_type, cs_method_id,
		sql_query
	from s_combo_dialog_config
	where id = @sConfigId
	and   combo_dialog_mode = @nComboDialogMode
	and   active = 1;
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.rwf_sp_getSubscribedComboDialogConfigs') is not null drop function dbo.[rwf_sp_getSubscribedComboDialogConfigs];
go

create procedure rwf_sp_getSubscribedComboDialogConfigs(
	@sConfigIds varchar(500)
)	
as
begin
	declare @aConfigIds table (config_id varchar(200)); 
	
	insert into @aConfigIds (config_id)
	select * from dbo.fn_String_To_Table(@sConfigIds,',',1);
	
	select
		id, combo_dialog_mode, is_dual_setup, version, active, title,
		user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
		data_view_columns,
		method_type, cs_method_id,
		sql_query
	from s_combo_dialog_config a, @aConfigIds b
	where a.id = b.config_id
	and   a.active = 1
	order by a.id, a.combo_dialog_mode;
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.rwf_sp_setReportColumnConfigAsActive') is not null drop function dbo.[rwf_sp_setReportColumnConfigAsActive];
go

create procedure rwf_sp_setReportColumnConfigAsActive(
	@sReportId varchar(200),
	@nReportType int,	
	@nWhichVersion int	
)   
as
begin 
	declare @nReportRowId int = (
		select row_id from s_report_config 
		where report_id = @sReportId 
		and report_type = @nReportType 
		and active = 1
	);
	
	set @nReportRowId = isnull(@nReportRowId,-1);
	
	update s_report_column_config
	set active = 0
	where column_config2report = @nReportRowId;

	update s_report_column_config
	set active = 1
	where column_config2report = @nReportRowId
   and version = @nWhichVersion;
end;
go
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.rwf_sp_setSqlObjectVersionAsActive') is not null drop function dbo.[rwf_sp_setSqlObjectVersionAsActive];
go

create procedure rwf_sp_setSqlObjectVersionAsActive(
	@sLogicalSqlId varchar(200),
	@nVersion int
)   
as
begin 
	if not exists (select 1 from s_logical_sql_config where sql_logical_id = @sLogicalSqlId and version = @nVersion) begin
		print concat('"', @sLogicalSqlId, '" with version ', cast(@nVersion as varchar), ' do not exist in DB'); 
		goto normal_exit;
	end

	update s_logical_sql_config set active = 0 where sql_logical_id = @sLogicalSqlId;
	update s_logical_sql_config set active = 1 where sql_logical_id = @sLogicalSqlId and version = @nVersion; 
	
	print concat('"', @sLogicalSqlId, '" with version ', cast(@nVersion as varchar), ' made active in DB'); 
	
normal_exit:	
	
end;
go
set quoted_identifier on;
set ansi_nulls on;
go

