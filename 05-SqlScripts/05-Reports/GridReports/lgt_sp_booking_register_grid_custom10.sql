/* 
   Date          : 09-01-2026
   SP Name       : lgt_sp_booking_register_grid_custom10
   Description   : Made copy of custom10 for BD Transport
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_booking_register_grid_custom10' and type = 'P')
begin
   drop procedure lgt_sp_booking_register_grid_custom10;
end;

go

  
create procedure lgt_sp_booking_register_grid_custom10(  
@sFromDate varchar(10),   
 @sToDate varchar(10),   
 @sPayType varchar(200)='',  
 @sFromBranches varchar(max)='',   
 @sToBranches varchar(max)='',
 @sConsignor varchar(max)='',
 @sConsignee varchar(max)='',
 @sDeliveryType varchar(max)='',
 @sGcType varchar(max)='',
  @sSalesExecutive varchar(max)=''
)     
as  
begin   
 declare @nBookingBpRowId int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');  
 declare @nDeductionBpRowId int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','DEDUCTION');  
 declare @nTaxPaidByTransporterRowId int = dbo.rwf_fn_getAppListElmRowId('TAX_PAYING_PARTY','TRANSPORTER');  
 declare @aPayTypeRowIds table (app_elm_row_id int primary key);   
   
 declare @nCgstRowId int = (select row_id from TBL_CHRG_HEAD where chrg_code = '@CGS');  
 declare @nSgstRowId int = (select row_id from TBL_CHRG_HEAD where chrg_code = '@SGS');  
 declare @nIgstRowId int = (select row_id from TBL_CHRG_HEAD where chrg_code = '@IGS');  
   
 declare @aFromBranches table (branch_row_id int primary key);  
 declare @aToBranches table (branch_row_id int primary key); 
 declare @aConsignor table (consignor_row_id int primary key);  
 declare @aConsignee table (consignee_row_id int primary key);  
 declare @aDelType table (del_type_row_id int primary key);  
 declare @aGcType table (gc_type_row_id int primary key);  
 
 declare @aAppListElements table (app_elm_row_id int primary key, name varchar(80), elm_ref varchar(80));   
  
 declare @oStartDate datetime2 = getdate(), @sNewLine varchar(2) = char(13)+char(10);  
 declare @sDebugTimeStamps varchar(8000) = concat('Begin of execution = ',convert(varchar(50), @oStartDate, 126), @sNewLine);   
  
 declare @sRwfDateFormat varchar(10) = 'dd/MM/yyyy';  
  
 if exists(select 1 from tbl_app_config_var where upper(var_name) = 'RWF_REPORT_DATE_FORMAT')   
 set @sRwfDateFormat = (select def_value from tbl_app_config_var where var_name = 'RWF_REPORT_DATE_FORMAT');   
 declare @aGcData table (   
  gc_row_id int,  
  lr_det_row_id int  primary key (gc_row_id,lr_det_row_id),
  lr_no varchar(25),   
  lr_date datetime2, 
   booking_time datetime2, 
  gc_type varchar(50), 
  gc_type_row_id int,
  pay_type varchar(50), 
  pay_type_row_id  int,
  collection_type varchar(200),
  collection_type_row_id int ,
  delivery_type varchar(50), 
  delivery_type_row_id int,
  packing_type varchar(500),
  packing_type_row_id int,
  from_cntr_branch_name varchar(100),  
  from_branch_row_id int,  
  from_branch varchar(100),    
  to_cntr_branch_name varchar(100),    
  to_branch_row_id int,  
  to_branch_name varchar(100),  
  billing_station varchar(300),  
  billing_party_row_id int,  
  billing_party varchar(500),  
  billing_party_gst_no varchar(200),    
  customer_gst_status varchar(1),    
  consigner_row_id int,  
  consigner varchar(500),    
  consigner_gst_no varchar(200),    
  consignee_row_id int,  
  consignee varchar(500),  
  consignee_gst_no varchar(200),      
    
  delivery_area_row_id int,    
  delivery_area varchar(300),
  collection_at_row_id int,
  collection_at varchar(300),
  invoice_nos varchar(400),  
  invoice_value float,  
  invoice_date datetime2,    
  
  item_descriptions varchar(800),  
  
  total_quantity float,  
  total_actual_weight float,    
   
    
  eway_bill_no varchar(800) , 
   
    
   
  user_row_id int,  
  user_name varchar(80) ,
 
	veh_no VARCHAR(50),
	driver_no VARCHAR(50),
	driver_name VARCHAR(500),
	type_vehicle VARCHAR(50),
	container_no VARCHAR(50),
	po_no VARCHAR(50),
	scn_no VARCHAR(200),
	rrl_no VARCHAR(50),
	tcn_no VARCHAR(50),
	indent_no VARCHAR(50),
	job_no VARCHAR(500),
	boe_no VARCHAR(50),
	cntr_validy_dt datetime2,
	be_no VARCHAR(50),
	be_date datetime2
 );  
   
 declare @aDeliveryFlowData as table (  
  gc_row_id int primary key,  
  coll_row_id int, coll_no varchar(40), coll_date datetime2,  
  gdm_row_id int, gdm_id varchar(40), gdm_date datetime2,    
  lhs_row_id int, lhs_no varchar(40), lhs_date datetime2,    
  lar_row_id int, lar_no varchar(40), lar_date datetime2,  
  drs_row_id int, drs_no varchar(40), drs_date datetime2,  
  drs_settle_row_id int, drs_settle_no varchar(40), drs_settle_date datetime2, drs_settle_status varchar(50),  
  pod_row_id int, pod_upload_date datetime2, ds_id varchar(40), ds_date datetime2  
 );  
   
 insert into @aAppListElements   
 select b.row_id, b.name, b.elm_ref  
 from tbl_app_list_elm b, tbl_app_list a  
 where b.list_elm2app_list = a.row_id  
 and   a.list_ref in ('COLLECTION_TYPE','DELIVERY_TYPE','LR_PAYMENT_TYPES','LR_TYPES');  
  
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
   
    insert into @aConsignor (consignor_row_id)   
 select a.row_id  
 from tbl_bus_cust a  
 where exists (  
  select cast(val as int)   
  from dbo.fn_String_To_Table(@sConsignor, ',', 1)   
  where cast(val as int) = a.row_id  
 ); 

 insert into @aConsignee (consignee_row_id)   
 select a.row_id  
 from tbl_bus_cust a  
 where exists (  
  select cast(val as int)   
  from dbo.fn_String_To_Table(@sConsignee, ',', 1)   
  where cast(val as int) = a.row_id  
 ); 

  insert into @aDelType (del_type_row_id)   
 select a.row_id  
 from tbl_app_list_elm a  
 where exists (  
  select cast(val as int)   
  from dbo.fn_String_To_Table(@sDeliveryType, ',', 1)   
  where cast(val as int) = a.row_id  
 );

  insert into @aGcType (gc_type_row_id)   
 select a.row_id  
 from tbl_app_list_elm a  
 where exists (  
  select cast(val as int)   
  from dbo.fn_String_To_Table(@sGcType, ',', 1)   
  where cast(val as int) = a.row_id  
 );


 set @sDebugTimeStamps = concat(@sDebugTimeStamps,   
  'Debug 01 milli-seconds = ', cast(DATEDIFF(millisecond, @oStartDate, getdate()) as varchar),   
  ' seconds = ', cast(DATEDIFF(second, @oStartDate, getdate()) as varchar), @sNewLine);  
                   
                 -- a.lr_cor2bc_cust, a.lr_con2bc_cust  
 insert into @aGcData   
 (  
  gc_row_id,lr_det_row_id, lr_no, lr_date,booking_time, from_branch_row_id, to_branch_row_id, delivery_area_row_id,collection_at_row_id,  
  billing_party_row_id, consigner_row_id, consignee_row_id,   
  gc_type_row_id, pay_type_row_id, collection_type_row_id, delivery_type_row_id, billing_station, user_row_id ,
  boe_no,indent_no,tcn_no,rrl_no,scn_no,po_no,container_no,cntr_validy_dt,total_quantity,total_actual_weight,job_no,eway_bill_no,invoice_value
  ,be_no,be_date,driver_no,driver_name
    
 )  
 select   
  lr_head.row_id,ld.row_id, lr_head.lr_id, lr_head.creation_dt,lr_head.entry_date,  
  lr_head.lr_frm2branch, lr_head.lr_to2branch, lr_head.lr_tocity, lr_head.lr_colled_at2area,    
  lr_head.lr_billingparty2bc_cust, lr_head.lr_cor2bc_cust, lr_head.lr_con2bc_cust,  
  lr_head.lr_type2app_elm, lr_head.lr_payment_type2app_elm, lr_head.lr_coll_typ2coll_typ, lr_head.lr_del_typ2app_elm,   
  billing_station.branch_name, lr_head.lr_create2user, lr_head.boe_no ,lr_head.indent_no,lr_head.tcn_no,lr_head.rrl_no
,lr_head.scn_no,lr_head.po_no,lr_head.container_no,lr_head.validity_date,ld.item_qty,ld.item_act_wt,ld.job_no,ld.eway_bill_no,ld.invoice_amt
,ld.be_no,ld.be_date,lr_head.Driver_Mobile_No,lr_head.Driver_Name
FROM tbl_lr_head lr_head
inner join tbl_lr_details ld on ld.lr_details2lr_head=lr_head.row_id
LEFT OUTER JOIN tbl_branch billing_station 
    ON lr_head.billing_station2branch = billing_station.row_id  

WHERE 
    lr_head.creation_dt BETWEEN @sFromDate AND @sToDate

AND ( EXISTS (
    SELECT 1 
    FROM @aFromBranches fb
    WHERE lr_head.lr_frm2branch = fb.branch_row_id
) or @sFromBranches='' )

AND ( EXISTS (
    SELECT 1 
    FROM @aToBranches tb
    WHERE lr_head.lr_to2branch = tb.branch_row_id
) or @sToBranches='')

AND  ( EXISTS (
    SELECT 1 
    FROM @aGcType gc_type
    WHERE lr_head.lr_type2app_elm = gc_type.gc_type_row_id
) or @sGcType='')

AND ( EXISTS (
    SELECT 1 
    FROM @aDelType gc_del
    WHERE lr_head.lr_del_typ2app_elm = gc_del.del_type_row_id
) or @sDeliveryType='')

AND ( EXISTS (
    SELECT 1 
    FROM @aConsignee con
    WHERE lr_head.lr_con2bc_cust = con.consignee_row_id
) or @sConsignee='')

AND ( EXISTS (
    SELECT 1 
    FROM @aConsignor cor
    WHERE lr_head.lr_cor2bc_cust = cor.consignor_row_id
) or @sConsignor='')
   
 update @aGcData   
 set  
 delivery_area = isnull(to_area.city_name,''), user_name = login_user.login_id ,
  collection_at=col_area.name
 from @aGcData gc_data    
 left join tbl_user login_user on login_user.row_id = gc_data.user_row_id  

 left outer join tbl_city to_area on gc_data.delivery_area_row_id = to_area.row_id 
 left outer join tbl_area col_area on gc_data.collection_at_row_id = col_area.row_id 

   
    
 update @aGcData   
 set billing_party = billing_party.cust_name, billing_party_gst_no = billing_party.billing_party_gst_no,   
    
  consigner = consigner.cust_name, consigner_gst_no = consigner.billing_party_gst_no,   
  consignee = consignee.cust_name, consignee_gst_no = consignee.billing_party_gst_no,  
  customer_gst_status = case   
    when len(consigner.billing_party_gst_no) >= 10 then 'G'  
    when (isnull(consigner.billing_party_gst_no,'') = '') and (isnull(consignee.billing_party_gst_no,'') = '') then 'Z'  
    else ''  
   end  
 from @aGcData gc_data    
  inner join tbl_bus_cust billing_party on gc_data.billing_party_row_id = billing_party.row_id  
  inner join tbl_bus_cust consigner on gc_data.consigner_row_id = consigner.row_id  
  inner join tbl_bus_cust consignee on gc_data.consignee_row_id = consignee.row_id  
     
  

   update @aGcData   
 set gc_type = gc_type.name ,
 delivery_type = del_type.name,
 pay_type = pay_type.name,
 collection_type = coll_type.name

 from @aGcData gc_data    
 left join TBL_APP_LIST_ELM gc_type on gc_type.row_id=gc_data.gc_type_row_id 
 left join TBL_APP_LIST_ELM del_type on del_type.row_id=gc_data.delivery_type_row_id 
 left join TBL_APP_LIST_ELM pay_type on pay_type.row_id=gc_data.pay_type_row_id 
 left join TBL_APP_LIST_ELM coll_type on coll_type.row_id=gc_data.collection_type_row_id 


 

   UPDATE gc
SET veh_no = veh.rto_no,
type_vehicle=type.type_id
FROM @aGcData gc
LEFT JOIN TBL_VEHICLE_MASTER veh 
    ON veh.row_id = (
        SELECT lr_vehicle2vehicle 
        FROM tbl_lr_head 
        WHERE row_id = gc.gc_row_id
    )
	left join TBL_VEHICLE_TYPE type on type.row_id=veh.vehicle2vehicle_type

	


 SELECT  
ISNULL(gc_data.gc_row_id,0) gc_row_id,  
ISNULL(gc_data.lr_no,'') lr_no,  
format(gc_data.lr_date,@sRwfDateFormat) as date, 

ISNULL(gc_data.gc_type,'') gc_type,  
ISNULL(gc_data.pay_type,'') pay_type,  
ISNULL(gc_data.collection_type,'') collection_type,  
ISNULL(gc_data.delivery_type,'') delivery_type,  
ISNULL(gc_data.packing_type,'') packing_type,  
  
ISNULL(gc_data.from_cntr_branch_name,'') from_cntr_branch_name,  
ISNULL(gc_data.from_branch_row_id,0) from_branch_row_id,  
ISNULL(gc_data.from_branch,'') from_branch,  
  
ISNULL(gc_data.to_cntr_branch_name,'') to_cntr_branch_name,  
ISNULL(to_branch_row_id,0) to_branch_row_id,  
ISNULL(to_branch_name,'') to_branch_name,  
  
ISNULL(gc_data.billing_station,'') billing_station,  
ISNULL(gc_data.billing_party_row_id,0) billing_party_row_id,  
ISNULL(gc_data.billing_party,'') billing_party,  
ISNULL(gc_data.billing_party_gst_no,'') billing_party_gst_no,  
  
ISNULL(gc_data.customer_gst_status,'') customer_gst_status,  
  
ISNULL(gc_data.consigner_row_id,0) consigner_row_id,  
ISNULL(gc_data.consigner,'') consigner,  
ISNULL(gc_data.consigner_gst_no,'') consigner_gst_no,  
  
ISNULL(gc_data.consignee_row_id,0) consignee_row_id,  
ISNULL(gc_data.consignee,'') consignee,  
ISNULL(gc_data.consignee_gst_no,'') consignee_gst_no,  
 
ISNULL(gc_data.delivery_area_row_id,0) delivery_area_row_id,  
ISNULL(gc_data.delivery_area,'') delivery_area,  
 
 ISNULL(gc_data.collection_at_row_id,0) collection_at_row_id,  
ISNULL(gc_data.collection_at,'') collection_at, 
isnull(gc_data.BOE_NO,'') as boe_no,
ISNULL(gc_data.invoice_nos,'') invoice_nos,  
ISNULL(gc_data.invoice_value,0) invoice_value,  

ISNULL(gc_data.item_descriptions,'') item_descriptions,  

  isnull(gc_data.veh_no,'') as vehicle_number,
  isnull(gc_data.type_vehicle,'') as type_vehicle,
  isnull(gc_data.driver_no,'') as driver_no,
  isnull(gc_data.driver_name,'') as driver_name,
ISNULL(gc_data.total_quantity,0) total_quantity,  
ISNULL(gc_data.total_actual_weight,0) total_actual_weight,  

 
  
ISNULL(gc_data.eway_bill_no,'') eway_bill_no,  

isnull(gc_data.job_no,'') as job_no,
isnull(gc_data.be_no,'') as be_no,
isnull(format(gc_data.be_date,@sRwfDateFormat),'') as be_date,
 isnull(gc_data.container_no,'') as container_no,
 isnull(format(gc_data.cntr_validy_dt,@sRwfDateFormat),'') as cntr_validy_dt,
 isnull(gc_data.indent_no,'') as indent_no, 
  isnull(gc_data.tcn_no,'') as tcn_no,
  isnull(gc_data.rrl_no,'') as rrl_no,
  isnull(gc_data.scn_no,'') as scn_no,
  isnull(gc_data.po_no,'') as po_no,
ISNULL(gc_data.veh_no,0) vehicle_no,  
ISNULL(gc_data.user_name,'') user_name 
	from @aGcData gc_data 

	order by gc_data.lr_date, gc_data.from_branch, gc_data.gc_row_id; 
  
 set @sDebugTimeStamps = concat(@sDebugTimeStamps, 'End of execution = ',convert(varchar(50), getdate() , 126), @sNewLine);  
 print @sDebugTimeStamps;  
end;  
  
