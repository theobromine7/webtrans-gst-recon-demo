IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_Usp_Pending_For_Unloading') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_Usp_Pending_For_Unloading;
END;
GO
--lgt_Usp_Pending_For_Unloading 0,268436430
CREATE PROCEDURE lgt_Usp_Pending_For_Unloading
 @iLoginUserRowId int,           
 @iLoginBranchRowId int,
 @BranchId varchar (Max),
 @sOpr varchar(200) = 'report'
AS
BEGIN
 declare @AdminRowId int;
  select @AdminRowId= row_id from tbl_access_class where title like '%Admin%'
  --select @AdminRowId
    SET NOCOUNT ON;

       select
	   	    isnull(d.name, '') as 'Segment',    
	        lhs_no As 'Trip No',
	        CAST(ISNULL(l.create_dt, GETDATE()) AS date) AS 'Trip Date' ,
	        REPLACE(ISNULL(lr.lr_id, ''), ',', '|') AS 'Docket No',
		    REPLACE(ISNULL(lr.Reference_No, ''), ',', '|') AS 'Reference Docket No',
	        ISNULL(br_from.branch_name, '') AS Origin,
            ISNULL(br_to.branch_name, '') AS Destination,
            ISNULL(gh.gdm_weight, '') AS [Total Wt],
            ISNULL(l.distance, '') AS [Distance],
            ISNULL(vm.rto_no, '') AS [Vehicle No],
            ISNULL(bc.cust_name, '') AS [Vendor],
		    ISNULL(dbo.jwf_fn_getAppListElm_Name(l.trip_approval_status2app_list_elm), 'Initiated') AS [Trip Status]


       from tbl_lhs_head l 
	   inner join tbl_lhs_det ld with (nolock) on ld.lhs_det2lhs_head=l.row_id 
       inner join TBL_gdm_head gdh with (nolock) on gdh.row_id=ld.lhs_gdm2gdm_head
       and gdh.row_id not in (select lar_details2gdm_head from TBL_LAR_DETAILS)

	   left join tbl_bus_dept d on d.row_id=  l.lhs_created2bus_dept        
	   INNER JOIN TBL_GDM_DETAILS gd WITH (NOLOCK) ON gd.gdm_det2gdm_head = ld.lhs_gdm2gdm_head
	   INNER JOIN TBL_GDM_HEAD gh WITH (NOLOCK) ON gh.row_id = gd.gdm_det2gdm_head
	   LEFT JOIN TBL_LR_HEAD lr WITH (NOLOCK) ON lr.row_id = gd.lr_dispatched2lr_head
	   LEFT JOIN TBL_VEHICLE_MASTER vm ON vm.row_id = l.veh_no2vehicle_master
	   LEFT JOIN TBL_BUS_CUST bc ON bc.row_id = gh.gdm_veh2bus_cust
	   LEFT JOIN TBL_BRANCH br_from ON gh.gdm_from_br2branch = br_from.row_id
       LEFT JOIN TBL_BRANCH br_to ON gh.gdm_to_br2branch = br_to.row_id
	   where    
	   --l.lhs_final_br2branch = @iLoginBranchRowId 
	    (
    (SELECT user2access_cls FROM tbl_user WHERE row_id = @iLoginUserRowId) = @AdminRowId
    OR l.lhs_final_br2branch IN (
        SELECT wrk_branch2branch 
        FROM TBL_CNTCT_WRKNG_BRNCH 
        WHERE wrkng_cntact2contact IN (
            SELECT row_id 
            FROM tbl_contact 
            WHERE contact_user2user = @iLoginUserRowId
        )
    )
)
AND CAST(l.create_dt AS DATE) >= '2026-04-01'

AND 1 = (CASE  WHEN @BranchId = '' OR @BranchId = '-1' OR @BranchId = '0' THEN 1 WHEN EXISTS (SELECT 1 FROM dbo.Split(@BranchId, ',') WHERE items = CAST( br_from.row_id AS VARCHAR)) THEN 1 ELSE 0 END)
  
	   ;

END

