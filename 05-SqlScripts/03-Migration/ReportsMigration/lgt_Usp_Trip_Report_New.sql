     
-- exec  [lgt_Usp_Trip_Report_New] '2025-06-30','2025-07-29','report','',268435584,268436345,'-1','-1','','-1','-1','-1'
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_Usp_Trip_Report_New') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_Usp_Trip_Report_New;
END;
GO
CREATE PROCEDURE [dbo].[lgt_Usp_Trip_Report_New]                
 @dFromDate date,                  
 @dToDate date,                  
 @sOpr varchar(200),                  
 @sTransporterRowId varchar(max)='',                  
 @iLoginUserRowId int,           
 @iLoginBranchRowId int,
 @sSegmentRowId VARCHAR(MAX) = '' ,
 @sTripstatusRowId VARCHAR(MAX) = '',
 @sUmbrellaSearchText VARCHAR(MAX) = '',
 @TransId varchar (Max),
 @BranchId varchar (Max),
 @sVehicleNatureRowId VARCHAR(MAX) = ''



                  
AS                  
BEGIN                  
 IF(@sOpr='Report')--Pending For Purchase Challen                                                                            
 BEGIN                  
                                         
  IF OBJECT_ID('tempdb..#T_LHS_ID') IS NOT NULL                                                                                           
  BEGIN        
  declare @AdminRowId int;
  select @AdminRowId= row_id from tbl_access_class where title like '%Admin%'
  select @AdminRowId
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
   -- lh.create_dt between @dFromDate and @dToDate                        
      
  (ISNULL(NULLIF(@dFromDate, ''), NULL) IS NULL OR lh.create_dt >= CAST(@dFromDate AS DATE))
  AND 
  (ISNULL(NULLIF(@dToDate, ''), NULL) IS NULL OR lh.create_dt <= CAST(@dToDate AS DATE))
                                                                                  
    and 1 =(case when @sTransporterRowId=''then 1                                                                                                                                                    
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
  Destination varchar(100) ,
  Destination_Pincode varchar(100)
  )                 
            
  insert into #TBL_Address                                                            
  select lh.T_LHS_Id,C.branch_name 'Origin',D.branch_name 'Destination',AD.pincode 'Destination_Pincode'                           
  from #T_LHS_ID lh          
  inner join TBL_GDM_HEAD a on a.row_id=lh.T_GDM_Id                                
  LEFT OUTER JOIN  dbo.TBL_BRANCH AS C WITH (nolock) ON A.gdm_from_br2branch = C.row_id           
  LEFT OUTER JOIN dbo.TBL_BRANCH AS D WITH (nolock) ON A.gdm_to_br2branch = D.row_id     
  LEFT OUTER JOIN dbo.tbl_ADDRESS AS AD WITH (nolock) ON D.br_primary_add2address = AD.row_id;          

                                                                                                                                                                        
  CREATE CLUSTERED INDEX ix_#TBL_Address ON #TBL_Address (Lhs_row_id);                                                                                 
  ---------------------------------------------------------------------------------                    
  IF OBJECT_ID('tempdb..#Temp_TBL_LR_HEAD', 'U') IS NOT NULL                      
  BEGIN                      
  DROP TABLE #Temp_TBL_LR_HEAD;                      
  END                      
  CREATE TABLE #Temp_TBL_LR_HEAD(row_id int,lr_id varchar(50),Reference_No varchar(50),lhs_row_id int,consinee varchar(400),consinor varchar(400),Qty int,LR_Create_Date datetime);                      
                      
  INSERT INTO #Temp_TBL_LR_HEAD                      
  select distinct lr.row_id,lr.lr_id,lr.reference_no,tp.T_LHS_Id,con.cust_name consinee,cor.cust_name consinor,lr.lr_total_qty,lr.creation_dt from                       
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
   --------------------------------------------------------------------------------------         
       IF OBJECT_ID('tempdb..#Temp_LR_Qty', 'U') IS NOT NULL
    DROP TABLE #Temp_LR_Qty;

CREATE TABLE #Temp_LR_Qty
(
    lhs_row_id INT,
    NoOfPcs INT
);

INSERT INTO #Temp_LR_Qty
SELECT
    lhs_row_id,
    SUM(ISNULL(Qty, 0)) AS NoOfPcs
FROM #Temp_TBL_LR_HEAD
GROUP BY lhs_row_id;

CREATE CLUSTERED INDEX ix_Temp_LR_Qty ON #Temp_LR_Qty(lhs_row_id);

 IF OBJECT_ID('tempdb..#Temp_LR_OldestDate', 'U') IS NOT NULL
    DROP TABLE #Temp_LR_OldestDate;

CREATE TABLE #Temp_LR_OldestDate
(
    lhs_row_id INT,
    Oldest_LR_Date DATE
);

INSERT INTO #Temp_LR_OldestDate
SELECT
    lhs_row_id,
    MIN(LR_Create_Date)
FROM #Temp_TBL_LR_HEAD
GROUP BY lhs_row_id;

CREATE CLUSTERED INDEX ix_Temp_LR_OldestDate 
ON #Temp_LR_OldestDate(lhs_row_id);
                                             
  select                           
  ROW_NUMBER()over(order by (select 1)) 'SrNo',   
  ISNULL(lh.create_dt, '') AS 'Trip Date',
  ISNULL(CONVERT(varchar(10), oldlr.Oldest_LR_Date, 103), '') AS [Booking Date],
  isnull(br.branch_name, '') as 'Caper OU',
  isnull(d.name, '') as 'Segment',    
  isnull(lh.lhs_no, '') as 'Trip No',   
  isnull(brt.branch_name, '') as 'To Branch',
  --case when isnull(lh.DocUpload_Directory,'')<>'' then 'Yes' else 'No' end as 'Attachment',
  case 
    when isnull(lh.File_upload_count,0) > 0 then 'Yes' 
    else 'No' 
end as 'Attachment',
  isnull(dbo.jwf_fn_getAppListElm_Name(lh.lhs_status2app_elm),'')' Status',                                                              
  isnull(vm.rto_no, '') as 'Vehicle No',
  isnull(vtt.type_id, '') as 'Vehicle Type',              
  isnull(app.name, '') AS VehicleNature,
  isnull(ta.Origin, '') as 'Origin City' ,          
  isnull(lh.OrigionPincode, '') as 'Origin Pincode',
  isnull(ta.Destination, '') as 'Destination City',
  --isnull(ta.Destination_Pincode, '') as 'Destination Pincode',
   isnull(lh.DestinationPincode, '') as 'Destination Pincode',
     isnull(lh.lhs_weight, '') as  'Trip Wt',   
  isnull(lh.vendor_weight, '') as  'Total Wt',   
  ISNULL(pcs.NoOfPcs, 0) AS [No of Pcs],
  isnull(lh.distance,'') as 'Distance' , 
  ISNULL(lh.end_km,0) - ISNULL(lh.start_km,0) AS [ODO MTR Distance],
  isnull(aa.lhsamount, '') as [LHS Charges],         
  REPLACE(ISNULL(lr.LR_No, ''), ',', '|') AS 'Docket No',
  REPLACE(ISNULL(lr.Reference_No, ''), ',', '|') AS 'Reference Docket No',
  isnull(u.login_id,'Api Request') Requester,
  isnull(bc.cust_name, '') as 'Vendor',  
  isnull(lsub.login_id, '') as 'Submited By',
  --ISNULL(lh.submited_datetime, '') AS 'Submited Datetime',
  ISNULL(CONVERT(varchar(10), lh.submited_datetime, 103), '') AS 'Submited Datetime',
  isnull(l1app.login_id, '') as 'L1 Approved By',
 -- ISNULL(lh.L1_approved_datetime, '') AS 'L1 Approved Datetime',
 ISNULL(CONVERT(varchar(10), lh.L1_approved_datetime, 103), '') AS 'L1 Approved Datetime',
  isnull(l1ret.login_id, '') as 'L1 Return By',
    isnull(lh.L1_return_reason, '') as 'L1 Return Reason',
  --ISNULL(lh.L1_return_datetime, '') AS 'L1 Return Datetime',
  ISNULL(CONVERT(varchar(10), lh.L1_return_datetime, 103), '') AS 'L1 Return Datetime',
  isnull(l2app.login_id, '') as 'L2 Approved By',
  --ISNULL(lh.L2_approved_datetime, '') AS 'L2 Approved Datetime',
  ISNULL(CONVERT(varchar(10), lh.L2_approved_datetime, 103), '') AS 'L2 Approved Datetime',
  isnull(l2ret.login_id, '') as 'L2 Return By',
   isnull(lh.L2_return_reason, '') as 'L2 Return Reason',
  --ISNULL(lh.L2_return_datetime,'') AS 'L2 Return Datetime',
  ISNULL(CONVERT(varchar(10), lh.L2_return_datetime, 103), '') AS 'L2 Return Datetime',
  isnull(dbo.jwf_fn_getAppListElm_Name(lh.trip_approval_status2app_list_elm),'Initiated')'Trip Status',                                                              
  isnull(rfq.rfq_id, '') as 'RFQ Id',          
  isnull(rfq.Rfq_Status, '') as 'RFQ Status'         
  ,isnull(lh.contract_id, '') as [Contract Id],
   isnull(lh.remarks, '') as [Remarks]        

        
  from  #T_LHS_ID t          
  inner join TBL_LHS_HEAD lh with(nolock) on t.T_LHS_Id=lh.row_id        
  inner join TBL_GDM_HEAD gh with(nolock) on t.T_GDM_Id=gh.row_id       
  left join tbl_branch br with(nolock) on br.row_id = gh.gdm_create2branch
  left join tbl_branch brt with(nolock) on brt.row_id = gh.gdm_to_br2branch
  left join tbl_bus_dept d on d.row_id=  lh.lhs_created2bus_dept        
  left join TBL_VEHICLE_MASTER vm on vm.row_id=lh.veh_no2vehicle_master 
  LEFT join TBL_VEHICLE_TYPE vtt with(nolock) on vtt.row_id=vm.vehicle2vehicle_type                                                                                                                                                             
  LEFT JOIN TBL_APP_LIST_ELM app ON app.row_id = vm.vehicle_ownership2app_elm
  LEFT JOIN tbl_user lsub ON lsub.row_id = lh.submited_by
  LEFT JOIN tbl_user l1app ON l1app.row_id = lh.L1_approved_by
  LEFT JOIN tbl_user l2app ON l2app.row_id = lh.L2_approved_by
  LEFT JOIN tbl_user l1ret ON l1ret.row_id = lh.L1_return_by
  LEFT JOIN tbl_user l2ret ON l2ret.row_id = lh.L2_return_by
  left join TBL_VEHICLE_TYPE vt on vt.row_id=vm.vehicle2vehicle_type                                                       
  Left join TBL_BUS_CUST bc with(nolock) on bc.row_id=gh.gdm_veh2bus_cust                                                            
  inner join #TBL_Address ta on ta.Lhs_row_id=lh.row_id                     
  left join #Temp_LR_Data lr on lr.lhs_row_id=lh.row_id                    
  left join #cte_rfq rfq on rfq.T_LHS_Id=lh.row_id        

  LEFT JOIN #Temp_LR_Qty pcs ON pcs.lhs_row_id = lh.row_id
  LEFT JOIN #Temp_LR_OldestDate oldlr ON oldlr.lhs_row_id = lh.row_id


  left outer join tbl_user u on u.row_id=lh.lhs_create2user        
  left outer join (select lch.lhs_chrg_det2lhs_head lhsrowid,sum(amount) as lhsamount        
   from #T_LHS_ID lh join tbl_lhs_charges lch on lh.T_LHS_Id=lch.lhs_chrg_det2lhs_head        
   join TBL_CHRG_HEAD chh on chh.row_id=lch.lhs_chrg_hd2chrg_hd where chh.chrg_code not in ('@ADV','@BAL','@CGS','@SGS','@IGS','@UGS')  
  
   group by lch.lhs_chrg_det2lhs_head        
   )aa        
   on aa.lhsrowid=lh.row_id         
   where 
  -- lh.lhs_final_br2branch = @iLoginBranchRowId   AND 
  -- lh.lhs_org_br2branch in (select wrk_branch2branch from TBL_CNTCT_WRKNG_BRNCH where wrkng_cntact2contact in (select row_id from tbl_contact where  contact_user2user = @iLoginUserRowId))
  (
    (SELECT user2access_cls FROM tbl_user WHERE row_id = @iLoginUserRowId) = @AdminRowId
    OR gh.gdm_create2branch IN (
        SELECT wrk_branch2branch 
        FROM TBL_CNTCT_WRKNG_BRNCH 
        WHERE wrkng_cntact2contact IN (
            SELECT row_id 
            FROM tbl_contact 
            WHERE contact_user2user = @iLoginUserRowId
        )
    )
)
AND
   1 = (
  CASE 
    WHEN @sSegmentRowId = '' OR @sSegmentRowId = '-1' THEN 1
    WHEN EXISTS (
      SELECT 1 FROM dbo.Split(@sSegmentRowId, ',') WHERE items = d.row_id
    ) THEN 1
    ELSE 0
  END
)
AND 1 = (
  CASE 
    WHEN @sTripstatusRowId = '' OR @sTripstatusRowId = '-1' THEN 1
    WHEN EXISTS (
      SELECT 1 
      FROM dbo.Split(@sTripstatusRowId, ',') 
      WHERE items = CAST(lh.trip_approval_status2app_list_elm AS VARCHAR)
    ) THEN 1
    ELSE 0
  END
)
AND 1 = (
  CASE 
    WHEN @sVehicleNatureRowId = '' OR @sVehicleNatureRowId = '-1' THEN 1
    WHEN EXISTS (
      SELECT 1 
      FROM dbo.Split(@sVehicleNatureRowId, ',') 
      WHERE items = CAST( vm.vehicle_ownership2app_elm AS VARCHAR)
    ) THEN 1
    ELSE 0
  END
)

AND 1 = (
  CASE 
    WHEN @TransId = '' OR @TransId = '-1' OR @TransId = '0' THEN 1
    WHEN EXISTS (
      SELECT 1 
      FROM dbo.Split(@TransId, ',') 
      WHERE items = CAST(gh.gdm_veh2bus_cust AS VARCHAR)
    ) THEN 1
    ELSE 0
  END
)
AND 1 = (
  CASE 
    WHEN @BranchId = '' OR @BranchId = '-1' OR @BranchId = '0' THEN 1
    WHEN EXISTS (
      SELECT 1 
      FROM dbo.Split(@BranchId, ',') 
      WHERE items = CAST(gh.gdm_create2branch AS VARCHAR)
    ) THEN 1
    ELSE 0
  END
)

--AND 1 = (
--  CASE 
--    WHEN @sUmbrellaSearchText = '' THEN 1
--    WHEN @sUmbrellaSearchText = '0' THEN 1
--    WHEN EXISTS (
--      SELECT 1 
--      FROM dbo.Split(@sUmbrellaSearchText, ',') t
--      WHERE RTRIM(LTRIM(t.items)) = RTRIM(LTRIM(lh.lhs_no))
--    ) THEN 1
--    ELSE 0
--  END
--)

AND 1 = (
  CASE 
    WHEN @sUmbrellaSearchText = '' THEN 1
    WHEN @sUmbrellaSearchText = '0' THEN 1
    WHEN EXISTS (
      SELECT 1 
      FROM dbo.Split(@sUmbrellaSearchText, ',') t
      --WHERE
      --  RTRIM(LTRIM(t.items)) = RTRIM(LTRIM(lh.lhs_no))       -- Trip No
      --  OR RTRIM(LTRIM(t.items)) = RTRIM(LTRIM(lr.LR_No))     -- Docket No
      --  OR RTRIM(LTRIM(t.items)) = RTRIM(LTRIM(ta.Origin))    -- Origin
	  WHERE
    RTRIM(LTRIM(t.items)) COLLATE SQL_Latin1_General_CP1_CI_AS = RTRIM(LTRIM(lh.lhs_no)) COLLATE SQL_Latin1_General_CP1_CI_AS
    OR RTRIM(LTRIM(t.items)) COLLATE SQL_Latin1_General_CP1_CI_AS = RTRIM(LTRIM(lr.LR_No)) COLLATE SQL_Latin1_General_CP1_CI_AS
    OR RTRIM(LTRIM(t.items)) COLLATE SQL_Latin1_General_CP1_CI_AS = RTRIM(LTRIM(ta.Origin)) COLLATE SQL_Latin1_General_CP1_CI_AS

    ) THEN 1
    ELSE 0
  END
)

  ;          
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