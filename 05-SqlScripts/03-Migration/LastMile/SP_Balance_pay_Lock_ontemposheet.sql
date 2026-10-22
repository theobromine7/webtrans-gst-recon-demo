  
--select * from TBL_APP_CONFIG_VAR where var_name='TS_SET_BALANCELRLOCK'
if exists(select 1 from sys.objects where lower(name) = 'SP_Balance_pay_Lock_ontemposheet' and type = 'P')
begin
   drop procedure SP_Balance_pay_Lock_ontemposheet;
end

go
  -- SP_Balance_pay_Lock_ontemposheet 'WALK IN'
  -- SP_Balance_pay_Lock_ontemposheet '007'           
  --SELECT * FROM TBL_APP_LIST_ELM WHERE ROW_ID=268435463         
  --select * from tbl_branch where branch_name like 'chakan'  
Create PROCEDURE [dbo].[SP_Balance_pay_Lock_ontemposheet]                             
@cust_nm varchar(max) 
,@LoginBranch varchar(200) =''
as                            
Begin                                               
                               
  declare @custnm as table (custname varchar(300))                          
DECLARE @isApplycndtn INT=0,@UncheckBranch int;                        
SELECT @isApplycndtn = ISNULL(def_value, 0)                        
FROM TBL_APP_CONFIG_VAR                        
WHERE var_name = 'TS_SET_BALANCELRLOCK';  
set @LoginBranch=cast(@LoginBranch as int);
select @UncheckBranch=row_id from TBL_BRANCH where branch_name ='pune city'
--select @isApplycndtn  
if(@LoginBranch=@UncheckBranch and isnull(@isApplycndtn,0)=1)
begin
set @isApplycndtn=0;
end

  insert into @custnm select  DISTINCT  val from fn_String_To_Table(@cust_nm,',',1)                               
                              
--select  b.cust_name,b.row_id 'cust_rowid'   from TBL_settlement_detail sd                                             
-- inner join tbl_lr_head l   with (nolock) on l.row_id = sd.lr2lr_head                              
-- left join TBL_BUS_CUST b   with (nolock) on b.row_id = l.lr_billingparty2bc_cust                              
--inner join @custnm custnm on custnm.custname = b.cust_name                              
--LEFT OUTER JOIN  tbl_impacted_docs id with (nolock) on                       
--l.row_id = id.foc_row_id and id.foc_obj_id=20                             
--where          
                    
                     
-- l.lr_payment_type2app_elm=268435463                        
-- and   not exists (                            
--select  lr2lr_head  from TBL_settlement_detail cashset where cashset.lr2lr_head =                             
--sd.lr2lr_head                       
                    
--and    isnull(payment_status2app_elm,0) <>                            
--268435634                    
                    
                  
--)                   
                  
--and   not exists (                            
--select  chal_for2challr_head  from tbl_challen_details_sales csd with (nolock)  inner join                   
--tbl_challen_head_sales chs with (nolock) on chs.row_id =  csd.chal_for2chal_head                  
                  
                  
-- where csd.chal_for2challr_head = sd.lr2lr_head  and chs._f_obj_id =1001                  
                    
--and    isnull(receiptmode2AppElm,0) <>268435634                    
                    
--)                       
                  
                            
--and l.lr_payment_type2app_elm=268435463  --and ch.cntr_party2bus_cust is null                                      
--and isnull(b.is_logistics,0)=0   and  impacteddoc2case is  null                         
--and @isApplycndtn =1                
--and isnull(IsNonGST,0)=0                       
--and b.cust_name in (( select val from fn_String_To_Table(@cust_nm,',',1)))                                 
--and convert(date,l.creation_dt) > '2026-04-01'                                                
----and  ts_set_no='2100500020046'                                              
--group by  b.cust_name,b.row_id                             
                            
--HAVING COUNT(lr_id) > 2             
  
 IF OBJECT_ID ('TEMPDB..#ArrivalDateLock') is not null                                                
drop table #ArrivalDateLock                    
                  
SELECT                                     
  LRrowID,  ArrivalDate    ,                    
  MaxRow    into #ArrivalDateLock  FROM                                       
( select  GDMDT.lr_dispatched2lr_head as LRrowID,          
HD.create_dt as ArrivalDate,        
ROW_NUMBER() OVER (PARTITION BY GDMDT.lr_dispatched2lr_head ORDER BY HD.row_id DESC) AS MaxRow                                      
from TBL_LAR_HEAD HD  with (nolock)     INNER JOIN TBL_LAR_DETAILS DT     with (nolock)   
ON HD.row_id = DT.lar_details2lar_head                               
INNER JOIN TBL_GDM_HEAD GDMHD       with (nolock)                                                     
ON GDMHD.row_id = dt.lar_details2gdm_head INNER JOIN TBL_GDM_DETAILS GDMDT           with (nolock)                                                  
ON GDMHD.row_id =GDMDT.gdm_det2gdm_head and GDMDT.row_id = DT.lar_details2gdm_details           
inner join tbl_lr_head Lh with (nolock) on Lh.row_id = GDMDT.lr_dispatched2lr_head  --and lh.lr_to2branch = HD.lar_created2branch         
INNER JOIN TBL_VEH_DISTANCE_MST Tat With (nolock) on tat.from_distance2branch = lh.lr_frm2branch  and tat.to_distance2branch = lh.lr_to2branch        
 inner  JOIN TBL_BUS_CUST b WITH (NOLOCK)   ON b.row_id = lh.lr_billingparty2bc_cust                              
INNER JOIN @custnm custnm     ON custnm.custname = b.cust_name  ) as DeliveryReach                                       
WHERE DeliveryReach.MaxRow =1     and ArrivalDate >='08/01/2026'    
   
  
  
   SELECT  b.cust_name,     STRING_AGG(CAST(l.lr_id AS VARCHAR), ', ') AS cust_rowid          
FROM       
tbl_settlement_head sh with (nolock)  inner join       
TBL_settlement_detail sd  on sh.row_id = sd.set_for2st_head                     
INNER JOIN tbl_lr_head l WITH (NOLOCK)           
    ON l.row_id = sd.lr2lr_head             
 inner join #ArrivalDateLock Ar with (nolock) on Ar.LRrowID = l.row_id   
LEFT JOIN TBL_BUS_CUST b WITH (NOLOCK)           
    ON b.row_id = l.lr_billingparty2bc_cust                              
INNER JOIN @custnm custnm           
    ON custnm.custname = b.cust_name                              
          
LEFT JOIN tbl_impacted_docs id WITH (NOLOCK)           
    ON l.row_id = id.foc_row_id           
    AND id.foc_obj_id = 20                             
          
WHERE l.lr_payment_type2app_elm = 268435463        
  and set_createdby2branch  NOT IN (268436349   )  
--and set_createdby2branch <> 268436358  
--and L.lr_current_br2site  = 268436358  
   --  AND  set_createdby2branch   NOT IN( 268436349,268436336,268436338,268436339,268436384,268436473,268436521)   
  AND NOT EXISTS (          
        SELECT 1           
        FROM TBL_settlement_detail cashset           
        WHERE cashset.lr2lr_head = sd.lr2lr_head                       
          AND ISNULL(payment_status2app_elm,0) <> 268435634          
    )                   
  AND NOT EXISTS (          
        SELECT 1            
        FROM tbl_challen_details_sales csd WITH (NOLOCK)            
        INNER JOIN tbl_challen_head_sales chs WITH (NOLOCK)           
            ON chs.row_id = csd.chal_for2chal_head                  
        WHERE csd.chal_for2challr_head = sd.lr2lr_head            
          AND chs._f_obj_id = 1001                  
          AND ISNULL(receiptmode2AppElm,0) <> 268435634                    
    )  AND ISNULL(b.is_logistics,0) = 0             
  AND impacteddoc2case IS NULL                         
  AND @isApplycndtn = 1                
  --AND ISNULL(IsNonGST,0) = 0                       
  AND b.cust_name IN (SELECT val FROM fn_String_To_Table(@cust_nm, ',', 1))                                 
  --AND CONVERT(date, l.creation_dt) > '2025-04-01'          
  AND L.lr_current_br2site    NOT IN (268436349   ) --PUNE CITY BRANCH SHOULD NOT CHECK FOR THIS VALIDATION... TEMPRORY ADDED BY VINAYAK.. ON URGENT REQUIEMENT FROM CTS MAHESH SIR.... THIS IS FOR ONLY 1 WEEK...        
--   AND  L.lr_current_br2site   NOT IN( 268436349,268436336,268436338,268436339,268436384,268436473,268436521)   
 --and  L.lr_current_br2site   <> 268436349  
GROUP BY           
    b.cust_name,          
    b.row_id          
          
HAVING COUNT(l.lr_id) > 2;                                        
end 