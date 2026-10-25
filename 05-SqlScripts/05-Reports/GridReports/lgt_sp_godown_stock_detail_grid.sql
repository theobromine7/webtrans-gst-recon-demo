/* 
   Date          : 05-05-2025, 22-09-2025
   SP Name       : lgt_sp_godown_stock_grid
   Description   : This SP will get godown stock data to display on grid on Angular screen
*/

alter procedure lgt_sp_godown_stock_detail_grid (                      
                       
 @sPayType varchar(200),                      
 @sFromBranches varchar(max),                       
 @sToBranches varchar(max),                      
 @sUseAllData varchar(1),            
 @loginuser int,          
 @sRoutes varchar(max)          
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
 declare @aRouteIds table (route_row_id int primary key);                       
                    
                       
 declare @aSiteCntrBranches table (                      
   site_row_id int primary key, site_branch_name varchar(100), cntr_row_id int, cntr_branch_name varchar(100)                      
  );                      
  if @sUseAllData='1'                      
  begin                      
                    
  insert into @aFromBranches (branch_row_id)                       
  select a.row_id                      
  from tbl_branch a           
  INNER JOIN  TBL_USER_BRANCH UB ON a.row_id=UB.usr_branch2branch                     
  where a.branch_status2app_elm=@nActiveStatusRowId  AND  UB.branch2user =@loginuser                   
                       
 insert into @aToBranches (branch_row_id)                       
  select a.row_id                      
  from tbl_branch a                   
  where a.branch_status2app_elm=@nActiveStatusRowId                       
                      
 insert into @aPayTypeRowIds (app_elm_row_id)                       
 select b.row_id                       
 from tbl_app_list a, tbl_app_list_elm b                      
 where b.list_elm2app_list = a.row_id                      
 and   a.list_ref = 'LR_PAYMENT_TYPES'    
           
 insert into @aRouteIds (route_row_id)                       
  select a.row_id                      
  from tbl_local_route a           
  INNER JOIN  TBL_USER_BRANCH UB ON a.branch2branch=UB.usr_branch2branch                     
  where UB.branch2user =@loginuser                       
                       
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
           
 insert into @aRouteIds (route_row_id)                       
 select a.row_id                      
 from tbl_local_route a                      
 where exists (                      
  select cast(val as int)                       
  from dbo.fn_String_To_Table(@sRoutes, ',', 1)                       
  where cast(val as int) = a.row_id                      
 );                         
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
 delivery_type nvarchar(500),                      
 delivery_type_row_id int,                      
 godown_branch nvarchar(500),                      
 godown_branch_row_id int,                       
 lr_create_date date,                      
 item_qty int,                      
 actual_wt decimal(18,4),                      
 charged_wt decimal(18,4),                      
                        
 invoice_no nvarchar(1000),                      
 invoice_value  decimal(18,4),                      
 lr_total_amount  decimal(18,4),                      
 currunt_lr_status nvarchar(200) ,                
  eway_bills nvarchar(max) ,                
  lar_date date,                
  lar_no nvarchar(100),                
aging_days int ,                
  LocalRoute nvarchar(100),              
  shortqty  varchar(300),extraqty varchar(300) ,          
  LocalRouterowid int               
);                      
                      
                        
           
                                                                
 INSERT INTO #godownsotckdata (                      
   lr_status_row_id,from_branch_row_id,to_branch_row_id,currunt_branch_row_id,consignor_row_id,consignee_row_id,                      
   packaging_type_row_id,pay_type_row_id,booking_type_row_id,coll_type_row_id,delivery_type_row_id,godown_branch_row_id,                      
   lr_id,lr_row_id,lr_create_date,item_qty,actual_wt,charged_wt,invoice_no,invoice_value,lr_total_amount,eway_bills                      
)                      
SELECT                       
   lr_ops_status2app_elm, lr_frm2branch , lr_to2branch, lr_current_br2site,  lr_cor2bc_cust,lr_con2bc_cust,                      
   0, lr_payment_type2app_elm, lr_type2app_elm, lr_coll_typ2coll_typ, lr_del_typ2app_elm, lr_gdn2branch,                      
   lr_id,l.row_id,creation_dt,l.lr_total_qty,l.lr_total_weight,l.lr_total_weight,l.invoice_no,l.invoice_value              
   ,ISNULL(TRY_CONVERT(DECIMAL(18,2), grand_total), 0)                 
   , l.eway_bill_no                
 from  tbl_LR_head l WITH (NOLOCK)                      
                    
--inner join @aToBranches tobr ON tobr.branch_row_id=l.lr_to2branch                       
--inner join @aFromBranches fbr ON fbr.branch_row_id=l.lr_current_br2site                          
--inner join @aPayTypeRowIds pay_type on pay_type.app_elm_row_id=l.lr_payment_type2app_elm                      
                       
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
AND (         @sToBranches = ''         OR @sToBranches = '-1'         OR EXISTS (             SELECT 1             FROM @aToBranches tb             WHERE tb.branch_row_id = l.lr_to2branch         )     )                
AND (         @sFromBranches = ''         OR          
             
              
@sFromBranches = '-1'         OR EXISTS (             SELECT 1             FROM @aFromBranches fb             WHERE fb.branch_row_id = l.lr_current_br2site         )     )      AND (         @sPayType = ''         OR @sPayType = '-1'         OR EXISTS ( 
   
    
      
        
          
            
              
SELECT 1             FROM @aPayTypeRowIds pt             WHERE pt.app_elm_row_id = l.lr_payment_type2app_elm         )     )                
 and isnull(l.lr_payment_type2app_elm,0) <>0                
 and isnull(l.lr_current_br2site,0) <>0                
 and isnull(l.lr_to2branch,0) <>0;                
                
                
update gd                
set gd.packaging_type_row_id=lrdet.lr_pkg_type2app_elm                
from #godownsotckdata gd inner JOIN TBL_LR_DETAILS lrdet with (nolock) ON lrdet.lr_details2lr_head = gd .lr_row_id                  
                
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
 gd.shortqty = x.ShortQuantity,       
 gd.extraqty = x.extra_qty              
FROM #godownsotckdata gd                
OUTER APPLY                
(                
    SELECT TOP 1                 
        lar.lar_numer,                
        lar.create_dt,              
  ld.ShortQuantity,              
  ISNULL(ldr.extra_qty,0) extra_qty               
    FROM tbl_lr_head lr                
    INNER JOIN tbl_gdm_details gdm                 
        ON gdm.lr_dispatched2lr_head = lr.row_id                
    INNER JOIN TBL_LAR_DETAILS ld                 
        ON ld.lar_details2gdm_details = gdm.ROW_ID                
    INNER JOIN tbl_lar_head lar                 
        ON lar.row_id = ld.lar_details2lar_head                
    LEFT JOIN  TBL_LAR_EXTRA_DETAILS ldr with (nolock) on ldr.lar_extra2lr_head = lr.row_id                             
    WHERE lr.row_id = gd.lr_row_id                
    ORDER BY lar.create_dt DESC                
) x;                
                
                        
                      
   ----     Update all app list elm                   
   update gd                      
   set gd.lr_status = lr_sts.name,                      
   gd.pay_type=lr_pay_type.name,                      
   gd.packaging_type=lr_pkg_type.name,                      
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
   gd.consignor_contact_no=con.cell_no   ,                
   gd.LocalRoute = lc.local_route_name,              
   gd.consignee_row_id=cone.row_id ,          
   gd.LocalRouterowid= cone.party2local_route               
   from #godownsotckdata gd                      
   left join tbl_app_list_elm lr_sts with(nolock) on lr_sts.row_id=gd.lr_status_row_id                      
   left join tbl_app_list_elm lr_pay_type with(nolock) on lr_pay_type.row_id=gd.pay_type_row_id                      
   left join tbl_app_list_elm lr_pkg_type with(nolock) on lr_pkg_type.row_id=gd.packaging_type_row_id                      
   left join tbl_app_list_elm lr_booking_type with(nolock) on lr_booking_type.row_id=gd.booking_type_row_id                      
   left join tbl_app_list_elm lr_coll_type with(nolock) on lr_coll_type.row_id=gd.coll_type_row_id                      
   left join tbl_app_list_elm lr_delivery_type with(nolock) on lr_delivery_type.row_id=gd.delivery_type_row_id                      
    left join tbl_branch fb with(nolock) on fb.row_id=gd.from_branch_row_id                      
   left join tbl_branch cb with(nolock) on cb.row_id=gd.currunt_branch_row_id                      
   left join tbl_branch tb with(nolock) on tb.row_id=gd.to_branch_row_id                      
   left join tbl_branch gb with(nolock) on gb.row_id=gd.godown_branch_row_id                      
    left join tbl_bus_cust cone with(nolock) on cone.row_id=gd.consignee_row_id                      
   left join tbl_bus_cust con with(nolock) on con.row_id=gd.consignor_row_id                 
   left join TBL_LOCAL_ROUTE Lc with (nolock) on lc.row_id = cone.party2local_route                
              
   IF OBJECT_ID('tempdb..#HoldLR') IS NOT NULL              
    DROP TABLE #HoldLR;              
              
CREATE TABLE #HoldLR              
(              
    consignee_row_id INT PRIMARY KEY,              
    cust_name NVARCHAR(500)              
);              
              
DECLARE @isApplycndtn INT = 0;              
              
SELECT @isApplycndtn = ISNULL(def_value,0)              
FROM TBL_APP_CONFIG_VAR              
WHERE var_name = 'TS_SET_BALANCELRLOCK';              
              
IF @isApplycndtn = 1              
BEGIN              
    INSERT INTO #HoldLR(consignee_row_id,cust_name)              
    SELECT              
        b.row_id,              
        b.cust_name              
    FROM tbl_settlement_head sh WITH (NOLOCK)              
    INNER JOIN TBL_settlement_detail sd              
        ON sh.row_id = sd.set_for2st_head              
    INNER JOIN tbl_lr_head l WITH (NOLOCK)              
        ON l.row_id = sd.lr2lr_head              
    LEFT JOIN TBL_BUS_CUST b WITH (NOLOCK)              
        ON b.row_id = l.lr_con2bc_cust     -- Changed here              
    LEFT JOIN tbl_impacted_docs id WITH (NOLOCK)              
        ON l.row_id = id.foc_row_id              
       AND id.foc_obj_id = 20              
    WHERE l.lr_payment_type2app_elm = 268435463              
      AND NOT EXISTS              
      (              
          SELECT 1              
          FROM TBL_settlement_detail cashset              
          WHERE cashset.lr2lr_head = sd.lr2lr_head              
            AND ISNULL(cashset.payment_status2app_elm,0) <> 268435634              
      )              
      AND NOT EXISTS              
      (              
          SELECT 1              
          FROM tbl_challen_details_sales csd WITH (NOLOCK)              
          INNER JOIN tbl_challen_head_sales chs WITH (NOLOCK)              
              ON chs.row_id = csd.chal_for2chal_head              
          WHERE csd.chal_for2challr_head = sd.lr2lr_head              
            AND chs._f_obj_id = 1001              
            AND ISNULL(chs.receiptmode2AppElm,0) <> 268435634              
      )              
      AND ISNULL(b.is_logistics,0)=0              
      AND impacteddoc2case IS NULL              
      AND CONVERT(date,l.creation_dt)>'2025-04-01'              
    GROUP BY b.row_id,b.cust_name              
    HAVING COUNT(l.lr_id)>2;              
END              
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
    ISNULL(delivery_type, '')                     AS delivery_type,                      
    ISNULL(godown_branch, '')                AS godown_branch,                      
   CONVERT(VARCHAR(10), lr_create_date, 105)              AS lr_create_date,                      
    ISNULL(item_qty, 0)                      AS item_qty,                      
    ISNULL(actual_wt, 0)                     AS actual_wt,                      
    ISNULL(charged_wt, 0)                    AS charged_wt,                      
    ISNULL(invoice_no, '')                   AS invoice_no,                      
    ISNULL(invoice_value, 0)                 AS invoice_value,                      
    ISNULL(lr_total_amount, 0)               AS lr_total_amount,                 
 isnull(eway_bills,'') AS eway_bills,                
  isnull(CONVERT(VARCHAR(10), lar_date, 105),'') as lar_date,                
     ISNULL(DATEDIFF(DAY, lar_date, GETDATE()), '') AS aging_days,                
      isnull(lar_no,'') as lar_no,                
                
    CASE                       
        WHEN ISNULL(currunt_branch_row_id, 0) = ISNULL(from_branch_row_id, 0) THEN 'Booking'      
        WHEN ISNULL(currunt_branch_row_id, 0) = ISNULL(to_branch_row_id, 0)   THEN 'Delivery'                      
        ELSE 'Crossing'                      
    END AS currunt_lr_status                 
     , isnull(LocalRoute,'') as LocalRoute              
  ,              
 isnull(shortqty,'0') +' '+'Short' shortqty               
 ,isnull(extraqty,'0')  +' '+'Extra' extraqty ,              
 CASE     WHEN hl.consignee_row_id IS NOT NULL THEN 'Hold'     ELSE '' END AS DRS_Status                 
FROM #godownsotckdata gd               
LEFT JOIN #HoldLR hl     ON gd.consignee_row_id = hl.consignee_row_id     
INNER JOIN  TBL_USER_BRANCH UB ON gd.currunt_branch_row_id=UB.usr_branch2branch                     
where  UB.branch2user =@loginuser          
 and (@sRoutes = '' OR @sRoutes = '-1'           
       OR EXISTS ( SELECT 1 FROM @aRouteIds tb WHERE tb.route_row_id = gd.LocalRouterowid ))                   
ORDER BY lr_status, lr_create_date;                      
                                                                                      
                         
 print concat(cast(getdate() as varchar), ' Debug 04 report execution completed');                        
final_exit:                      
                       
end; 