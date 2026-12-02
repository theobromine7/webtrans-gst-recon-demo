--  lgt_sp_booking_register_grid_custom2
--  Change: MR No / Rec Date now also read from the sales-challan receipt path
--          (GC -> tbl_challen_details_sales -> tbl_challen_head_sales -> TBL_REFERENCE
--           -> tbl_receipt_det -> tbl_receipts_head). This path is used as a fallback
--          after the old path, so GCs that already get an MR No keep it.
--  Test: lgt_sp_booking_register_grid_custom2 '2026-11-24','2026-12-01','','','','','','','','',''

Alter procedure lgt_sp_booking_register_grid_custom2(      
 @sFromDate varchar(10),       
 @sToDate varchar(10),      
  @sPayType varchar(500),      
 @sFromBranches varchar(max),       
 @sToBranches varchar(max),    
  @sConsignor varchar(max)='',    
 @sConsignee varchar(max)='',    
 @sDeliveryType varchar(max)='',    
 @sGcType varchar(max)='',    
  @sSalesExecutive varchar(max)='',    
 @sUseAllData varchar(1) ='0'      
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
 declare @aSalesExecutive table (contact_row_id int primary key);    
 declare @aAppListElements table (app_elm_row_id int primary key, name varchar(80), elm_ref varchar(80));       
      
 declare @oStartDate datetime2 = getdate(), @sNewLine varchar(2) = char(13)+char(10);      
 declare @sDebugTimeStamps varchar(8000) = concat('Begin of execution = ',convert(varchar(50), @oStartDate, 126), @sNewLine);       
      
 declare @sRwfDateFormat varchar(10) = 'dd/MM/yyyy';      
      
 if exists(select 1 from tbl_app_config_var where upper(var_name) = 'RWF_REPORT_DATE_FORMAT')       
 set @sRwfDateFormat = (select def_value from tbl_app_config_var where var_name = 'RWF_REPORT_DATE_FORMAT');       
 declare @aGcData table (       
  gc_row_id int primary key,        
  lr_id varchar(25),       
  lr_date datetime2,      
  gc_type varchar(50),      
  pay_type varchar(50),        
  collection_type varchar(200),        
  delivery_type varchar(50),    
   gc_type_row_id int,      
  pay_type_row_id int,        
  collection_type_row_id int,        
  delivery_type_row_id int,    
  packing_type varchar(500),        
  from_cntr_branch_name varchar(100),      
  from_branch_row_id int,      
  from_branch_name varchar(100),        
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
  bill_date datetime2,      
  bill_no varchar(200),      
  cs_no varchar(200),      
  mr_no varchar(200),      
  rec_date datetime2,      
  delivery_area_row_id int,        
  delivery_area varchar(300),       
  invoice_nos varchar(400),      
  invoice_value float,        
  item_descriptions varchar(800),      
  item_rate float,      
  total_quantity float,      
  total_actual_weight float,        
  total_charged_weight float,      
  grand_total float,      
  eway_bill_no varchar(800),      
  reference_no varchar(120),      
  sales_executive varchar(300),        
  service_tax float,      
  gc_amount float,      
  cgst_amount float,        
  igst_amount float,      
  sgst_amount float,      
  deduction_amount float,        
  net_amount float,        
  gdm_id varchar(80),     
  gdm_row_id int,    
  lcm_id varchar(80),      
  lcm_date datetime2,      
  lhs_no varchar(80),    
  lhs_row_id int,    
  drs_no varchar(80),        
  drs_date datetime2,      
  settlement_no varchar(80),        
  settlement_date datetime2,      
  tur_no varchar(80),      
  tur_date datetime2,      
  ds_date datetime2,            -- Ds Date label on report screen      
  ds_id varchar(40),            -- Ds id from tbl_ds_head      
  pod_status varchar(800),      -- yes or '' not elm_ref from app list      
  pod_upload_date datetime2,  -- DeliveryDate label on report screen      
  user_row_id int,      
  user_name varchar(80),    
  Booking_type varchar(50)    
  ,    
  Short_qty    float,    
  extra_qty float   ,
  quotationno varchar(80) 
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
    
    
     
    
   insert into @aSalesExecutive (contact_row_id)       
 select a.row_id      
 from tbl_contact a      
 where exists (      
  select cast(val as int)       
  from dbo.fn_String_To_Table(@sSalesExecutive, ',', 1)       
  where cast(val as int) = a.row_id      
 );     
       
 set @sDebugTimeStamps = concat(@sDebugTimeStamps,       
  'Debug 01 milli-seconds = ', cast(DATEDIFF(millisecond, @oStartDate, getdate()) as varchar),       
  ' seconds = ', cast(DATEDIFF(second, @oStartDate, getdate()) as varchar), @sNewLine);      
                       
                 -- a.lr_cor2bc_cust, a.lr_con2bc_cust      
 insert into @aGcData       
 (      
  gc_row_id, lr_id, lr_date, reference_no, from_branch_row_id, to_branch_row_id, delivery_area_row_id,      
  billing_party_row_id, consigner_row_id, consignee_row_id,       
  gc_type_row_id, pay_type_row_id, collection_type_row_id, delivery_type_row_id, billing_station, user_row_id,      
  grand_total, service_tax, pod_status ,Booking_type,short_qty,extra_qty         
 )      
 select       
  lr_head.row_id, lr_head.lr_id, lr_head.creation_dt, isnull(lr_head.reference_no,''),      
  lr_head.lr_frm2branch, lr_head.lr_to2branch, lr_head.lr_del_area2area,         
  lr_head.lr_billingparty2bc_cust, lr_head.lr_cor2bc_cust, lr_head.lr_con2bc_cust,      
  lr_head.lr_type2app_elm, lr_head.lr_payment_type2app_elm, lr_head.lr_coll_typ2coll_typ, lr_head.lr_del_typ2app_elm,      
  billing_station.branch_name, lr_head.lr_create2user, lr_head.grand_total,      
  case when lr_head.stax_applicable_to2app_elm = @nTaxPaidByTransporterRowId then isnull(lr_head.ser_tax,0) else 0 end as service_tax,      
  case when isnull(lr_head.is_pod_created,0) = 1 then 'Yes' else '' end      
 , Case When isnull(lr_head.isnonGST,0)=0 then 'GST' else 'Non_GST' end as  Booking_type ,short.Short_Qty,extra.Extra_Qty       
 from tbl_lr_head lr_head    
LEFT OUTER JOIN tbl_branch billing_station     
    ON lr_head.billing_station2branch = billing_station.row_id      
 left outer join tbl_bus_cust billparty on billparty.row_id=lr_head.lr_billingparty2bc_cust    
    
     
  OUTER APPLY    
(    
    SELECT     
         ISNULL(ld.extra_qty,0) AS Extra_Qty    
    FROM TBL_LAR_EXTRA_DETAILS ld    
           
    WHERE ld.lar_extra2lr_head = lr_head.row_id    
       
) extra    
-- OUTER APPLY    
--(    
--    --SELECT TOP (1)    
--    --    ISNULL(ld.bad_qty_rec,0) AS Short_Qty    
--    --FROM TBL_GDM_DETAILS gd    
--    --INNER JOIN TBL_LAR_DETAILS ld    
--    --    ON ld.lar_details2gdm_details = gd.row_id    
--    --WHERE gd.lr_dispatched2lr_head = lr_head.row_id    
--    --ORDER BY ld.row_id DESC    
  
-- ) short  
  
LEFT JOIN  
(  
    SELECT  
        gd.lr_dispatched2lr_head,  
        SUM(  
            CASE  
                WHEN ISNULL(ld.qty_disp,0) > ISNULL(ld.good_qty_rec,0)  
                THEN ISNULL(ld.qty_disp,0) - ISNULL(ld.good_qty_rec,0)  
                ELSE 0  
            END  
        ) AS Short_Qty  
    FROM tbl_lar_details ld WITH (NOLOCK)  
    INNER JOIN tbl_gdm_head gh WITH (NOLOCK)  
        ON gh.row_id = ld.lar_details2gdm_head  
    INNER JOIN tbl_gdm_details gd WITH (NOLOCK)  
        ON gd.gdm_Det2gdm_head = gh.row_id  
    GROUP BY gd.lr_dispatched2lr_head  
) Short  
ON Short.lr_dispatched2lr_head = lr_head.row_id  
    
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

AND ( EXISTS (
    SELECT 1 
    FROM @aPayTypeRowIds paytype
    WHERE lr_head.lr_payment_type2app_elm = paytype.app_elm_row_id
) or @sPayType='')    
    
AND ( EXISTS (    
    SELECT 1     
    FROM @aSalesExecutive sales    
    WHERE billparty.bus_cust_sales_exe2contact = sales.contact_row_id    
) or @sSalesExecutive='')      
       
 update @aGcData       
 set item_rate = (select top 1 item_rate from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id),      
  total_quantity = (select sum(item_qty) from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id),      
  total_actual_weight = (select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id),      
  total_charged_weight = (select sum(item_charged_wt) from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id),      
  eway_bill_no = (select stuff((select ',' + eway_bill_no as [text()] from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id for xml path('')),1,1,'')),        
  invoice_nos = (select stuff((select ',' + invoice_no as [text()] from tbl_lr_details where lr_details2lr_head = gc_data.gc_row_id for xml path('')),1,1,'')),      
  item_descriptions = (select stuff((select ',' + elm.name as [text()] from tbl_lr_details ld inner join  tbl_app_list_elm elm on elm.row_id=ld.lr_items2app_elm  where lr_details2lr_head = gc_data.gc_row_id for xml path('')),1,1,'')),      
  packing_type = (select stuff((select ',' + b.elm_ref as [text()] from tbl_lr_details a, tbl_app_list_elm b where a.lr_pkg_type2app_elm = b.row_id and a.lr_details2lr_head = gc_data.gc_row_id for xml path('')),1,1,'')),        
  delivery_area = isnull(to_area.name,''), user_name = login_user.login_id,      
  from_branch_name = from_branch.branch_name, to_branch_name = to_branch.branch_name ,    
  collection_type=col.name,    
  gc_type=gc.name,    
  pay_type=pay.name,    
  delivery_type=del.name    
 from @aGcData gc_data        
 inner join tbl_user login_user on login_user.row_id = gc_data.user_row_id      
 inner join tbl_branch from_branch on gc_data.from_branch_row_id = from_branch.row_id      
 inner join tbl_branch to_branch on gc_data.to_branch_row_id = to_branch.row_id      
 left outer join tbl_area to_area on gc_data.delivery_area_row_id = to_area.row_id      
 left join tbl_app_list_elm col on col.row_id=gc_data.collection_type_row_id    
  left join tbl_app_list_elm gc on gc.row_id=gc_data.gc_type_row_id    
  left join tbl_app_list_elm pay on pay.row_id=gc_data.pay_type_row_id    
  left join tbl_app_list_elm del on del.row_id=gc_data.delivery_type_row_id    
 set @sDebugTimeStamps = concat(@sDebugTimeStamps,       
  'Debug 02 milli-seconds = ', cast(DATEDIFF(millisecond, @oStartDate, getdate()) as varchar),       
  ' seconds = ', cast(DATEDIFF(second, @oStartDate, getdate()) as varchar), @sNewLine);      
        
 update @aGcData       
 set billing_party = billing_party.cust_name, billing_party_gst_no = billing_party.billing_party_gst_no,       
  sales_executive = concat(sales_contact.salutation, ' ',sales_contact.fname, ' ',sales_contact.mname),      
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
      left outer join tbl_contact sales_contact on billing_party.bus_cust_sales_exe2contact = sales_contact.row_id;      
      
 -- CS No and Bill No: a challan can be linked to a GC in two places
 --   1) tbl_lr_charges.lr_chrg_challan2challen -> tbl_challen_head
 --   2) tbl_challen_details_sales -> tbl_challen_head_sales
 -- Both are read and the challan TYPE decides the column: 'CS' -> CS No, 'CR' -> Bill No (+ Bill Date).
 declare @aGcChallan table (gc_row_id int, challan_type varchar(50), challen_id varchar(200), create_dt datetime2, challan_row_id int);

 insert into @aGcChallan (gc_row_id, challan_type, challen_id, create_dt, challan_row_id)
 select gc_data.gc_row_id, chal_head.chal_sale_sub_type, chal_head.challen_id, chal_head.create_dt, chal_head.row_id
 from @aGcData gc_data
  inner join tbl_lr_charges lr_charges on gc_data.gc_row_id = lr_charges.lr_chrg_item2lr_head
  inner join tbl_challen_head chal_head on lr_charges.lr_chrg_challan2challen = chal_head.row_id
 where chal_head.chal_sale_sub_type in ('CS', 'CR');

 insert into @aGcChallan (gc_row_id, challan_type, challen_id, create_dt, challan_row_id)
 select gc_data.gc_row_id, sales_challan.chal_sale_sub_type, sales_challan.challen_id, sales_challan.create_dt, sales_challan.row_id
 from @aGcData gc_data
  inner join dbo.TBL_CHALLEN_DETAILS_SALES sales_challan_detail on sales_challan_detail.chal_for2challr_head = gc_data.gc_row_id
  inner join dbo.TBL_CHALLEN_HEAD_SALES sales_challan on sales_challan.row_id = sales_challan_detail.chal_for2chal_head
 where sales_challan.chal_sale_sub_type in ('CS', 'CR');

 update @aGcData
 set cs_no = chal_head.challen_id
 from @aGcData gc_data
   cross apply (
     select top (1) gc_challan.challen_id
     from @aGcChallan gc_challan
     where gc_challan.gc_row_id = gc_data.gc_row_id
       and gc_challan.challan_type = 'CS'
     order by gc_challan.create_dt desc, gc_challan.challan_row_id desc
   ) as chal_head;

 update @aGcData
 set bill_no = chal_head.challen_id, bill_date = chal_head.create_dt
 from @aGcData gc_data
   cross apply (
     select top (1) gc_challan.challen_id, gc_challan.create_dt
     from @aGcChallan gc_challan
     where gc_challan.gc_row_id = gc_data.gc_row_id
       and gc_challan.challan_type = 'CR'
     order by gc_challan.create_dt desc, gc_challan.challan_row_id desc
   ) as chal_head;
      
 -- MR No / Rec Date, pass 1 (old path): GC -> tbl_lr_charges -> tbl_challen_head -> tbl_bill_challans_det -> receipt.
 -- tbl_bill_challans_det.bill_chal_det2bill_receipt points to tbl_receipts_head on some databases
 -- and to TBL_BILL_RECEIPTS on others. tbl_receipts_head is read first; TBL_BILL_RECEIPTS is the fallback.
 update @aGcData
 set mr_no = coalesce(receipt_head.bill_number, bill_receipt.bill_number), rec_date = coalesce(receipt_head.billdate, bill_receipt.billdate)
 from @aGcData gc_data
  inner join tbl_lr_charges lr_charges on gc_data.gc_row_id = lr_charges.lr_chrg_item2lr_head
  inner join tbl_challen_head chal_head on lr_charges.lr_chrg_challan2challen = chal_head.row_id
  inner join tbl_bill_challans_det bill_recpt_dtl on bill_recpt_dtl.bill_chal2challan = chal_head.row_id
  left outer join tbl_receipts_head receipt_head on receipt_head.row_id = bill_recpt_dtl.bill_chal_det2bill_receipt
  left outer join tbl_bill_receipts bill_receipt on bill_receipt.row_id = bill_recpt_dtl.bill_chal_det2bill_receipt
 where bill_recpt_dtl.bill_chal2challan = chal_head.row_id
   and (receipt_head.row_id is not null or bill_receipt.row_id is not null);

 -- MR No / Rec Date, pass 2 (sales-challan path, CR bills):
 -- GC -> tbl_challen_details_sales -> tbl_challen_head_sales -> TBL_REFERENCE -> tbl_receipt_det -> tbl_receipts_head.
 -- Only fills GCs that still have no MR No after pass 1. If a GC has several receipts, the latest one is shown.
 update @aGcData
 set mr_no = rcpt.bill_number, rec_date = rcpt.billdate
 from @aGcData gc_data
  cross apply (
    select top (1) rh.bill_number, rh.billdate
    from tbl_challen_details_sales cd
     inner join tbl_challen_head_sales ch on cd.chal_for2chal_head = ch.row_id
     inner join [TBL_REFERENCE] rf on rf._f_row_id = ch.row_id and rf.referenceid = ch.challen_id
     inner join tbl_receipt_det rd on rd.recdet2chalen_head = rf.row_id
     inner join tbl_receipts_head rh on rd.recdet2rec_head = rh.row_id
    where cd.chal_for2challr_head = gc_data.gc_row_id
      and ch.chal_sale_sub_type = 'CR'
    order by rh.billdate desc, rh.row_id desc
  ) rcpt
 where gc_data.mr_no is null;
       
 update @aGcData      
  set gc_amount = booking_sum_qry.sum_amount, deduction_amount = isnull(ded_sum_qry.sum_amount,0),       
  net_amount = grand_total - isnull(ded_sum_qry.sum_amount,0),       
  cgst_amount = (select sum(amount) from tbl_lr_charges where lr_chrg_item2lr_head = gc_data.gc_row_id and lr_chrg_hd2chrg_hd = @nCgstRowId group by lr_chrg_hd2chrg_hd),      
  sgst_amount = (select sum(amount) from tbl_lr_charges where lr_chrg_item2lr_head = gc_data.gc_row_id and lr_chrg_hd2chrg_hd = @nSgstRowId group by lr_chrg_hd2chrg_hd),      
  igst_amount = (select sum(amount) from tbl_lr_charges where lr_chrg_item2lr_head = gc_data.gc_row_id and lr_chrg_hd2chrg_hd = @nIgstRowId group by lr_chrg_hd2chrg_hd)        
 from @aGcData gc_data       
  left outer join (      
   select b.lr_chrg_item2lr_head as gc_row_id, sum(b.amount) as sum_amount      
   from @aGcData a, tbl_lr_charges b      
   where b.lr_chrg_item2lr_head = a.gc_row_id      
   and   b.lr_chrg_bp2app_elm = @nBookingBpRowId      
   group by b.lr_chrg_item2lr_head      
  ) booking_sum_qry on gc_data.gc_row_id = booking_sum_qry.gc_row_id      
  left outer join (      
   select b.lr_chrg_item2lr_head as gc_row_id, sum(b.amount) as sum_amount      
   from @aGcData a, tbl_lr_charges b      
   where b.lr_chrg_item2lr_head = a.gc_row_id      
   and   b.lr_chrg_bp2app_elm = @nDeductionBpRowId      
   group by b.lr_chrg_item2lr_head      
  ) ded_sum_qry on gc_data.gc_row_id = ded_sum_qry.gc_row_id;      
        
 insert into @aDeliveryFlowData (gc_row_id) select gc_row_id from @aGcData;      
       
 update @aDeliveryFlowData      
  set coll_row_id = max_coll_data.coll_row_id, coll_no = max_coll_data.coll_no, coll_date = max_coll_data.coll_date      
 from @aDeliveryFlowData as gc_flow_data      
 inner join (      
  select coll_head.row_id as coll_row_id, coll_head.coll_no, coll_head.create_dt as coll_date, coll_dtl.coll_lnk2lr_head as gc_row_id,      
   row_number() over (partition by coll_dtl.coll_lnk2lr_head order by coll_head.row_id desc) as row_num      
  from tbl_coll_direct_details as coll_dtl      
   inner join tbl_coll_head as coll_head on coll_dtl.coll_details2coll_head = coll_head.row_id                                                          
   inner join @aDeliveryFlowData as gc_row_ids on gc_row_ids.gc_row_id = coll_dtl.coll_lnk2lr_head      
 ) max_coll_data on gc_flow_data.gc_row_id = max_coll_data.gc_row_id;      
      
 update @aDeliveryFlowData      
  set gdm_row_id = coreqry.gdm_row_id, gdm_id = coreqry.gdm_id, gdm_date = coreqry.gdm_date      
 from @aDeliveryFlowData gc_row_ids       
 inner join (      
  select gc_data.gc_row_id, gdm_head.gdm_id, gdm_dtl.gdm_det2gdm_head as gdm_row_id, gdm_head.entry_date as gdm_date,      
   row_number() over(partition by gdm_dtl.lr_dispatched2lr_head       
     order by gdm_dtl.row_id desc) as rownum         
  from  @aGcData gc_data      
   inner join tbl_gdm_details gdm_dtl on gc_data.gc_row_id = gdm_dtl.lr_dispatched2lr_head       
   inner join tbl_gdm_head gdm_head on gdm_head.row_id = gdm_dtl.gdm_det2gdm_head      
  ) coreqry on gc_row_ids.gc_row_id = coreqry.gc_row_id      
  where coreqry.rownum=1;      
       
 update @aDeliveryFlowData      
 set lhs_row_id = lhs_det.lhs_det2lhs_head, lhs_no = lhs_head.lhs_no, lhs_date = lhs_head.create_dt      
 from @aDeliveryFlowData gc_row_ids      
  inner join tbl_lhs_det lhs_det on gc_row_ids.gdm_row_id = lhs_det.lhs_gdm2gdm_head      
  inner join tbl_lhs_head lhs_head on lhs_det.lhs_det2lhs_head = lhs_head.row_id;       
       
 update @aDeliveryFlowData      
  set lar_row_id = lar_head.row_id, lar_no = lar_head.lar_numer,  lar_date = lar_head.create_dt      
 from  @aDeliveryFlowData gc_row_ids      
  inner join tbl_lar_head lar_head on gc_row_ids.gdm_row_id = lar_head.lar_gdm2gdm;      
      
 update @aDeliveryFlowData      
  set pod_row_id = podqry.pod_row_id, pod_upload_date = podqry.pod_upload_date, ds_id = podqry.ds_id, ds_date = podqry.ds_date      
 from @aDeliveryFlowData flow_data      
 inner join      
 (      
  select coreqry.gc_row_id, isnull(coreqry.pod_row_id,0) as pod_row_id, coreqry.pod_upload_date, coreqry.ds_id, coreqry.ds_date      
  from (      
  select gc_data.gc_row_id, pod_dtl.row_id as pod_row_id, pod_dtl.del_date as pod_upload_date, pod_head.ds_id, pod_head.ds_date,      
   row_number() over(partition by pod_dtl.pod_lr2lr_head       
      order by pod_dtl.del_date desc) as rownum         
  from @aGcData gc_data      
   inner join tbl_pod_details pod_dtl on gc_data.gc_row_id = pod_dtl.pod_lr2lr_head       
   inner join tbl_ds_head pod_head on pod_dtl.pod_details2ds_head = pod_head.row_id      
  ) coreqry      
  where coreqry.rownum=1      
 ) podqry on flow_data.gc_row_id = podqry.gc_row_id;       
      
 update @aDeliveryFlowData      
 set drs_row_id = coreqry.drs_row_id, drs_no = coreqry.drs_no, drs_date = coreqry.drs_date       
 from @aDeliveryFlowData gc_row_ids      
 left outer join (      
   select drs_dtl.ts_det2lr_head, drs_head.temposheet_no as drs_no, drs_dtl.ts_det2ts_head as drs_row_id, drs_dtl.linked_dt as drs_date,      
        row_number() over(partition by drs_dtl.ts_det2lr_head order by drs_dtl.linked_dt desc) as rownum      
   from tbl_temposheet_det drs_dtl      
   inner join tbl_temposheet_head drs_head on drs_dtl.ts_det2ts_head = drs_head.row_id      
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
      
 update @aGcData       
 set gdm_id = flow_data.gdm_id, lhs_no = flow_data.lhs_no,lhs_row_id=  flow_data.lhs_row_id,gdm_row_id = flow_data.gdm_row_id,    
   drs_no = flow_data.drs_no, drs_date = flow_data.drs_date,      
   settlement_no = flow_data.drs_settle_no, settlement_date = flow_data.drs_settle_date,         
   tur_no = flow_data.lar_no, tur_date = flow_data.lar_date,      
   pod_upload_date = flow_data.pod_upload_date, ds_id = flow_data.ds_id, ds_date = flow_data.ds_date      
 from @aGcData gc_data         
  inner join @aDeliveryFlowData flow_data on gc_data.gc_row_id = flow_data.gc_row_id      
        
 set @sDebugTimeStamps = concat(@sDebugTimeStamps,       
  'Debug 03 milli-seconds = ', cast(DATEDIFF(millisecond, @oStartDate, getdate()) as varchar),       
  ' seconds = ', cast(( DATEDIFF(millisecond, @oStartDate, getdate()) * 1.0 / 1000) as varchar), @sNewLine);      
       
 --delete from @aDeliveryFlowData;      
 SELECT      
ISNULL(gc_data.gc_row_id,0) gc_row_id,      
ISNULL(gc_data.lr_id,'') lr_id,      
format(gc_data.lr_date,@sRwfDateFormat) as lr_date,      
ISNULL(gc_data.gc_type,'') gc_type,      
ISNULL(gc_data.pay_type,'') pay_type,      
ISNULL(gc_data.collection_type,'') collection_type,      
ISNULL(gc_data.delivery_type,'') delivery_type,      
ISNULL(gc_data.packing_type,'') packing_type,      
      
ISNULL(gc_data.from_cntr_branch_name,'') from_cntr_branch_name,      
ISNULL(gc_data.from_branch_row_id,0) from_branch_row_id,      
ISNULL(gc_data.from_branch_name,'') from_branch_name,      
      
ISNULL(gc_data.to_cntr_branch_name,'') to_cntr_branch_name,      
ISNULL(gc_data.to_branch_row_id,0) to_branch_row_id,      
ISNULL(gc_data.to_branch_name,'') to_branch_name,      
ISNULL(destination_city.city_name,'') to_city,
ISNULL(vehicle.rto_no,'') vehicle_no,
ISNULL(vehicle_type.type_id,'') vehicle_type,
ISNULL(vehicle_owner.CUST_NAME,'') vehicle_owner,
      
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
      
isnull(format(gc_data.bill_date,@sRwfDateFormat),'') as bill_date,      
ISNULL(gc_data.bill_no,'') bill_no,      
ISNULL(gc_data.cs_no,'') cs_no,      
ISNULL(gc_data.mr_no,'') mr_no,      
      
isnull(format(gc_data.rec_date,@sRwfDateFormat),'') as rec_date,      
      
ISNULL(gc_data.delivery_area_row_id,0) delivery_area_row_id,      
ISNULL(gc_data.delivery_area,'') delivery_area,      
      
ISNULL(gc_data.invoice_nos,'') invoice_nos,      
ISNULL(gc_data.invoice_value,0) invoice_value,      
      
ISNULL(gc_data.item_descriptions,'') item_descriptions,      
ISNULL(gc_data.item_rate,0) item_rate,      
      
ISNULL(gc_data.total_quantity,0) total_quantity,      
ISNULL(gc_data.total_actual_weight,0) total_actual_weight,      
ISNULL(gc_data.total_charged_weight,0) total_charged_weight,      
      
ISNULL(gc_data.grand_total,0) grand_total,      
      
ISNULL(gc_data.eway_bill_no,'') eway_bill_no,      
ISNULL(gc_data.reference_no,'') reference_no,      
      
ISNULL(gc_data.sales_executive,'') sales_executive,      
      
ISNULL(gc_data.service_tax,0) service_tax,      
ISNULL(gc_data.gc_amount,0) gc_amount,      
ISNULL(gc_data.cgst_amount,0) cgst_amount,      
ISNULL(gc_data.igst_amount,0) igst_amount,      
ISNULL(gc_data.sgst_amount,0) sgst_amount,      
ISNULL(gc_data.deduction_amount,0) deduction_amount,      
ISNULL(gc_data.net_amount,0) net_amount,      
ISNULL(gc_data.gdm_row_id,'') gdm_row_id,     
ISNULL(gc_data.gdm_id,'') gdm_id,      
ISNULL(gc_data.lcm_id,'') lcm_id,      
isnull(format(gc_data.lcm_date,@sRwfDateFormat),'') as lcm_date,      
      
ISNULL(gc_data.lhs_no,'') lhs_no,      
isnull(gc_data.lhs_row_id,0) as lhs_row_id,    
ISNULL(gc_data.drs_no,'') drs_no,      
isnull(format(gc_data.drs_date,@sRwfDateFormat),'') as drs_date,      
      
ISNULL(gc_data.settlement_no,'') settlement_no,      
isnull(format(gc_data.settlement_date,@sRwfDateFormat),'') as settlement_date,      
      
ISNULL(gc_data.tur_no,'') tur_no,      
isnull(format(gc_data.tur_date,@sRwfDateFormat) ,'') as tur_date,      
      
isnull(format(gc_data.ds_date,@sRwfDateFormat),'') as ds_date,      
ISNULL(gc_data.ds_id,'') ds_id,      
      
ISNULL(gc_data.pod_status,'') pod_status,      
isnull(format(gc_data.pod_upload_date,@sRwfDateFormat) ,'') as pod_upload_date,      
      
ISNULL(gc_data.user_row_id,0) user_row_id,      
ISNULL(gc_data.user_name,'') user_name  ,    
ISNULL(gc_data.Booking_type,'') as Booking_type,    
ISnull(gc_data.short_qty,0) as Short_Qty,    
ISNULL(gc_data.extra_qty,0) as Extra_Qty,
'' as QuotationNo,
'' as LocalRoute
      
FROM @aGcData gc_data
LEFT JOIN tbl_lr_head lr_head ON lr_head.row_id = gc_data.gc_row_id
LEFT JOIN tbl_city destination_city ON destination_city.row_id = lr_head.lr_tocity
LEFT JOIN tbl_vehicle_master vehicle ON vehicle.row_id = lr_head.lr_vehicle2vehicle
LEFT JOIN tbl_vehicle_type vehicle_type ON vehicle_type.row_id = vehicle.vehicle2vehicle_type
LEFT JOIN TBL_BUS_CUST vehicle_owner ON vehicle_owner.row_id = vehicle.veh_owner2contact;
      
 set @sDebugTimeStamps = concat(@sDebugTimeStamps, 'End of execution = ',convert(varchar(50), getdate() , 126), @sNewLine);      
 print @sDebugTimeStamps;      
end;