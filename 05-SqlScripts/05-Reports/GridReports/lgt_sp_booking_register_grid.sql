/* 
   Date          : 16-10-2025
   SP Name       : lgt_sp_booking_register_grid_custom3
   Description   : This SP will get booking data to display on grid on Angular screen
*/
  if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_booking_register_grid' and type = 'P')
begin
   drop procedure lgt_sp_booking_register_grid;
end

go
Create procedure lgt_sp_booking_register_grid(  
 @sFromDate varchar(10),   
 @sToDate varchar(10),   
 @sPayType varchar(200),  
 @sFromBranches varchar(max),   
 @sToBranches varchar(max)='',
  @sConsignor varchar(max)='',
   @sConsignee varchar(max)='',
    @sDeliveryType varchar(max)='',
	 @sGcType varchar(max)='',
	  @sSalesExecutive varchar(max)='',
	  @sUseAllData varchar(1)   =0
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
  
  -- invoice_value invoice_no  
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
  is_pod_upload bit,  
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
   pay_type_row_id, delivery_type_row_id, delivery_area, delivery_pincode,  
   eway_bill_no, quotation_no, user_row_id, user_name,  
   remarks, scheduled_date, transport_mode, is_pod_upload, pod_upload_date,   
   reference_no  
  )  
 select lr_head.row_id, lr_head.lr_id, lr_head.creation_dt,   
  lr_head.lr_frm2branch, lr_head.lr_to2branch,   
  lr_head.lr_current_br2site, curr_branch.site_branch_name,  
  lr_head.lr_cor2bc_cust, lr_head.lr_con2bc_cust, lr_head.lr_billingparty2bc_cust, lr_head.invoice_value,  
  lr_head.lr_payment_type2app_elm, lr_head.lr_del_typ2app_elm, isnull(to_area.name,''), isnull(to_area.pincode,''),   
  lr_head.eway_bill_no, lr_head.quatation_no, lr_head.lr_create2user, login_user.login_id,  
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
 ) grpqry on gc_row_ids.gc_row_id = grpqry.gc_row_id;  
  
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
  invoice_nos = (select stuff((select ',' + invoice_no as [text()] from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id for xml path('')),1,1,'')),  
  item_descriptions = (select stuff((select ',' + item_desc as [text()] from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id for xml path('')),1,1,''))  
 from @aGcData gc_data    
  inner join @aSiteCntrBranches from_branch on gc_data.from_branch_row_id = from_branch.site_row_id  
  inner join @aSiteCntrBranches to_branch on gc_data.to_branch_row_id = to_branch.site_row_id  
  inner join tbl_bus_cust consignor on gc_data.consignor_row_id = consignor.row_id  
  inner join tbl_bus_cust consignee on gc_data.consignee_row_id = consignee.row_id  
  inner join tbl_bus_cust billing_party on gc_data.billing_party_row_id = billing_party.row_id  
  inner join tbl_app_list_elm pay_type on gc_data.pay_type_row_id = pay_type.row_id  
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
    and isnull(flow_data.lhs_row_id, 0) = 0 then 'Manifest done but pending for LHS @ '   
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
   
 select gc_data.gc_row_id, gc_data.lr_id as GcNo, format(gc_data.creation_dt,'dd/MM/yyyy') as GcDate, gc_data.pay_type as PayType,  
  format(gc_data.scheduled_date,'dd/MM/yyyy') as scheduled_date, gc_data.transport_mode,   
  isnull(gc_data.custom_status, concat('Booking for Transshipment @', gc_data.current_branch)) as custom_status,     
  format(isnull(gc_data.last_status_date,gc_data.creation_dt), 'dd/MM/yyyy') as last_status_date,   
  isnull(gc_data.pod_status, 'Pending for Uploading') as pod_status,   
  isnull(gc_data.remarks,'') as remarks,  
  case when gc_data.pay_type = 'PAID' then isnull(billed_gc_data.challan_id,'') else '' end as PaidCs,  
  case when gc_data.pay_type = 'TO_PAY' then isnull(billed_gc_data.challan_id,'') else '' end as CashInvoice,  
  isnull(billed_gc_data.challan_date,'') as CashInvoiceDate,    
  gc_data.from_cntr_branch_name as FromCntrBranchName, gc_data.from_branch_name as FromBranch,   
  gc_data.to_cntr_branch_name  as ToCntrBranchName, gc_data.to_branch_name as ToBranch,   
  gc_data.delivery_type as DeliveryType, gc_data.delivery_area as DeliveryArea, gc_data.delivery_pincode as DeliveryPincode,   
  gc_data.consignor as Consignor, gc_data.consignee as Consignee, gc_data.billing_party as BillingParty,   
  gc_data.item_rate as Rate, gc_data.total_quantity as Quantity, gc_data.total_actual_weight as Weight, gc_data.total_charged_weight as ChargedWeight,  
  isnull(gc_data.eway_bill_no,'') as EwayBillNo, gc_data.user_name as UserName,   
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
  

/*
	exec lgt_sp_booking_register_grid_custom1 	
		@sFromDate = '2025/01/01', @sToDate = '2025/09/20', 
		@sPayType = 'TBB,PAID,TO_PAY,FOC',  @sUseAllData = '0',
		@sFromBranches = '268436333', @sToBranches = '268436477';
*/	
