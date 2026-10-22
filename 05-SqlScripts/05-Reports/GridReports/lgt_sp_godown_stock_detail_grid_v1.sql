/* 
   Date          : 05-05-2025, 22-09-2025
   SP Name       : lgt_sp_godown_stock_grid
   Description   : This SP will get godown stock data to display on grid on Angular screen
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_godown_stock_detail_grid_v1' and type = 'P')
begin
   drop procedure lgt_sp_godown_stock_detail_grid_v1;
end

go

      -- lgt_sp_godown_stock_detail_grid_v1 '','','',''
Create procedure lgt_sp_godown_stock_detail_grid_v1(      
       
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
 lar_delivery_type nvarchar(500),      
 lar_delivery_type_row_id int,      
 pay_type nvarchar(500),      
 pay_type_row_id int,      
 booking_type nvarchar(500),      
 booking_type_row_id int,  
 
 coll_type nvarchar(500),      
 coll_type_row_id int,      
 delivery_type nvarchar(500),      
 delivery_type_row_id int,      
 godown_branch nvarchar(500),      
 godown_branch_row_id int,       
 lr_create_date date,      
 item_qty int,      
 wt nvarchar(1000),      
 charged_wt nvarchar(1000),      
        
 invoice_no nvarchar(1000),      
 invoice_value  nvarchar(1000),      
 lr_total_amount  nvarchar(1000),      
 currunt_lr_status nvarchar(200) ,
  eway_bills nvarchar(max) ,
  lar_date date,
  lar_no nvarchar(100),
    lar_row_id int,
  aging_days int,
  case_id nvarchar(100)
);      
      
        
                                                                    
                                                
 INSERT INTO #godownsotckdata (      
   lr_status_row_id,from_branch_row_id,to_branch_row_id,currunt_branch_row_id,consignor_row_id,consignee_row_id,      
   lar_delivery_type_row_id,pay_type_row_id,booking_type_row_id,coll_type_row_id,delivery_type_row_id,godown_branch_row_id,      
   lr_id,lr_row_id,lr_create_date,item_qty,wt,charged_wt,invoice_no,invoice_value,lr_total_amount,eway_bills      
)      
SELECT       
   lr_ops_status2app_elm, lr_frm2branch , lr_to2branch, lr_current_br2site, lr_con2bc_cust, lr_cor2bc_cust,      
   LARDeltype.row_id, lr_payment_type2app_elm, lr_type2app_elm, lr_coll_typ2coll_typ, lr_del_typ2app_elm, lr_gdn2branch,      
   lr_id,l.row_id,creation_dt,l.lr_total_qty ,l.lr_total_weight,l.lr_total_weight,l.invoice_no,l.invoice_value,grand_total  
   , l.eway_bill_no
 from  tbl_LR_head l WITH (NOLOCK)      
--inner JOIN TBL_LR_DETAILS lrdet with (nolock) ON lrdet.lr_details2lr_head = l .row_id       
--inner join @aToBranches tobr ON tobr.branch_row_id=l.lr_to2branch       
--inner join @aFromBranches fbr ON fbr.branch_row_id=l.lr_current_br2site      
      
--inner join @aPayTypeRowIds pay_type on pay_type.app_elm_row_id=l.lr_payment_type2app_elm   
inner join  TBL_GDM_DETAILS GDT WITH (NOLOCK) ON GDT.lr_dispatched2lr_head = l.ROW_ID  INNER JOIN               
 TBL_GDM_HEAD GH WITH (NOLOCK) ON GH.ROW_ID = GDT.gdm_det2gdm_head INNER JOIN              
 TBL_LAR_HEAD LAR WITH (NOLOCK) ON LAR.lar_gdm2gdm = GH.ROW_ID  and lar.lar_created2branch=l.lr_current_br2site  -- fbr.branch_row_id  
 INNER JOIN              
 TBL_LAR_DETAILS LARDT WITH (NOLOCK) ON LARDT.lar_details2lar_head = LAR.ROW_ID  AND               
 LARDT.lar_details2gdm_head = GH.ROW_ID AND lar_details2gdm_details=GDT.ROW_ID  INNER JOIN    
  TBL_APP_LIST_ELM LARDeltype   with (nolock) ON LARDeltype.row_id =LARDT.lar_details_del_type2app_elm  
       
WHERE      l.lr_id NOT LIKE '24DKM%'  and
LARDeltype.ELM_REF='GODOWN_DELIVERY' and 
isnull(l.is_pod_created,0)  <> 1 and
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
  and l.row_id not in (select pod_lr2lr_head from TBL_POD_DETAILS  with (nolock) ) 
  and l.row_id not in (select lr.row_id from tbl_gdm_details gdt with (nolock) inner join               
 tbl_gdm_head gh with (nolock) on gh.row_id = gdt.gdm_det2gdm_head inner join              
 tbl_lr_head lr with (nolock) on lr.row_id = lr_dispatched2lr_head              
 where   gh.gdm_from_br2branch = lr.lr_current_br2site )
 and l.row_id not in (   SELECT ldm_set_det2lr_head  FROM TBL_LDM_SETTLEMENT_DET LSD WITH (NOLOCK)  INNER JOIN   TBL_APP_LIST_ELM SETAP WITH (NOLOCK) ON SETAP.row_id = LSD.ldm_set_det_status2app_elm               
WHERE SETAP.elm_ref IN ('BALANCE_T','CASH_T','CHEQUE_T') )
and l.row_id not in ( SELECT branchvas_det2lr_head  FROM TBL_BRANCHVASULI_DET LSD WITH (NOLOCK )    )
and l.creation_dt > '2024/01/04' 
AND (
       @sToBranches = ''
       OR @sToBranches = '-1'
       OR EXISTS
       (
           SELECT 1
           FROM @aToBranches tb
           WHERE tb.branch_row_id = l.lr_to2branch
       )
    )

AND (
       @sFromBranches = ''
       OR @sFromBranches = '-1'
       OR EXISTS
       (
           SELECT 1
           FROM @aFromBranches fb
           WHERE fb.branch_row_id = l.lr_current_br2site
       )
    )

AND (
       @sPayType = ''
       OR @sPayType = '-1'
       OR EXISTS
       (
           SELECT 1
           FROM @aPayTypeRowIds pt
           WHERE pt.app_elm_row_id = l.lr_payment_type2app_elm
       )
    )


update gd
set gd.case_id=isnull(impacteddoc2case,'')
from #godownsotckdata gd inner JOIN 
 tbl_impacted_docs id with (nolock) on id.foc_row_id = gd .lr_row_id    AND foc_obj_id = 20  

UPDATE gd
SET gd.eway_bills = STUFF(
(
    SELECT ',' + CAST(ld2.eway_bill_no AS VARCHAR(50))
    FROM tbl_lr_details ld2
    WHERE ld2.lr_details2lr_head = gd.lr_row_id
    FOR XML PATH(''), TYPE
).value('.', 'NVARCHAR(MAX)'),1,1,'')
FROM #godownsotckdata gd

UPDATE gd
SET 
    gd.lar_no = x.lar_numer,
    gd.lar_date = x.create_dt,
    gd.lar_row_id = x.lar_row_id
FROM #godownsotckdata gd
OUTER APPLY
(
    SELECT TOP 1 
	    lar.row_id AS lar_row_id,
        lar.lar_numer,
        lar.create_dt
    FROM tbl_lr_head lr
    INNER JOIN tbl_gdm_details gdm 
        ON gdm.lr_dispatched2lr_head = lr.row_id
    INNER JOIN TBL_LAR_DETAILS ld 
        ON ld.lar_details2gdm_head = gdm.gdm_det2gdm_head
    INNER JOIN tbl_lar_head lar 
        ON lar.row_id = ld.lar_details2lar_head
    WHERE lr.row_id = gd.lr_row_id
    ORDER BY lar.create_dt DESC
) x;

        
      
   ----     Update all app list elm       
   update gd      
   set gd.lr_status = lr_sts.name,      
   gd.pay_type=lr_pay_type.name,      
   gd.lar_delivery_type=lr_pkg_type.name,      
   gd.booking_type=lr_booking_type.name,      
   gd.coll_type=lr_coll_type.name,      
   gd.delivery_type=lr_delivery_type.name,      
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
   left join tbl_app_list_elm lr_pkg_type with(nolock) on lr_pkg_type.row_id=gd.lar_delivery_type_row_id      
   left join tbl_app_list_elm lr_booking_type with(nolock) on lr_booking_type.row_id=gd.booking_type_row_id      
   left join tbl_app_list_elm lr_coll_type with(nolock) on lr_coll_type.row_id=gd.coll_type_row_id      
   left join tbl_app_list_elm lr_delivery_type with(nolock) on lr_delivery_type.row_id=gd.delivery_type_row_id      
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
    ISNULL(lar_delivery_type, '')               AS lar_delivery_type,      
    ISNULL(pay_type, '')                     AS pay_type,      
    ISNULL(booking_type, '')                 AS booking_type,      
    ISNULL(coll_type, '')                    AS coll_type,      
    ISNULL(delivery_type, '')                     AS delivery_type,      
    ISNULL(godown_branch, '')                AS godown_branch,      
   CONVERT(VARCHAR(10), lr_create_date, 105)              AS lr_create_date,      
    ISNULL(item_qty, 0)                      AS item_qty,      
    ISNULL(wt, 0)                     AS wt,      
    ISNULL(charged_wt, 0)                    AS charged_wt,      
    ISNULL(invoice_no, '')                   AS invoice_no,      
    ISNULL(invoice_value, 0)                 AS invoice_value,      
    ISNULL(lr_total_amount, 0)               AS lr_total_amount, 
	isnull(eway_bills,'') AS eway_bills,
	 isnull(CONVERT(VARCHAR(10), lar_date, 105),'') as lar_date,
     ISNULL(DATEDIFF(DAY, lar_date, GETDATE()), '') AS aging_days,
      isnull(lar_no,'') as lar_no,
	  isnull(lar_row_id,0) as lar_row_id,
    CASE       
        WHEN ISNULL(currunt_branch_row_id, 0) = ISNULL(from_branch_row_id, 0) THEN 'Booking'      
        WHEN ISNULL(currunt_branch_row_id, 0) = ISNULL(to_branch_row_id, 0)   THEN 'Delivery'      
        ELSE 'Crossing'      
    END AS currunt_lr_status ,
	isnull(case_id,'') as case_id
      
FROM #godownsotckdata      
ORDER BY lr_status, lr_create_date;      
                                                                      
         
 print concat(cast(getdate() as varchar), ' Debug 04 report execution completed');        
final_exit:      
       
end; 

go

/*

DECLARE @sFromBranches NVARCHAR(MAX);
DECLARE @sToBranches NVARCHAR(MAX);


SELECT @sFromBranches =
    STUFF((
        SELECT ',' + CAST(row_id AS NVARCHAR(20))
        FROM tbl_branch       
        FOR XML PATH(''), TYPE
    ).value('.', 'NVARCHAR(MAX)'), 1, 1, '');

SELECT @sToBranches =
    STUFF((
        SELECT ',' + CAST(row_id AS NVARCHAR(20))
        FROM tbl_branch        
        FOR XML PATH(''), TYPE
    ).value('.', 'NVARCHAR(MAX)'), 1, 1, '');



EXEC lgt_sp_godown_stock_detail_grid
      @sPayType       = 'TBB,PAID,TO_PAY,FOC',  
      @sFromBranches  = @sFromBranches,
      @sToBranches    = @sToBranches,
      @sUseAllData    = '0';
		
*/	
