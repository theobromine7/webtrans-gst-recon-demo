if exists(select 1 from sys.objects where lower(name) = 'lgt_rpt_pendinggcFor_lcm' and type = 'P')
begin
   drop procedure lgt_rpt_pendinggcFor_lcm
end

go
--select lr_frm2branch,lr_colled_at2area,lr_payment_type2app_elm,* from tbl_lr_head      
-- lgt_rpt_pendinggcFor_lcm '','',''      
CREATE PROCEDURE lgt_rpt_pendinggcFor_lcm         
 --declare          
 @frombranch_row_id AS VARCHAR(MAX),-- =268436358,                                         
  @collarea_row_id VARCHAR(MAX),--=276260361  ,                                           
  @paytype_row_id VARCHAR(MAX)  --  =268435463                                      
 AS            
           
 BEGIN                                          
              
 SET NOCOUNT ON;                            
 DECLARE @Branch VARCHAR(MAX)                            
 SET @Branch= @frombranch_row_id                        
 DECLARE @paytype VARCHAR(MAX)                            
 SET @paytype= @paytype_row_id                        
 DECLARE @collarea VARCHAR(MAX)                            
 SET @collarea= @collarea_row_id                        
 DECLARE @Date DATETIME                          
 SET @Date = '2014-04-01T00:00:00'                         
 DECLARE @LocalColl VARCHAR(20)                              
 SET @LocalColl = 'Local Collection'                        
 DECLARE @CollPending VARCHAR(20)                              
 SET @CollPending = 'Collection Pending'                        
 DECLARE @Tobecollect VARCHAR(20)                              
 SET @Tobecollect = 'To be collect'                       
  
  DECLARE @Booking_Row_id int                              
 SET @Booking_Row_id = (select top 1 row_id from TBL_APP_LIST_ELM  where elm_ref='Booking' )

 declare @startproc datetime                    
 declare @endproc datetime                    
 declare @time integer                    
 declare @todaydate datetime                    
 set @todaydate = GETDATE()                    
 declare @Sp_Name Varchar(60)                    
 SET @Sp_Name = 'GC Pending For LCM "usp_pendinggclcm"'                    
              
          
 --select a.row_id,lr_coll_typ2coll_typ,          
 --lr_coll_status2app_elm , lr_con2bc_cust,lr_cor2bc_cust,lr_billingparty2bc_cust,          
 --lr_frm2branch,lr_to2branch,lr_created_at2branch,lr_del_area2area,lr_colled_at2area,lr_payment_type2app_elm          
 --from tbl_lr_head a With(nolock)          
 -- LEFT OUTER JOIN  dbo.TBL_APP_LIST_ELM AS C With(nolock) ON A.lr_coll_typ2coll_typ = C.row_id           
 --LEFT OUTER JOIN  dbo.TBL_APP_LIST_ELM AS M  With(nolock) ON A.lr_coll_status2app_elm = M.row_id           
 --WHERE   (C.name = @LocalColl) AND (M.name IN (@CollPending, @Tobecollect))                      
 --and Creation_dt>=@Date            
            
          
 select @startproc = getdate()                     
    CREATE TABLE #branch (  branch_row_id INT PRIMARY KEY  );          
 INSERT INTO #branch SELECT           
 CAST([val] AS INT) FROM dbo.fn_String_To_Table(@Branch, ',', 1);          
             
   cREATE TABLE #collarea (  area_row_id INT PRIMARY KEY  );          
 INSERT INTO #collarea SELECT           
 CAST([val] AS INT) FROM dbo.fn_String_To_Table(@collarea, ',', 1);          
           
 create table #gcpendrowid (lrrowid int primary key,          
 lr_coll_typ2coll_typ int,lr_coll_status2app_elm int,lr_del_typ2app_elm int          
 , lr_consE int, lr_consR int, lr_billingparty int,lr_frm2branch int,           
 lr_to2branch int,lr_created_at2branch int,lr_del_area2area int,lr_colled_at2area int,lr_payment_type2app_elm int)          
 insert into #gcpendrowid select a.row_id,lr_coll_typ2coll_typ,          
 lr_coll_status2app_elm ,lr_del_typ2app_elm,          
 lr_con2bc_cust,lr_cor2bc_cust,lr_billingparty2bc_cust,          
 lr_frm2branch,lr_to2branch,lr_created_at2branch,lr_del_area2area,lr_colled_at2area,lr_payment_type2app_elm          
 from tbl_lr_head a With(nolock)          
 --inner JOIN   #branch AS H With(nolock)  ON A.lr_frm2branch = H.branch_row_id          
 --inner join   #collarea areaa on areaa.area_row_id = lr_colled_at2area          
 LEFT OUTER JOIN  dbo.TBL_APP_LIST_ELM AS C With(nolock) ON A.lr_coll_typ2coll_typ = C.row_id           
 LEFT OUTER JOIN  dbo.TBL_APP_LIST_ELM AS M  With(nolock) ON A.lr_coll_status2app_elm = M.row_id 
 inner join tbl_app_list_elm elm with(nolock) on elm.row_id=a.lr_ops_status2app_elm
 inner join tbl_app_list_elm pay with(nolock) on pay.row_id=a.lr_payment_type2app_elm
 --WHERE   (C.name = @LocalColl) AND (M.name IN (@CollPending, @Tobecollect))                      
 --and Creation_dt>=@Date            
 --and (@paytype = '0' OR exists (SELECT [val] FROM [fn_String_To_Table](@paytype,',',1) where [val] = A.lr_payment_type2app_elm)     )        
 WHERE    elm.row_id=@Booking_Row_id
 and (C.name = @LocalColl)      AND (M.name IN (@CollPending, @Tobecollect))                       AND Creation_dt >= @Date              /* NEW OPTIONAL BRANCH FILTER */     AND     (         ISNULL(@frombranch_row_id,'') = '' or @frombranch_row_id = '-1'        OR EXISTS  
  
       (             SELECT 1             FROM #branch H             WHERE H.branch_row_id = A.lr_frm2branch         )     )      /* NEW OPTIONAL COLLECTION AREA FILTER */     AND     (         ISNULL(@collarea_row_id,'') = ''  or @collarea_row_id = '-1'       OR EXISTS         ( 
  
            SELECT 1             FROM #collarea CA             WHERE CA.area_row_id = A.lr_colled_at2area         )     )      /* OPTIONAL PAYMENT TYPE FILTER */     AND     (         ISNULL(@paytype,'') = '' OR @paytype = '-1'         OR @paytype = '0'         OR EXISTS   
  
      (      SELECT 1
FROM [fn_String_To_Table](@PayType,',','0')
WHERE LTRIM(RTRIM([val])) = LTRIM(RTRIM(CAST(PAY.elm_ref AS VARCHAR(100))))     )     );    
           
 create table #lcmdata (                                
 row_id int, lr_id nvarchar(200), creation_dt datetime,          
 grand_total float, invoice_value nvarchar(200), invoice_no nvarchar(200),          
 lr_total_qty float, lr_total_weight float,                              
 reference_no  nvarchar(200),  entry_date datetime,             
 Lr_coll_typ_coll_typ_NAME nvarchar(300)          
 ,  Lr_cor_bc_cust_CUST_NAME nvarchar(350),  Lr_con_bc_cust_CUST_NAME  nvarchar(550),                                 
 Lr_billingparty_bc_cust_CUST_NAME  nvarchar(500),  Lr_to_branch_BRANCH_NAME  nvarchar(500),                                 
  Lr_frm_branch_BRANCH_NAME  nvarchar(500),   Lr_del_area_area_NAME  nvarchar(500),                                
  Lr_colled_at_area_NAME  nvarchar(200),   Lr_created_at_branch_BRANCH_NAME  nvarchar(200),                                 
  Lr_del_typ_app_elm_NAME  nvarchar(50),  Lr_ops_status_app_elm_NAME  nvarchar(500),                                 
 walkinconsignor  nvarchar(200), walkinconsignee  nvarchar(200),                                 
   Lr_paytype  nvarchar(400))          
          
   insert into #lcmdata ( row_id, lr_id, creation_dt, grand_total, invoice_value, invoice_no, lr_total_qty, lr_total_weight,                                 
 reference_no,  entry_date) select   A.row_id, A.lr_id, A.creation_dt, A.grand_total, A.invoice_value, A.invoice_no, A.lr_total_qty, A.lr_total_weight,                                 
 A.reference_no,  A.entry_date          
 from #gcpendrowid g, tbl_lr_head a with(nolock)          
   where a.row_id = g.lrrowid           
          
                            
          
    update  dhead  set Lr_coll_typ_coll_typ_NAME = ctype.[name],          
    Lr_del_typ_app_elm_NAME = deltype.[name],          
 Lr_ops_status_app_elm_NAME =collstatus.[name]           
 ,dhead.Lr_paytype = ptype.[name]          
  from #lcmdata dhead   WITH (NOLOCK)           
  inner join #gcpendrowid lrr on lrr.lrrowid = dhead.row_id          
  left outer join tbl_app_list_Elm ctype   WITH (NOLOCK) on ctype.row_id= lrr.lr_coll_typ2coll_typ           
   left outer join tbl_app_list_Elm  deltype   WITH (NOLOCK) on deltype.row_id= lrr.lr_del_typ2app_elm            
   left outer join tbl_app_list_Elm  collstatus  WITH (NOLOCK)  on collstatus.row_id= lrr.lr_coll_status2app_elm            
   left outer join dbo.TBL_APP_LIST_ELM ptype With(nolock) ON lrr.lr_payment_type2app_elm = ptype.row_id                                  
          
 update  d  set Lr_cor_bc_cust_CUST_NAME = isnull(dbo.TBL_WALKIN_PARTY.walkinconsignor,conr.cust_name),          
 Lr_con_bc_cust_CUST_NAME = isnull(dbo.TBL_WALKIN_PARTY.walkinconsignee,conE.cust_name),          
 Lr_billingparty_bc_cust_CUST_NAME  =bp.cust_name,          
 walkinconsignor=  dbo.TBL_WALKIN_PARTY.walkinconsignor,          
 walkinconsignee=dbo.TBL_WALKIN_PARTY.walkinconsignee          
 from #lcmdata d  WITH (NOLOCK)           
  inner join #gcpendrowid lrr   WITH (NOLOCK) on lrr.lrrowid = d.row_id          
  left outer join tbl_bus_cust conE   WITH (NOLOCK) on conE.row_id= lrr.lr_consE           
  left outer join tbl_bus_cust conr   WITH (NOLOCK) on conr.row_id= lrr.lr_consr            
  left outer join tbl_bus_cust bp   WITH (NOLOCK) on bp.row_id= lrr.lr_billingparty           
  LEFT OUTER JOIN dbo.TBL_WALKIN_PARTY With(nolock)  ON d.row_id = dbo.TBL_WALKIN_PARTY._f_row_id             
          
 update  d  set Lr_to_branch_BRANCH_NAME = t.branch_name,          
 Lr_frm_branch_BRANCH_NAME =b.branch_name,          
 Lr_created_at_branch_BRANCH_NAME  =k.branch_name          
 from #lcmdata d   WITH (NOLOCK)           
 inner join #gcpendrowid lrr  WITH (NOLOCK)  on lrr.lrrowid = d.row_id           
 inner join tbl_branch b  WITH (NOLOCK)  on b.row_id = lrr.lr_frm2branch          
 inner join tbl_branch t  WITH (NOLOCK)  on t.row_id = lrr.lr_to2branch          
 LEFT OUTER JOIN  dbo.TBL_BRANCH AS K  With(nolock) ON lrr.lr_created_at2branch = K.row_id          
          
            
 update  d  set Lr_del_area_area_NAME = i.name,          
 Lr_colled_at_area_NAME = J.name           
 from #lcmdata d   WITH (NOLOCK)           
 inner join #gcpendrowid lrr on lrr.lrrowid = d.row_id  LEFT OUTER JOIN                                
 dbo.TBL_AREA AS I With(nolock) ON lrr.lr_del_area2area = I.row_id LEFT OUTER JOIN                                
 dbo.TBL_AREA AS J  With(nolock) ON lrr.lr_colled_at2area = J.row_id          
  
  declare @sRwfDateFormat varchar(10) = 'dd/MM/yyyy';  
 if exists(select 1 from tbl_app_config_var where upper(var_name) = 'RWF_REPORT_DATE_FORMAT')   
 set @sRwfDateFormat = (select def_value from tbl_app_config_var where var_name = 'RWF_REPORT_DATE_FORMAT')

 SELECT                                 
 A.row_id, A.lr_id, 
 format(A.creation_dt,@sRwfDateFormat) as creation_dt, 
 A.grand_total, A.invoice_value, A.invoice_no, A.lr_total_qty, A.lr_total_weight,                                 
 isnull(A.reference_no,'') as reference_no,  
  format(A.entry_date,@sRwfDateFormat) as entry_date,   Lr_coll_typ_coll_typ_NAME,                                 
  Lr_cor_bc_cust_CUST_NAME,  Lr_con_bc_cust_CUST_NAME,           
  Lr_billingparty_bc_cust_CUST_NAME,  Lr_to_branch_BRANCH_NAME,                                 
 Lr_frm_branch_BRANCH_NAME,  Lr_del_area_area_NAME,                                
 Lr_colled_at_area_NAME,   Lr_created_at_branch_BRANCH_NAME,                                 
  Lr_del_typ_app_elm_NAME,  Lr_ops_status_app_elm_NAME,                                 
 walkinconsignor,  walkinconsignee,                                 
  Lr_paytype  FROM      #lcmdata a     With(nolock)                            
            
 select @endproc = getdate()                     
              
 SET NOCOUNT OFF;                            
 END                       
              
 select @time = DATEDIFF(second, @startproc, @endproc)                    
 Insert into storeprocedure_time values(@Sp_Name,@startproc,@endproc,@todaydate,@time)          
           
 drop table #branch          
 drop table #collarea           
 drop table #gcpendrowid           
 drop table #lcmdata 