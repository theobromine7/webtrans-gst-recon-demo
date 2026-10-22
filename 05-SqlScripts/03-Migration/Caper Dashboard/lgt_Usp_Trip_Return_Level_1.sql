     
-- exec  [lgt_Usp_Trip_Return_Level_1] 'report','', 0,268436430
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_Usp_Trip_Return_Level_1') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_Usp_Trip_Return_Level_1;
END;
GO
CREATE PROCEDURE [dbo].[lgt_Usp_Trip_Return_Level_1]                
                 
 @sOpr varchar(200),                  
 @sTransporterRowId varchar(max)='',                  
 @iLoginUserRowId int,           
 @iLoginBranchRowId int,
 @BranchId varchar (Max)
                  
AS                  
BEGIN                  
 IF(@sOpr='Report')--Pending For Purchase Challen                                                                            
 BEGIN                  
                                         
  IF OBJECT_ID('tempdb..#T_LHS_ID') IS NOT NULL                                                                                           
  BEGIN                 
  declare @AdminRowId int;
  select @AdminRowId= row_id from tbl_access_class where title like '%Admin%'
  --select @AdminRowId
  DROP TABLE #T_LHS_ID;                                                      
  END                                                                                     
  CREATE TABLE #T_LHS_ID(T_LHS_Id INT,T_GDM_Id INT);                  
                  
  SET NOCOUNT ON;                  
                   
    INSERT INTO #T_LHS_ID                                                                                                                             
    SELECt distinct lh.row_id,gd.gdm_det2gdm_head                                                              
    FROM  TBL_LHS_HEAD lh with(nolock)                  
    INNER JOIN TBL_LHS_DET ld with(nolock) on ld.lhs_det2lhs_head=lh.row_id           
    inner join TBL_GDM_DETAILS gd on gd.gdm_det2gdm_head=ld.lhs_gdm2gdm_head                   
    WHERE                   
  1 =(case when @sTransporterRowId=''then 1                                                                                                                                                    
    when @sTransporterRowId<>''and exists( SELECT items FROM  dbo.Split(@sTransporterRowId, ',') where items=lh.lhs_veh_vendor2bus_cust)then 1 else 0 end);                                                         
  -----------------------------------------------------------------------------------------------------------------                  
  IF OBJECT_ID('tempdb..#cte_rfq') IS NOT NULL                                                                                           
  BEGIN                                                                                           
  DROP TABLE #cte_rfq                                                            
  END                                                             
  CREATE TABLE #cte_rfq (rfq_id varchar(30),T_LHS_Id int,Rfq_Status varchar(100));                                                            
  insert into #cte_rfq                                                        
  select distinct rfq_id,lh.T_LHS_Id,case when isnull(rh.rfq_status,0)=2 Then 'Approved'  when isnull(rh.rfq_status,0)=3 Then 'Cancelled' else 'Initiated' end Rfq_Status                                                  
  from #T_LHS_ID lh                                                             
  inner join TBL_LHS_HEAD ld with(nolock) on ld.row_id=lh.T_LHS_Id               
  inner join TBL_RFQ_HEAD rh with(nolock) on rh.row_id2lhs_head=ld.row_id;                                                            
  CREATE CLUSTERED INDEX ix_#cte_rfq ON #cte_rfq (T_LHS_Id);                                                            
  -----------------------------------------------------------------------------------------------------------------                  
  IF OBJECT_ID('tempdb..#TBL_Address') IS NOT NULL                  
  BEGIN          
  DROP TABLE #TBL_Address;              
  END                  
  CREATE TABLE #TBL_Address                  
  (                  
  Lhs_row_id INT,                  
  Origin varchar(100),                  
  Destination varchar(100),
  BranchRowid int

  )                 
            
  insert into #TBL_Address                                                            
  select lh.T_LHS_Id,C.branch_name 'Origin',D.branch_name 'Destination',C.row_id 'BranchRowid'                           
  from #T_LHS_ID lh          
  inner join TBL_GDM_HEAD a on a.row_id=lh.T_GDM_Id                                
  LEFT OUTER JOIN  dbo.TBL_BRANCH AS C WITH (nolock) ON A.gdm_from_br2branch = C.row_id           
  LEFT OUTER JOIN dbo.TBL_BRANCH AS D WITH (nolock) ON A.gdm_to_br2branch = D.row_id;          
                                                                                                                                                                        
  CREATE CLUSTERED INDEX ix_#TBL_Address ON #TBL_Address (Lhs_row_id);                                                                                 
  ---------------------------------------------------------------------------------                    
  IF OBJECT_ID('tempdb..#Temp_TBL_LR_HEAD', 'U') IS NOT NULL                      
  BEGIN                      
  DROP TABLE #Temp_TBL_LR_HEAD;                      
  END                      
  CREATE TABLE #Temp_TBL_LR_HEAD(row_id int,lr_id varchar(50),Reference_No varchar(50),lhs_row_id int,consinee varchar(400),consinor varchar(400));                      
                      
  INSERT INTO #Temp_TBL_LR_HEAD                      
  select distinct lr.row_id,lr.lr_id,lr.reference_no,tp.T_LHS_Id,con.cust_name consinee,cor.cust_name consinor from                       
  #T_LHS_ID tp                                      
  inner join TBL_GDM_DETAILS gd on gd.gdm_det2gdm_head=tp.T_GDM_Id          
  inner join TBL_LR_HEAD lr on lr.row_id=gd.lr_dispatched2lr_head                  
  inner join TBL_BUS_CUST con on con.row_id=lr.lr_con2bc_cust                  
  inner join TBL_BUS_CUST cor on cor.row_id=lr.lr_cor2bc_cust;                     
                       
  CREATE CLUSTERED INDEX ix_Temp_TBL_LR_HEAD ON #Temp_TBL_LR_HEAD(row_id,lhs_row_id);                       
  ---------------------------------------------------------------------------------                    
  IF OBJECT_ID('tempdb..#Temp_LR_Data', 'U') IS NOT NULL                      
  BEGIN                      
   DROP TABLE #Temp_LR_Data;                      
  END                      
   CREATE TABLE #Temp_LR_Data(lhs_row_id int,LR_No varchar(max),Reference_No varchar(max));            
                     
   INSERT INTO #Temp_LR_Data                  
   SELECT                  
   lhs_row_id,                  
   STUFF((SELECT ',' + CAST(lr_id AS VARCHAR(10))                   
    FROM #Temp_TBL_LR_HEAD AS innerTable                  
    WHERE outerTable.lhs_row_id = innerTable.lhs_row_id                  
    FOR XML PATH('')), 1, 1, '') AS lr_ids           
 ,                  
   STUFF((SELECT ',' + CAST(Reference_No AS VARCHAR(10))                   
    FROM #Temp_TBL_LR_HEAD AS innerTable                  
    WHERE outerTable.lhs_row_id = innerTable.lhs_row_id                  
    FOR XML PATH('')), 1, 1, '') AS lr_ids            
   FROM                  
   #Temp_TBL_LR_HEAD AS outerTable                  
   GROUP BY                  
   lhs_row_id;                  
                  
      
	   declare @L1Approverowid int = dbo.rwf_fn_getAppListElmRowId('Trip_Approval_Status','L2_Return');
	   declare @L2Approverowid int = dbo.rwf_fn_getAppListElmRowId('Trip_Approval_Status','L3_Return');

                                              
  select                           
  --ROW_NUMBER()over(order by (select 1)) 'SrNo',     
  isnull(d.name, '') as 'Segment',    
  isnull(lh.lhs_no, '') as 'Trip No',          
  REPLACE(ISNULL(lr.LR_No, ''), ',', '|') AS 'Docket No',
  REPLACE(ISNULL(lr.Reference_No, ''), ',', '|') AS 'Reference Docket No',
  CAST(ISNULL(lh.create_dt, GETDATE()) AS date) AS 'Trip Date',          
  isnull(ta.Origin, '') as Origin ,                        
  isnull(ta.Destination, '') as Destination,           
  isnull(gh.gdm_weight, '') as  'Total Wt',     
  isnull(lh.distance,'') as 'Distance' ,        
  isnull(vm.rto_no, '') as 'Vehicle No',            
  isnull(bc.cust_name, '') as 'Vendor',             
  isnull(dbo.jwf_fn_getAppListElm_Name(lh.trip_approval_status2app_list_elm),'Initiated')'Trip Status'                                                             
  --isnull(rfq.rfq_id, '') as 'RFQ Id',          
  --isnull(rfq.Rfq_Status, '') as 'RFQ Status'         
  --,isnull(u.login_id,'Api Request') Requester        
  --,isnull(lh.contract_id, '') as [Contract Id]        
  --,isnull(aa.lhsamount, '') as [LHS Charges]         
        
  from  #T_LHS_ID t          
  inner join TBL_LHS_HEAD lh with(nolock) on t.T_LHS_Id=lh.row_id        
  inner join TBL_GDM_HEAD gh with(nolock) on t.T_GDM_Id=gh.row_id                                                          
  left join tbl_bus_dept d on d.row_id=  lh.lhs_created2bus_dept        
  left join TBL_VEHICLE_MASTER vm on vm.row_id=lh.veh_no2vehicle_master                      
  left join TBL_VEHICLE_TYPE vt on vt.row_id=vm.vehicle2vehicle_type                                                       
  Left join TBL_BUS_CUST bc with(nolock) on bc.row_id=gh.gdm_veh2bus_cust                                                            
  inner join #TBL_Address ta on ta.Lhs_row_id=lh.row_id                     
  left join #Temp_LR_Data lr on lr.lhs_row_id=lh.row_id                    
  left join #cte_rfq rfq on rfq.T_LHS_Id=lh.row_id        
  left outer join tbl_user u on u.row_id=lh.lhs_create2user        
  left outer join (select lch.lhs_chrg_det2lhs_head lhsrowid,sum(amount) as lhsamount        
   from #T_LHS_ID lh join tbl_lhs_charges lch on lh.T_LHS_Id=lch.lhs_chrg_det2lhs_head        
   join TBL_CHRG_HEAD chh on chh.row_id=lch.lhs_chrg_hd2chrg_hd where chh.chrg_code not in ('@ADV','@BAL','@CGS','@SGS','@IGS','@UGS')  
  
   group by lch.lhs_chrg_det2lhs_head        
   )aa        
   on aa.lhsrowid=lh.row_id         
   where 
  -- lh.lhs_org_br2branch = @iLoginBranchRowId  
   (
    (SELECT user2access_cls FROM tbl_user WHERE row_id = @iLoginUserRowId) = @AdminRowId
    OR lh.lhs_org_br2branch IN (
        SELECT wrk_branch2branch 
        FROM TBL_CNTCT_WRKNG_BRNCH 
        WHERE wrkng_cntact2contact IN (
            SELECT row_id 
            FROM tbl_contact 
            WHERE contact_user2user = @iLoginUserRowId
        )
    )
)
AND CAST(lh.create_dt AS DATE) >= '2026-04-01'

AND 1 = (CASE  WHEN @BranchId = '' OR @BranchId = '-1' OR @BranchId = '0' THEN 1 WHEN EXISTS (SELECT 1 FROM dbo.Split(@BranchId, ',') WHERE items = CAST(ta.BranchRowid AS VARCHAR)) THEN 1 ELSE 0 END)
     
	 --AND lh.trip_approval_status2app_list_elm =@L1Approverowid
	 AND lh.trip_approval_status2app_list_elm IN (@L1Approverowid, @L2Approverowid)

  ;          
  ---for count _
  SELECT COUNT(*) AS TotalRecords
FROM (
  SELECT                          
    isnull(d.name, '') as 'Segment',    
    isnull(lh.lhs_no, '') as 'Trip No',          
    REPLACE(ISNULL(lr.LR_No, ''), ',', '|') AS 'Docket No',
    REPLACE(ISNULL(lr.Reference_No, ''), ',', '|') AS 'Reference Docket No',
    CAST(ISNULL(lh.create_dt, GETDATE()) AS date) AS 'Trip Date',          
    isnull(ta.Origin, '') as Origin ,                        
    isnull(ta.Destination, '') as Destination,           
    isnull(gh.gdm_weight, '') as  'Total Wt',     
    isnull(lh.distance,'') as 'Distance' ,        
    isnull(vm.rto_no, '') as 'Vehicle No',            
    isnull(bc.cust_name, '') as 'Vendor',             
    isnull(dbo.jwf_fn_getAppListElm_Name(lh.trip_approval_status2app_list_elm),'Initiated') as 'Trip Status' 
  FROM  #T_LHS_ID t          
  INNER JOIN TBL_LHS_HEAD lh WITH (NOLOCK) ON t.T_LHS_Id = lh.row_id        
  INNER JOIN TBL_GDM_HEAD gh WITH (NOLOCK) ON t.T_GDM_Id = gh.row_id                                                          
  LEFT JOIN tbl_bus_dept d ON d.row_id = lh.lhs_created2bus_dept        
  LEFT JOIN TBL_VEHICLE_MASTER vm ON vm.row_id = lh.veh_no2vehicle_master                      
  LEFT JOIN TBL_VEHICLE_TYPE vt ON vt.row_id = vm.vehicle2vehicle_type                                                        
  LEFT JOIN TBL_BUS_CUST bc WITH (NOLOCK) ON bc.row_id = gh.gdm_veh2bus_cust                                                            
  INNER JOIN #TBL_Address ta ON ta.Lhs_row_id = lh.row_id                     
  LEFT JOIN #Temp_LR_Data lr ON lr.lhs_row_id = lh.row_id                    
  LEFT JOIN #cte_rfq rfq ON rfq.T_LHS_Id = lh.row_id        
  LEFT OUTER JOIN tbl_user u ON u.row_id = lh.lhs_create2user        
  LEFT OUTER JOIN (
     SELECT 
       lch.lhs_chrg_det2lhs_head lhsrowid,
       SUM(amount) AS lhsamount        
     FROM #T_LHS_ID lh 
     JOIN tbl_lhs_charges lch ON lh.T_LHS_Id = lch.lhs_chrg_det2lhs_head        
     JOIN TBL_CHRG_HEAD chh ON chh.row_id = lch.lhs_chrg_hd2chrg_hd 
     WHERE chh.chrg_code NOT IN ('@ADV','@BAL','@CGS','@SGS','@IGS','@UGS')  
     GROUP BY lch.lhs_chrg_det2lhs_head        
   ) aa ON aa.lhsrowid = lh.row_id         
  WHERE 
    lh.lhs_org_br2branch = @iLoginBranchRowId  
    AND lh.trip_approval_status2app_list_elm IN (@L1Approverowid)
) AS ResultCount;



  --
  -------------------------------------------------------------------          
  IF OBJECT_ID('tempdb..#T_LHS_ID') IS NOT NULL                  
  BEGIN                                                                                           
   DROP TABLE #T_LHS_ID;                  
  END               
  IF OBJECT_ID('tempdb..#cte_rfq') IS NOT NULL                                                                                           
  BEGIN                                                                                           
   DROP TABLE #cte_rfq                                                            
  END            
  IF OBJECT_ID('tempdb..#TBL_Address') IS NOT NULL                  
  BEGIN                  
   DROP TABLE #TBL_Address;              
  END             
  IF OBJECT_ID('tempdb..#Temp_TBL_LR_HEAD', 'U') IS NOT NULL                      
  BEGIN                      
   DROP TABLE #Temp_TBL_LR_HEAD;                      
  END            
  IF OBJECT_ID('tempdb..#Temp_LR_Data', 'U') IS NOT NULL                      
  BEGIN                      
   DROP TABLE #Temp_LR_Data;                      
  END            
        -------------------------------------------------------------------          
 END                    
 ELSE IF(@sOpr='GET_TRANSPORTER')                  
 BEGIN                  
    select  bc.row_id,bc.cust_name as Transporter                                          
    from TBL_BUS_CUST bc                                                                 
    where bc.bc_type2app_elm in (                                                                
    select row_id from TBL_APP_LIST_ELM where elm_ref in('OTHER_VENDOR','VEHICLE_AGENT'))  and   bc.bc_status2app_elm=268435547                   
 END                  
END 
