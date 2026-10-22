--select * from tbl_branch where row_id = 268436347      
     if exists(select 1 from sys.objects where lower(name) = 'lgt_rpt_pendingDrsForSettlement' and type = 'P')
begin
   drop procedure lgt_rpt_pendingDrsForSettlement
end

go  
-- lgt_rpt_pendingDrsForSettlement ''
CREATE procedure lgt_rpt_pendingDrsForSettlement  -- '268436186'          
@sFromBranches  nvarchar (max)                     
as         
--declare @sFromBranches VARCHAR(MAX) ='268436347,268436370'      
                            
begin         
                  
 DECLARE @Branch VARCHAR(MAX)                            
 SET @Branch= @sFromBranches        
       
 --CREATE TABLE #branch (  branch_row_id INT PRIMARY KEY  );      
 --INSERT INTO #branch SELECT       
 --CAST([val] AS INT) FROM dbo.fn_String_To_Table(@Branch, ',', 1);      
    CREATE TABLE #branch  
(  
    branch_row_id INT PRIMARY KEY  
);  
  
IF(ISNULL(@Branch, '') <> '')  
BEGIN  
    INSERT INTO #branch  
    SELECT CAST([val] AS INT)  
    FROM dbo.fn_String_To_Table(@Branch, ',', 1);  
END  
ELSE  
BEGIN  
    INSERT INTO #branch  
    SELECT row_id  
    FROM tbl_branch;  
END  
  
CREATE TABLE #pendingDRS_forSettlement_rowid        
    (  row_id int primary key,ts_from2branch int,ts_create2user int,countlr int)      
        
insert into #pendingDRS_forSettlement_rowid select       
 th.row_id,ts_from2branch,ts_create2user,countlr from tbl_Temposheet_head th      
  inner join  TBL_APP_LIST_ELM as listelm on th.ts_status2app_elm =listelm.row_id         
  inner join #branch b on b.branch_row_id = ts_from2branch      
  inner join (select count(ts_det2lr_head)  as countlr , td.ts_det2ts_head       
  from tbl_TemposheeT_det td group by ts_det2ts_head) as td on td.ts_det2ts_head       
  = th.row_id      
--where listelm .name = 'CREATED'      
where CAST(listelm.name AS VARCHAR(MAX)) = 'CREATED'
      
create index idxpenddrs on #pendingDRS_forSettlement_rowid(row_id)      
      
create table #ts_purchasecharges ( FREIGHT float,ADVANCE float,BALANCE float,ts_purchase_chrg2ts_head int primary key)      
         
insert into #ts_purchasecharges      
select isnull(sum(FREIGHT),'') as FREIGHT, sum(ADVANCE) ADVANCE,sum(BALANCE) BALANCE      
,ts_purchase_chrg2ts_head      
from ( SELECT        
case when  CHRG.chrg_code ='@FRT' then amount else 0 end AS FREIGHT,      
case when  CHRG.chrg_code ='@ADV' then amount else  0 end AS ADVANCE,       
case when  CHRG.chrg_code ='@BAL' then amount else  0 end AS   BALANCE      
,ts_purchase_chrg2ts_head         
 FROM  TBL_TS_PURCHASE_CHARGES with (nolock)       
  INNER JOIN TBL_CHRG_HEAD CHRG  with (nolock) ON CHRG.row_id=TBL_TS_PURCHASE_CHARGES.ts_purchase_chrg2chrg_head       
  inner join #pendingDRS_forSettlement_rowid  p on p.row_id = ts_purchase_chrg2ts_head) as ss      
  group by ts_purchase_chrg2ts_head      
      
      
create table #ts_LRcharges (tsrowid int primary key, lramount float )       
       
insert into  #ts_LRcharges       
 select   ts_det2ts_head,
 isnull(sum(amount),'') as lrcamt from tbl_lr_Charges lrc,      
  tbl_temposheet_det td, #pendingDRS_forSettlement_rowid th ,      
  dbo.TBL_CHALLEN_HEAD_sales  WITH (NOLOCK)          
  where lrc.lr_chrg_challan2challen =    dbo.TBL_CHALLEN_HEAD_sales.row_id  and      
  th.row_id = td.ts_det2ts_head and lrc.lr_chrg_item2lr_head = td.ts_det2lr_head      
  --and chal_note= 'Cash Bill Create from Temposheet'  
  and CAST(chal_note AS VARCHAR(MAX)) = 'Cash Bill Create from Temposheet'
 group by ts_det2ts_head       
      
CREATE TABLE #pendingDRS_forSettlement         
    (row_id int primary key, totallrcount int  ,temposheet_no varchar(30),      
 createdatetime datetime,drivername varchar(200),branch_row_id int,branch_name varchar(200),      
  login_id varchar(100),FREIGHT float,ADVANCE float,BALANCE float,lrchargesamt float)      
      
      
insert into #pendingDRS_forSettlement       
(row_id, temposheet_no,createdatetime,drivername,totallrcount)      
select  th.row_id , th.temposheet_no,      
CONVERT(VARCHAR(10),  th.createdatetime ,110) as createdatetime                               
,th.drivername , p.countlr  from TBL_TEMPOSHEET_HEAD as th   WITH (NOLOCK)       
inner join #pendingDRS_forSettlement_rowid p   WITH (NOLOCK)       
  on p.row_id = th.row_id      
      
      
  update  d  set branch_row_id = b.row_id,      
 branch_name =b.branch_name       
  from #pendingDRS_forSettlement d   WITH (NOLOCK)       
  inner join #pendingDRS_forSettlement_rowid ts   WITH (NOLOCK)  on ts.row_id = d.row_id      
  inner join tbl_branch b  WITH (NOLOCK)  on b.row_id = ts.ts_from2branch      
      
  update d  set login_id = u.login_id  from #pendingDRS_forSettlement  d   WITH (NOLOCK)       
  inner join #pendingDRS_forSettlement_rowid ts   WITH (NOLOCK) on ts.row_id = d.row_id      
  inner join TBL_USER u   WITH (NOLOCK) on u.row_id = ts.ts_create2user      
      
      
update d  set FREIGHT = pur.FREIGHT  ,  ADVANCE = pur.ADVANCE , BALANCE = pur.BALANCE       
  from #pendingDRS_forSettlement  d   WITH (NOLOCK)       
  inner join #pendingDRS_forSettlement_rowid ts   WITH (NOLOCK) on ts.row_id = d.row_id      
  inner join #ts_purchasecharges pur         
  WITH (NOLOCK) on pur.ts_purchase_chrg2ts_head = ts.row_id       
      
         
update d  set  d.lrchargesamt = lrc.lramount from #pendingDRS_forSettlement  d WITH (NOLOCK)       
  inner join #pendingDRS_forSettlement_rowid ts  WITH (NOLOCK) on ts.row_id = d.row_id      
  inner join #ts_LRcharges lrc   WITH (NOLOCK) on lrc.tsrowid = ts.row_id       
       
      
                        
select   totallrcount,

th.row_id , temposheet_no,      
CONVERT(VARCHAR(10), 
th.createdatetime ,110) as createdatetime                               
,isnull(th.drivername,'') as drivername,  
isnull(branch_row_id,'')as branch_row_id, 
isnull(branch_name,'')as branch_name, 
isnull(login_id,'')as login_id     
,  isnull( FREIGHT , '' ) as FREIGHT
,  isnull(ADVANCE ,'') as ADVANCE
,  isnull( BALANCE , '') asBALANCE
, isnull(th.lrchargesamt ,'') as  lrchargesamt   
from #pendingDRS_forSettlement th      
      
 drop table #ts_purchasecharges      
drop table #ts_LRcharges       
drop table #pendingDRS_forSettlement_rowid      
drop table #branch      
drop table #pendingDRS_forSettlement      
end 