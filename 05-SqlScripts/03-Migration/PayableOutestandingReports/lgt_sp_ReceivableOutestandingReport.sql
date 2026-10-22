if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_ReceivableOutestandingReport' and type = 'P')
begin
   drop procedure lgt_sp_ReceivableOutestandingReport;
end

go

--lgt_sp_ReceivableOutestandingReport '06/21/2023','06/21/2024', '06/21/2024',100000187 
create  PROCEDURE lgt_sp_ReceivableOutestandingReport                                                                                                                                      
 
  @FromDate datetime,            
  @ToDate datetime ,                      
  @To_Date datetime ,
  @LedgerRowId int = NULL 
                                                                                                                                  
 AS                                                                                                                                          
 BEGIN        
   

 -- SET NOCOUNT ON added to prevent extra result sets from                                                                                                                                          
 -- interfering with SELECT statements.                                                                                                                                          
 declare @startproc datetime                                                                                                                                      
 declare @endproc datetime                                                                                                                                      
 declare @time integer                                                                                                                                      
 declare @todaydate datetime 
 
 DECLARE @groupid VARCHAR(MAX);  
 SET @groupid = 268435493; 
 
 declare @Out_Type VARCHAR(MAX);   
 SET @Out_Type = 1;  
 set @todaydate = GETDATE()                                                                                                                                      
 declare @Sp_Name Varchar(60)                                                                                                                                      
 SET @Sp_Name = 'Outstanding Againg Report "sp_OutstandingAging"'                                                                                                                                        
 SET NOCOUNT ON;                                                                                                                                 
 select @startproc = getdate()                                                                              
                                                                          
 --SET DATEFORMAT YMD;    
                                                                         
 DECLARE @tempalldata as table(                                                                          
 referenceid varchar(500),                                                                          
 newRefBranch varchar(500),                                                                          
 NewRefLid int,                                                                          
 vch_date date,                                                                          
 rownumber int,                                                                          
 ToStation varchar(500),                         
 reftype varchar(500) ,                                                      
 billsubno nvarchar(500),                                      
 billsub_date date,                                      
 billremarks    nvarchar(500)                                                            
 )                      
 INSERT INTO @tempalldata                               
 SELECT * FROM (                       
 select  referenceid,                         
                         
 Case  when dbo.TBL_VMASTER._f_obj_id = 122 then (select RecB.branch_name  from tbl_challen_head C with (nolock)  inner join                        
tbl_bus_cust Cust with (nolock) on cust.row_id = c.chal_for2bus_cust  inner join                        
tbl_branch RecB with (nolock) on Recb.row_id = cust.bc_recoverybranch2branch                        
where c.chal_sale_sub_type='CR'                         
and  c.row_id =TBL_VMASTER._f_row_id)                        
 else                         
                        
 dbo.TBL_BRANCH.branch_name end as newRefBranch,                                                                                                                                             
 dbo.TBL_LEDGERS.row_id as NewRefLid ,dbo.TBL_VMASTER.vch_date ,          
 --(Case  when _f_obj_id='46' then (select L.create_dt                                                                                                     
 -- from TBL_LHS_HEAD L,TBL_VMASTER V where L.row_id =V._f_row_id )                                                                           
 -- when _f_obj_id='122' then (select C.create_dt                                                                 
 -- from TBL_challen_HEAD C ,TBL_VMASTER V1 where C.row_id =V1._f_row_id )                                                                                             
 --  when _f_obj_id='364' then (select   A.bill_dt                                                                   
 -- from TBL_AUXILIARY_HEAD A,TBL_VMASTER V1 where A.row_id =V1._f_row_id )                                                                                                 
 --  else '' end) as vch_date,                                                                                                                                
 row_number() over (partition by dbo.TBL_LEDGERS.row_id,referenceid order by dbo.TBL_VMASTER.vch_date) rw ,                                                         
 (Case  when dbo.TBL_VMASTER._f_obj_id ='46' then (select top 1 TBL_BRANCH .branch_name                                                                                                     
  from TBL_LHS_HEAD inner join TBL_BRANCH on TBL_LHS_HEAD.lhs_final_br2branch=TBL_BRANCH.row_id where TBL_LHS_HEAD.row_id =TBL_VMASTER._f_row_id )                                                                           
  when dbo.TBL_VMASTER._f_obj_id='208' then (select top 1 TBL_BRANCH .branch_name                                                                 
  from TBL_TRANSFER_HEAD    inner join TBL_BRANCH on TBL_TRANSFER_HEAD.trans_from_1br2branch   =TBL_BRANCH.row_id where TBL_TRANSFER_HEAD.row_id =TBL_VMASTER._f_row_id )                                                                                     

   when dbo.TBL_VMASTER._f_obj_id='269' then (select top 1 TBL_BRANCH .branch_name                                                                       
  from TBL_TEMPOSHEET_HEAD   inner join TBL_BRANCH on TBL_TEMPOSHEET_HEAD.ts_from2branch  =TBL_BRANCH.row_id where TBL_TEMPOSHEET_HEAD.row_id =TBL_VMASTER._f_row_id )                                                                                         
    
   else '' end) as ToStation  ,elmref.name as reftype                                                       
   ,Case  when dbo.TBL_VMASTER._f_obj_id='122' then (select top 1 A.challen_id as billno from TBL_CHALLEN_HEAD A  Where A.row_id =TBL_VMASTER._f_row_id)                                                         
 END as bill_no                                       
                      
 ,Case  when dbo.TBL_VMASTER._f_obj_id in ('122','364') then ( select top 1 h.[date] as billsubdate from  dbo.TBL_BILL_SUBMISSION h with (nolock) inner join  TBL_BILL_SUBM_REMARKS d with (nolock)                                      
 on h.row_id=d.bill_sum_rem2bill_submission inner join tbl_challen_head a with (nolock) on a.row_id=d.bill_sum_rem2challen                  
 Where A.row_id =TBL_VMASTER._f_row_id and TBL_VMASTER._f_obj_id=122                
 union all                 
  select top 1 h.[date] as billsubdate from  dbo.TBL_BILL_SUBMISSION h with (nolock) inner join  TBL_BILL_SUBM_REMARKS d with (nolock)                                      
 on h.row_id=d.bill_sum_rem2bill_submission inner join tbl_challen_head a with (nolock) on a.row_id=d.bill_sum_rem2challen                 
  inner join TBL_AUXILIARY_HEAD axh with (nolock) on axh.auxi_no = a.challen_id                
  Where axh.row_id =TBL_VMASTER._f_row_id  and TBL_VMASTER._f_obj_id=364                
                 
 )                                                                
 END as billsubdate                                       
                                       
 ,Case  when dbo.TBL_VMASTER._f_obj_id in ('122','364')  then (select top 1 A.chal_note as billremarks from TBL_CHALLEN_HEAD A  Where A.row_id =TBL_VMASTER._f_row_id)                              
 END as billremarks           
 FROM         dbo.[TBL_REFERENCE ]                                             
 INNER JOIN TBL_APP_LIST_ELM elmref on elmref.row_id =[TBL_REFERENCE ].ref_type2app_elm                                                                         
 INNER JOIN                                                                                                    
 dbo.TBL_VOUCHER_DETAIL ON dbo.[TBL_REFERENCE ].ref_vch_no2voucherdetail = dbo.TBL_VOUCHER_DETAIL.row_id                                                                                                                              
 INNER JOIN  dbo.TBL_VMASTER  with (nolock) ON dbo.TBL_VOUCHER_DETAIL.voucherdetail2vmaster = dbo.TBL_VMASTER.row_id                                                                                                            
 INNER JOIN                                                                                            
 dbo.TBL_LEDGERS ON dbo.TBL_VOUCHER_DETAIL.voucherdetail2ledgers = dbo.TBL_LEDGERS.row_id INNER JOIN                                                                                                                                  dbo.TBL_MAINGROUP  with 
  
 (nolock) ON dbo.TBL_LEDGERS.ledgers2maingroup = dbo.TBL_MAINGROUP.row_id INNER JOIN                                                               
 dbo.TBL_BRANCH ON dbo.[TBL_REFERENCE ].ref_branch2branch = dbo.TBL_BRANCH.row_id                                                                                                                                             
 WHERE ref_type2app_elm in (268435682,268435683,268435684) AND                                                   
 EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@groupid,',',1) WHERE [val] = TBL_MAINGROUP.row_id)                                
 --and  (convert(date,TBL_VMASTER.vch_date)  between '2007-04-01'  and @ToDate)                             
AND (
            (@LedgerRowId IS NOT NULL AND dbo.TBL_LEDGERS.row_id = @LedgerRowId)
            OR (@LedgerRowId IS NULL AND CONVERT(DATE,TBL_VMASTER.vch_date) BETWEEN @FromDate AND @ToDate)
        )
                                                         
) temp WHERE temp.rw=1 and  (convert(date,temp.vch_date)  between '2007-04-01'  and @To_Date)                                                       
-- and EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@RecoveryBranch,',',1) WHERE [val] = temp.newRefBranch)                        
 --cast(getdate()as date)  )                                                                           
                                                                           
--select * from @tempalldata                                                                        
                
                                                                           
 DECLARE @tempmunsi as table(                                                                          
 referenceid varchar(50),                                                                
 amount float,                                                  
 seried varchar(max) , 
 led_subname varchar(max) ,                                              
 groupname varchar(max)                                       
                                                                    
 )                                                                      
  Insert into @tempmunsi                                                                           
select  r.referenceid ,  sum(vdouter.amount) ,v.series_id   ,tbl_ledgers.sub_name  ,TBL_MAINGROUP.groupname    
  
from [TBL_REFERENCE ] r inner join TBL_VOUCHER_DETAIL vd on vd.row_id =r.ref_vch_no2voucherdetail                                                                             
inner join TBL_VMASTER v on  v.row_id =vd.voucherdetail2vmaster                                                                          
inner join TBL_VOUCHER_DETAIL vdouter on vdouter.voucherdetail2vmaster=vd.voucherdetail2vmaster                                                                           
INNER JOIN dbo.tbl_ledgers  with (nolock) ON tbl_ledgers.row_id  = vd.voucherdetail2ledgers                                                            
INNER JOIN dbo.TBL_MAINGROUP  with (nolock) ON tbl_ledgers.ledgers2maingroup = dbo.TBL_MAINGROUP.row_id                                                                           
where r.ref_vch_no2voucherdetail =vd.row_id                                                                              
 AND vdouter.voucherdetail2ledgers   = (select chrg_income2ledger from TBL_CHRG_HEAD where chrg_code = '@MUN')                                                                          
 AND EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@groupid,',',1) WHERE [val] = TBL_MAINGROUP.row_id) 
 AND (
            (@LedgerRowId IS NOT NULL AND dbo.TBL_LEDGERS.row_id = @LedgerRowId)
            OR (@LedgerRowId IS NULL AND CONVERT(DATE,v.vch_date) BETWEEN @FromDate AND @ToDate)
        )
--and  (convert(date,TBL_VMASTER.vch_date)  between '2007-04-01')                                                                        
 group by r.referenceid  ,v.series_id   ,tbl_ledgers.sub_name  ,TBL_MAINGROUP.groupname                                                                                
                                                                           
   if @Out_Type=1                          
   BEGIN                                                                          
SELECT sub_name as 'Ledgers Name',tmp.referenceid AS 'Reference Id' ,sum ( Cramount) as Cramount,SUM(Dramount ) as Dramount,tmp.amount as'Balance'  ,NewRefDate FROM  (                                                                          
                                                               
 SELECT  distinct sum ( Cramount) as Cramount,SUM(Dramount ) as Dramount,tmp.referenceid , 
       CAST(ABS(SUM(Cramount) - SUM(Dramount)) AS VARCHAR(20)) +
    CASE 
        WHEN SUM(Cramount) - SUM(Dramount) < 0 THEN ' CR'
        ELSE 'DR'
    END amount ,sub_name  ,NewRefDate                                                                     
 FROM  (                                                                          
 SELECT  [TBL_REFERENCE ].ref_type2app_elm ,   dbo.[TBL_REFERENCE ].referenceid,
 ( Round(isnull(sum(case when TBL_APP_LIST_ELM_1.name ='Credit' then dbo.[TBL_REFERENCE ].amount - isnull(mun.amount,0)  else 0 end),0),2)
 -              
 Round(isnull(sum(case when TBL_APP_LIST_ELM_1.name ='Debit' then dbo.[TBL_REFERENCE ].amount else 0 end),0),2))  as  amount , dbo.TBL_VMASTER.vch_remarks ,
 
 Round(isnull(sum(case when TBL_APP_LIST_ELM_1.name ='Credit' then dbo.[TBL_REFERENCE ].amount-isnull(mun.amount,0)  else 0 end),0),2)   as Cramount,                                                                                                          
              
 Round(isnull(sum(case when TBL_APP_LIST_ELM_1.name ='Debit' then dbo.[TBL_REFERENCE ].amount else 0 end),0),2)  as Dramount ,                                                                                                                                
        
 dbo.TBL_LEDGERS.sub_name, dbo.TBL_MAINGROUP.groupname, --GETDATE() AS Serverdate,                            
@To_Date AS Serverdate,                                  
                                   
   tempa.newRefBranch  as newRefBranch ,                                              
 tempa.vch_date  AS NewRefDate,dbo.TBL_LEDGERS.row_id as Ledgerrowid                                                                                                                                                                            
    ,tempa.ToStation  as ToStation  ,tempa.reftype  , tempa.billsubno  ,                                      
     tempa.billsub_date ,                                      
 tempa.billremarks                                                                                            
                                                                          
 FROM         dbo.[TBL_REFERENCE ] with (nolock)  INNER JOIN                                                                                                                                                     
 dbo.TBL_VOUCHER_DETAIL  with (nolock) ON dbo.[TBL_REFERENCE ].ref_vch_no2voucherdetail = dbo.TBL_VOUCHER_DETAIL.row_id INNER JOIN                                                                           
 dbo.TBL_VMASTER  with (nolock) ON dbo.TBL_VOUCHER_DETAIL.voucherdetail2vmaster = dbo.TBL_VMASTER.row_id INNER JOIN                                                                                                                                
 dbo.TBL_LEDGERS  with (nolock) ON dbo.TBL_VOUCHER_DETAIL.voucherdetail2ledgers = dbo.TBL_LEDGERS.row_id INNER JOIN                                                                                       
 dbo.TBL_MAINGROUP  with (nolock) ON dbo.TBL_LEDGERS.ledgers2maingroup = dbo.TBL_MAINGROUP.row_id INNER JOIN                                                                           
 dbo.TBL_APP_LIST_ELM  with (nolock) ON dbo.[TBL_REFERENCE ].ref_type2app_elm = dbo.TBL_APP_LIST_ELM.row_id INNER JOIN                                                                                                                           
 dbo.TBL_APP_LIST_ELM AS TBL_APP_LIST_ELM_1  with (nolock) ON dbo.[TBL_REFERENCE ].amt_type2app_elm = TBL_APP_LIST_ELM_1.row_id INNER JOIN                                                                      
 dbo.TBL_BRANCH  with (nolock) ON dbo.[TBL_REFERENCE ].ref_branch2branch = dbo.TBL_BRANCH.row_id                                                                            
 LEFT OUTER JOIN @tempalldata tempa on tempa.referenceid = [TBL_REFERENCE ].referenceid                                                                           
 and tempa.NewRefLid = dbo.TBL_LEDGERS.row_id                                                                           
                                                                           
 LEFT OUTER JOIN @tempmunsi mun on mun.referenceid =[TBL_REFERENCE ].referenceid                                                  
 and mun.groupname= dbo.TBL_MAINGROUP.groupname                                                                                   
                                                                                      
WHERE  EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@groupid,',',1) WHERE [val] = TBL_MAINGROUP.row_id)
AND (
            (@LedgerRowId IS NOT NULL AND dbo.TBL_LEDGERS.row_id = @LedgerRowId)
            OR (@LedgerRowId IS NULL AND CONVERT(DATE,TBL_VMASTER.vch_date) BETWEEN @FromDate AND @ToDate)
        )

--and EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@RecoveryBranch,',',1) WHERE [val] = tempa.newRefBranch)                                                    
     and  (convert(date,TBL_VMASTER.vch_date)  between '2007-04-01'  and @To_Date)       
   group by  dbo.[TBL_REFERENCE ].referenceid,dbo.TBL_LEDGERS.sub_name, dbo.TBL_MAINGROUP.groupname, tempa.newRefBranch,  tempa.vch_date, tempa.ToStation,                              
                         
 dbo.TBL_LEDGERS.row_id    ,dbo.TBL_VMASTER._f_row_id,dbo.TBL_VMASTER._f_obj_id ,dbo.TBL_VMASTER.vch_remarks,[TBL_REFERENCE ].ref_type2app_elm  ,tempa.reftype , tempa.billsubno ,tempa.billsub_date ,                                      
 tempa.billremarks                                                            
 ) as tmp                                                                            
 --LEFT OUTER JOIN [TBL_REFERENCE ] Z ON Z.referenceid =tmp.referenceid                                                              
 --LEFT OUTER JOIN TBL_APP_LIST_ELM X ON X.row_id =tmp.ref_type2app_elm                                   
                                                                            
 GROUP BY                                                                          
 tmp.referenceid ,tmp.amount ,sub_name ,groupname,Serverdate, newRefBranch ,NewRefDate,Ledgerrowid,ToStation  ,reftype  ,billsubno ,billsub_date ,                                      
 billremarks                                                      
    ) as tmp    GROUP BY                                                                          
 tmp.referenceid ,tmp.amount ,sub_name ,NewRefDate                                                                             
 --HAVING abs(SUM(Cramount) - SUM(Dramount )) <> 0   --AND ref_type  <> 'AGAINSTREFERENCE'                                
  HAVING abs(round(SUM(Cramount),2) - round(SUM(Dramount ),2)) >= 1    --AND ref_type  <> 'AGAINSTREFERENCE'                                                                            
                                                                           
                                                                              
                                                                     
    select @endproc = getdate()                                    
 SET NOCOUNT OFF;                                                                            
                                                                           
 END                                                                          
 else                                                                          
                     
  BEGIN                                                                          
SELECT sum (Cramount) as Cramount,SUM(Dramount ) as Dramount,tmp.referenceid ,tmp.amount ,sub_name ,groupname,Serverdate, newRefBranch ,NewRefDate,Ledgerrowid,ToStation ,ref_type  ,billsubno,billsub_date ,                                      
 billremarks         FROM  (                                                                          
                                                    
 SELECT  distinct sum (Cramount) as Cramount,SUM(Dramount ) as Dramount,tmp.referenceid ,tmp.amount ,sub_name ,groupname,Serverdate, newRefBranch ,NewRefDate,Ledgerrowid,ToStation                                                                            
 ,reftype as ref_type  ,billsubno ,billsub_date ,                                      
 billremarks                                                                 
 FROM  (                                                                          
 SELECT  [TBL_REFERENCE ].ref_type2app_elm ,   dbo.[TBL_REFERENCE ].referenceid, 0 as  amount, dbo.TBL_VMASTER.vch_remarks ,                                                                                                                               
 isnull(sum(case when TBL_APP_LIST_ELM_1.name ='Credit' then dbo.[TBL_REFERENCE ].amount-isnull(mun.amount,0)  else 0 end),0)   as Cramount,                                
      
           
 isnull(sum(case when TBL_APP_LIST_ELM_1.name ='Debit' then dbo.[TBL_REFERENCE ].amount else 0 end),0)  as Dramount  ,                                                                    
 dbo.TBL_LEDGERS.sub_name, dbo.TBL_MAINGROUP.groupname, -- GETDATE() AS Serverdate,                                   
  @To_Date AS   Serverdate,                                  
                                   
  tempa.newRefBranch  as newRefBranch ,                                                                                                       
 tempa.vch_date  AS NewRefDate,dbo.TBL_LEDGERS.row_id as Ledgerrowid ,tempa.ToStation  as ToStation  ,tempa.reftype , tempa.billsubno                                                               
  ,tempa.billsub_date ,                                      
 tempa.billremarks                                                                                                                         
 FROM         dbo.[TBL_REFERENCE ] with (nolock)  INNER JOIN                                                                                                                                                      
 dbo.TBL_VOUCHER_DETAIL  with (nolock) ON dbo.[TBL_REFERENCE ].ref_vch_no2voucherdetail = dbo.TBL_VOUCHER_DETAIL.row_id INNER JOIN                                                                                         
 dbo.TBL_VMASTER  with (nolock) ON dbo.TBL_VOUCHER_DETAIL.voucherdetail2vmaster = dbo.TBL_VMASTER.row_id INNER JOIN                                                                                                                     
 dbo.TBL_LEDGERS  with (nolock) ON dbo.TBL_VOUCHER_DETAIL.voucherdetail2ledgers = dbo.TBL_LEDGERS.row_id INNER JOIN                                                                          
 dbo.TBL_MAINGROUP  with (nolock) ON dbo.TBL_LEDGERS.ledgers2maingroup = dbo.TBL_MAINGROUP.row_id INNER JOIN                                                                                                     
 dbo.TBL_APP_LIST_ELM  with (nolock) ON dbo.[TBL_REFERENCE ].ref_type2app_elm = dbo.TBL_APP_LIST_ELM.row_id INNER JOIN                                                                                                                           
 dbo.TBL_APP_LIST_ELM AS TBL_APP_LIST_ELM_1  with (nolock) ON dbo.[TBL_REFERENCE ].amt_type2app_elm = TBL_APP_LIST_ELM_1.row_id INNER JOIN                                                                                                                          
 dbo.TBL_BRANCH  with (nolock) ON dbo.[TBL_REFERENCE ].ref_branch2branch = dbo.TBL_BRANCH.row_id                                                                               
 INNER JOIN @tempalldata tempa on tempa.referenceid = [TBL_REFERENCE ].referenceid                                                          
 and tempa.NewRefLid = dbo.TBL_LEDGERS.row_id                                                                           
 LEFT OUTER JOIN @tempmunsi mun on mun.referenceid =[TBL_REFERENCE ].referenceid                                        
                     and mun.groupname= dbo.TBL_MAINGROUP.groupname   
	 

WHERE  EXISTS (SELECT [VAL] FROM dbo.[fn_String_To_Table](@groupid,',',1) WHERE [val] = TBL_MAINGROUP.row_id)                                                     
 and (
            (@LedgerRowId IS NOT NULL AND dbo.TBL_LEDGERS.row_id = @LedgerRowId)
             ) and   convert(date, dbo.TBL_VMASTER.vch_date)  between '2007-04-01'  and @To_Date     
   group by  dbo.[TBL_REFERENCE ].referenceid,dbo.TBL_LEDGERS.sub_name, dbo.TBL_MAINGROUP.groupname, tempa.newRefBranch,  tempa.vch_date, tempa.ToStation,                                                                                                    
   
   
 dbo.TBL_LEDGERS.row_id    ,dbo.TBL_VMASTER._f_row_id,dbo.TBL_VMASTER._f_obj_id ,dbo.TBL_VMASTER.vch_remarks,[TBL_REFERENCE ].ref_type2app_elm  ,tempa.reftype , tempa.billsubno  ,                                      
 tempa.billsub_date ,                                      
 tempa.billremarks                                                                          
 ) as tmp                                         
 --LEFT OUTER JOIN [TBL_REFERENCE ] Z ON Z.referenceid =tmp.referenceid                                                                            
 --LEFT OUTER JOIN TBL_APP_LIST_ELM X ON X.row_id =tmp.ref_type2app_elm                                                                              
                                                                            
 GROUP BY                                          
 tmp.referenceid ,tmp.amount ,sub_name ,groupname,Serverdate, newRefBranch ,NewRefDate,Ledgerrowid,ToStation  ,reftype   ,billsubno  ,billsub_date ,                                      
 billremarks                                                                                   
    ) as tmp                                                                            
     --WHERE ref_type  <> 'AGAINSTREFERENCE'                                                                            
      GROUP BY                                                                          
 tmp.referenceid ,tmp.amount ,sub_name ,groupname,Serverdate, newRefBranch ,NewRefDate,Ledgerrowid,ToStation  ,ref_type   ,billsubno   ,billsub_date ,                                      
 billremarks                                                                             
   HAVING abs(round(SUM(Cramount),2) - round(SUM(Dramount ),2)) >= 1                                                           
    select @endproc = getdate()                                                                                                                                     
 SET NOCOUNT OFF;             
                                                                           
 END                                                                          
                                                  
 END                                                                            
                                                                           
 select @time = DATEDIFF(second, @startproc, @endproc)                                                                
 Insert into storeprocedure_time values(@Sp_Name,@startproc,@endproc,@todaydate,@time) 