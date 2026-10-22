if exists(select 1 from sys.objects where lower(name) = '[lgt_rpt_pendingGcforBilling]' and type = 'P')
begin
   drop procedure lgt_rpt_pendingGcforBilling
end

go     
CREATE PROCEDURE lgt_rpt_pendingGcforBilling    
--declare       
 @FromDate datetime ,--='01/01/2016',                                                                                                                            
 @ToDate datetime ,-- ='12/12/2026',                                                                                  
 @PayType as varchar(max), -- ='TBB'                                                                  
 @billing_party AS VARCHAR(MAX),--='268492382,268491642,268491942,268491942',                 
 @tobranch AS VARCHAR(MAX) -- ='268436348,268436368,268436474',                                                              
 --@PartyType AS VARCHAR(MAX)--  ='BILLING'                                                           
 AS         
       
 BEGIN                                                                                                      
                      
 SET NOCOUNT ON;                                                                                    
 Declare @Date DATETIME                                                                                                  
 SET @Date = '2017-03-31'                                                                                                 
 Declare @TBB varchar(20)                                                                                                      
 SET @TBB = 'TBB'                                                                                                 
 Declare @DELIVERED varchar(20)                                                                                                      
 SET @DELIVERED = 'DELIVERED'                                                                                               
                                                                              
 declare @startproc datetime                                                                                            
 declare @endproc datetime                                                                                            
 declare @time integer                                                                                            
 declare @todaydate datetime                                         
 set @todaydate = GETDATE()                                                                                      
 declare @Sp_Name Varchar(100)                                                                                            
 SET @Sp_Name = 'GCPendingFor Billing-lgt_rpt_pendingGcforBilling"'                                                                                             
                                                                              
 select @startproc = getdate()                                                                                    
          
       
 CREATE TABLE #branch (  branch_row_id INT PRIMARY KEY  );      
 INSERT INTO #branch SELECT       
 CAST([val] AS INT) FROM dbo.fn_String_To_Table(@tobranch, ',', 1);      
      
 create table #gcpendbilling (lrrowid int primary key)      
 insert into #gcpendbilling      
 select g.row_id from (      
   SELECT   dbo.TBL_LR_HEAD.row_id                                                      
   FROM  dbo.TBL_LR_HEAD  WITH (nolock)  left outer JOIN                                                      
   dbo.TBL_LR_CHARGES with (nolock) ON                                                        
   dbo.TBL_LR_HEAD.row_id =                                                        
 dbo.TBL_LR_CHARGES.lr_chrg_item2lr_head     left outer JOIN           
   TBL_APP_LIST_ELM AL  with (nolock)  ON                                                  
   AL.row_id = TBL_LR_CHARGES.lr_chrg_bp2app_elm                             
   WHERE  ((ISNULL(dbo.TBL_LR_CHARGES.lr_chrg_challan2challen, 0) = 0))        
   and TBL_LR_CHARGES.amount <> 0                                                                 
   and   isnull(AL.elm_ref,'BOOKING_BP') ='BOOKING_BP'                                               
            group by dbo.TBL_LR_HEAD.row_id                                               
 union all                                              
   SELECT   dbo.TBL_LR_HEAD.row_id                                              
   FROM   dbo.TBL_LR_HEAD     with (nolock)                                          
   where  lr_payment_type2app_elm in ( 268435462) and                                              
   not exists     (select  lr_chrg_item2lr_head                                                
   from TBL_LR_CHARGES  INNER JOIN                                                  
   TBL_APP_LIST_ELM AL  with (nolock)  ON                                                  
   AL.row_id = TBL_LR_CHARGES.lr_chrg_bp2app_elm                                    
   where AL.elm_ref ='BOOKING_BP' and lr_chrg_item2lr_head                                    
   =dbo.TBL_LR_HEAD.row_id )                                             
   group by   dbo.TBL_LR_HEAD.row_id      
) as g  group by row_id      
      
       
 create table #tlrbilling (lrrowid int primary key,lr_frm2branch int,      
 lr_consr int, lr_consE int,lr_to2branch int,lr_tocity int,lr_del_area2area int)      
 insert into #tlrbilling      
  select  lrh.row_id ,lr_frm2branch, lr_cor2bc_cust, lr_con2bc_cust,lr_to2branch       
    ,lr_tocity,lr_del_area2area  from tbl_lr_head lrh      
    --inner join #branch b on b.branch_row_id  = lrh.lr_frm2branch      
    --inner join #gcpendbilling pend on pend.lrrowid = lrh.row_id      
    --INNER JOIN TBL_APP_LIST_ELM PAY ON PAY.row_id = lr_payment_type2app_elm      
    --WHERE    LRH.creation_dt >'2016-01-30 00:00:00.0000000'          
    --AND (CONVERT(DATE , LRH.creation_dt) BETWEEN @FromDate AND @ToDate)                                                     
    --and (@PayType = '0' OR exists (select [val] from [fn_String_To_Table](@PayType,',',1) where [val] = PAY.elm_ref))                                                                                
    --and (@billing_party = '0' OR exists (select [val] from [fn_String_To_Table](@billing_party,',',1) where [val] =lrh.lr_billingparty2bc_cust ))   
 /* OLD FIXED FILTERS COMMENTED */  
/*  
inner join #branch b on b.branch_row_id  = lrh.lr_frm2branch      
*/  
  
inner join #gcpendbilling pend   
    on pend.lrrowid = lrh.row_id      
  
INNER JOIN TBL_APP_LIST_ELM PAY   
    ON PAY.row_id = lr_payment_type2app_elm      
  
WHERE      
    LRH.creation_dt > '2016-01-30 00:00:00.0000000'          
  
    AND (CONVERT(DATE , LRH.creation_dt)   
         BETWEEN @FromDate AND @ToDate)                                                     
  
    /* OPTIONAL BRANCH FILTER */  
    AND  
    (  
        ISNULL(@tobranch,'') = ''  
        OR EXISTS  
        (  
            SELECT 1  
            FROM #branch b  
            WHERE b.branch_row_id = lrh.lr_frm2branch  
        )  
    )  
  
    /* OPTIONAL PAYMENT TYPE FILTER */  
    AND  
    (  
        ISNULL(@PayType,'') = ''  
        OR @PayType = '0'  
        OR EXISTS  
        (  
            SELECT 1  
            FROM [fn_String_To_Table](@PayType,',',1)  
            WHERE [val] = PAY.elm_ref  
        )  
    )  
  
    /* OPTIONAL BILLING PARTY FILTER */  
    AND  
    (  
        ISNULL(@billing_party,'') = ''  
        OR @billing_party = '0'  
        OR EXISTS  
        (  
            SELECT 1  
            FROM [fn_String_To_Table](@billing_party,',',1)  
            WHERE [val] = lrh.lr_billingparty2bc_cust  
        )  
    )  
          
                                  
--     --billingparty                                  
  create table #gcpendBill (lrrowid int,creation_dt datetime ,lr_id nvarchar(20),       
  invoice_no nvarchar(100),      
  invoice_value nvarchar(100), grand_total float, Qty float,      
  [weight] float, amount float , FromBranch nvarchar(100),        
   consignor nvarchar(200),      
  ToBranch nvarchar(100),  consignee nvarchar(200), city_name nvarchar(100),      
  item_name nvarchar(100), pkg_typ nvarchar(100),  title nvarchar(100),       
  del_at nvarchar(100),      
  district_name nvarchar(100), rate float ,ch_wt float)      
      
 insert into  #gcpendBill       
 (lrrowid,creation_dt,lr_id,invoice_no,invoice_value,grand_total,Qty,[weight],amount,title)      
 select lrrowid,lr.creation_dt,lr_id,invoice_no,invoice_value,grand_total,      
 lr_total_qty as qty,lr_total_weight,isnull(a.amount,0) amount, b.title      
 from #tlrbilling l  inner join tbl_lr_head lr   on  lr.row_id = l.lrrowid      
 inner join TBL_LR_CHARGES AS A WITH (nolock) on lr.row_id=A.lr_chrg_item2lr_head        
left outer join TBL_CHRG_HEAD AS B WITH (nolock) ON A.lr_chrg_hd2chrg_hd = B.row_id         
        
  update  d  set consignor = conr.cust_name,      
    consignee = conE.cust_name,      
 FromBranch =b.branch_name , ToBranch = t.branch_name      
  from #gcpendBill d   WITH (NOLOCK)       
  inner join #tlrbilling lrr on lrr.lrrowid = d.lrrowid      
  left outer join tbl_bus_cust conE on conE.row_id= lrr.lr_consE       
   left outer join tbl_bus_cust conr on conr.row_id= lrr.lr_consr        
  inner join tbl_branch b  WITH (NOLOCK)  on b.row_id = lrr.lr_frm2branch      
   inner join tbl_branch t  WITH (NOLOCK)  on t.row_id = lrr.lr_to2branch      
      
    update  lrh  set  lrh.city_name = tc.city_name,pkg_typ=pkg.name,       
  del_at= tbl_area.name,district_name= dst.district_name,rate = lr_det.rate,      
  ch_wt= ch_wt.ch_wt,item_name= tale.name      
  from #gcpendBill lrh   WITH (NOLOCK)         
  inner join #tlrbilling lrr   WITH (NOLOCK)  on lrr.lrrowid = lrh.lrrowid      
   INNER JOIN TBL_LR_DETAILS TLA   WITH (NOLOCK) on TLA.lr_details2lr_head=LRH.lrrowid                     
left outer join TBL_APP_LIST_ELM TALE  WITH (NOLOCK) ON  TLA.lr_items2app_elm=TALE.row_id                     
left outer join TBL_APP_LIST_ELM pkg  WITH (NOLOCK) ON  TLA.lr_pkg_type2app_elm=pkg.row_id                     
                 
left outer join TBL_DISTRICT as dst  WITH (NOLOCK) on dst.row_id=lrr.lr_tocity                                              
left outer join TBL_AREA   WITH (NOLOCK) on TBL_AREA.row_id=lrr.lr_del_area2area                  
left outer join TBL_CITY As TC WITH (NOLOCK) ON TBL_AREA.area_belongs2city=TC.row_id                                           
left outer join  (select MIN(item_rate) as rate,lr_details2lr_head,invoice_amt from tbl_lr_details WITH (NOLOCK)       
inner join #tlrbilling tlr1   WITH (NOLOCK) on tlr1.lrrowid=  lr_details2lr_head group by lr_details2lr_head ,invoice_amt) as lr_det                                              
on lr_det.lr_details2lr_head=lrr.lrrowid                                        
                                    
left outer join  (select sum(item_charged_wt) as ch_wt,lr_details2lr_head       
from tbl_lr_details WITH (NOLOCK)                       
inner join #tlrbilling tlr on tlr.lrrowid=  lr_details2lr_head                      
 group by lr_details2lr_head ,invoice_amt) as ch_wt                                              
on ch_wt.lr_details2lr_head=lrh.lrrowid                                        
                   
      
select lrrowid  ,creation_dt   ,lr_id  ,       
  invoice_no  ,      
  invoice_value  , grand_total  , Qty  ,      
  [weight]  , amount   , FromBranch  ,        
   consignor  ,      
  ToBranch  ,  consignee  , city_name  ,      
  item_name  , pkg_typ  ,  title ,       
  del_at  ,      
  district_name  , rate   ,ch_wt   from #gcpendBill       
      
--select SUM(amount) as GrandTotal , lr_chrg_item2lr_head                                 
--from TBL_LR_CHARGES with (nolock)                              
--where lr_chrg_bp2app_elm =268435565                    
--group by                                 
--lr_chrg_item2lr_head       
      
--      begin                        
                                                          
--SELECT      LRH.creation_dt , LRH.lr_id                                                            
--,LRH.invoice_no,LRH.invoice_value,BRFR.branch_name AS FromBranch,CONR.cust_name  as consignor,                    
--BRTO.branch_name AS ToBranch,cone.cust_name as consignee,              
-- TC.city_name                  
--,TALE.name as item_name  ,   pkg.name as pkg_typ                   
--, LRH.grand_total--,GTOT.GrandTotal AS GC_TOTAL                                                                             
--,LRH.lr_total_qty AS Qty ,LRH.lr_total_weight AS weight,            
-- isnull(A.amount,0) as amount,isnull(B.title,'')as title,          
-- TBL_AREA.name as del_at ,dst.district_name  ,TLA.item_rate as rate --,  TBL_AREA.name as area_name --,lr_det.invoice_amt                   
--,ch_wt.ch_wt FROM   TBL_LR_HEAD AS LRH WITH (NOLOCK)        
--INNER JOIN #tlrbilling tlr on tlr.lrrowid = lrh.row_id                        
--left outer join  TBL_BUS_CUST AS CONR  WITH (NOLOCK) ON LRH.lr_cor2bc_cust = CONR.row_id               
--inner join TBL_LR_CHARGES AS A WITH (nolock) on LRH.row_id=A.lr_chrg_item2lr_head          
--left outer join TBL_CHRG_HEAD AS B WITH (nolock) ON A.lr_chrg_hd2chrg_hd = B.row_id         
--left outer join TBL_BUS_CUST AS cone  WITH (NOLOCK) ON LRH.lr_con2bc_cust = cone.row_id       
--INNER JOIN TBL_BRANCH AS BRTO  WITH (NOLOCK) ON LRH.lr_to2branch = BRTO.row_id      
--INNER JOIN TBL_LR_DETAILS TLA on TLA.lr_details2lr_head=LRH.row_id                     
--left outer join TBL_APP_LIST_ELM TALE  WITH (NOLOCK) ON  TLA.lr_items2app_elm=TALE.row_id                     
--left outer join TBL_APP_LIST_ELM pkg  WITH (NOLOCK) ON  TLA.lr_pkg_type2app_elm=pkg.row_id                     
--left outer join TBL_BRANCH AS BRFR  WITH (NOLOCK) ON BRFR.row_id = LRH.lr_frm2branch                  
--left outer join TBL_DISTRICT as dst  WITH (NOLOCK) on dst.row_id=lrh.lr_tocity                                              
--left outer join TBL_AREA   WITH (NOLOCK) on TBL_AREA.row_id=lrh.lr_del_area2area                  
--left outer join TBL_CITY As TC WITH (NOLOCK) ON TBL_AREA.area_belongs2city=TC.row_id                                           
--left outer join  (select MIN(item_rate) as rate,lr_details2lr_head,invoice_amt from tbl_lr_details WITH (NOLOCK)       
--inner join #tlrbilling tlr1 on tlr1.lrrowid=  lr_details2lr_head group by lr_details2lr_head ,invoice_amt) as lr_det                                              
--on lr_det.lr_details2lr_head=lrh.row_id                                        
                                    
--left outer join  (select sum(item_charged_wt) as ch_wt,lr_details2lr_head       
--from tbl_lr_details WITH (NOLOCK)                       
--inner join #tlrbilling tlr on tlr.lrrowid=  lr_details2lr_head                      
-- group by lr_details2lr_head ,invoice_amt) as ch_wt                                              
--on ch_wt.lr_details2lr_head=lrh.row_id                                        
                                            
--left outer join   TBL_APP_LIST_ELM APL  WITH (NOLOCK) ON LRH.lr_payment_type2app_elm = APL.row_id                                                                             
--  INNER JOIN View_nonbilled_LRS v ON V.row_id = LRH.row_id                                               
                                                     
--  --LEFT OUTER JOIN #tlc_getbooking getbooking  --getbookingLR_amount                                                        
-- -- on     getbooking.lr_chrg_item2lr_head= LRH.ROW_ID                       
--   LEFT OUTER JOIN View_GCGrandTotal_New GTOT WITH (NOLOCK) ON  GTOT.lr_chrg_item2lr_head=LRH.ROW_ID                                                                      
--    left outer join tbl_bus_cust bcust on bcust.row_id = lr_billingparty2bc_cust                                                              
--     --where lr_id in ('25F0601706')                 
--  group by                     
--      bcust.cust_Name ,   LRH.creation_dt , LRH.lr_id  ,A.amount,B.title                                                                     
--,LRH.invoice_no,LRH.invoice_value,BRFR.branch_name , CONR.cust_name ,                    
--BRTO.branch_name ,cone.cust_name               
--, TC.city_name                  
--,TALE.name   ,   pkg.name                   
--, LRH.grand_total             
--,LRH.lr_total_qty  ,LRH.lr_total_weight,          
---- , tlc.Freight                   
----,tlc.del_chrg   ,tlc.DDR,tlc.FOV,tlc.fuel_chrg                    
----,tlc.ODA,tlc.PUC,tlc.PCKg,tlc.Hamali                                                                 
----, tlc.BLC            
           
--TBL_AREA.name  ,LRH.row_id                                                     
--,dst.district_name  ,TLA.item_rate                  
--,ch_wt.ch_wt                                                                                       
                                                         
 --end                               
 select @endproc = getdate()                                                                                  
                                                                              
          
drop table #gcpendBill      
drop table #branch       
drop table #tlrbilling      
drop table #gcpendbilling                                     
 SET NOCOUNT OFF;                                                                                                    
END                                                                                             
                                                                              
 select @time = DATEDIFF(second, @startproc, @endproc)                                                                                              
 Insert into storeprocedure_time values(@Sp_Name,@startproc,@endproc,@todaydate,@time) 