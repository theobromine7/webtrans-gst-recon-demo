IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = 'lgt_sp_getLr_costingData_v2' AND type = 'P') --lgt_sp_getreceiptlist   '2025-11-11','2025-11-18','268436333',0,'%',1
BEGIN
    DROP PROCEDURE lgt_sp_getLr_costingData_v2;
END
GO

CREATE PROCEDURE lgt_sp_getLr_costingData_v2
(
    @LoginBranch BIGINT,
    @sUmbrellaSearchText VARCHAR(max),
    @FromDate DATETIME = NULL,
    @ToDate DATETIME = NULL,
	@FromBranch int = -1,
	@ToBranch int = -1,
	@Vendor int = -1,
	@Party int = -1,
	@dept int = -1
)
AS
BEGIN
    SET NOCOUNT ON;
	--lgt_sp_getLr_costingData_v2 123,'%%',2-11-2025,3
	 IF @FromDate < '2025-08-01'
        SET @FromDate = '2025-08-01';
    ;WITH Base AS
    (
        SELECT 
            LR.lr_id AS DocketNo,
    FORMAT(LR.creation_dt, 'MM-dd-yyyy') AS DocketDate,
		isnull(ct1.city_name,'') as LrFromCity,
        isnull(ct2.city_name,'') as LrToCity,
		 ROUND(LR.grand_total,2) AS TotalAmount,
            LR.lr_total_weight AS TotalWeight,
            LH.lhs_no AS LHSNo,
			    FORMAT(LH.create_dt, 'MM-dd-yyyy') AS TripDate,

            VC.cust_name AS VendorName,
            B1.branch_name AS FromBranch,
            B2.branch_name AS ToBranch,
            LrB1.branch_name AS LrFromBranch,
            LrDt.name AS LrDepartment,
			LrCust.cust_name as LrCustomer,
            ROUND((ISNULL(LH.rate_per_kg,0) * ISNULL(LR.lr_total_weight,0)),2) AS Costing,
            ROW_NUMBER() OVER (PARTITION BY LR.row_id ORDER BY LH.lhs_no) AS TripNo
        FROM tbl_lr_head LR
        INNER JOIN (
            SELECT DISTINCT lr_dispatched2lr_head, gdm_det2gdm_head  
            FROM tbl_gdm_details
        ) GD ON GD.lr_dispatched2lr_head = LR.row_id
        INNER JOIN (
            SELECT DISTINCT lhs_gdm2gdm_head, lhs_det2lhs_head  
            FROM tbl_lhs_det
        ) LD ON LD.lhs_gdm2gdm_head = GD.gdm_det2gdm_head
        INNER JOIN tbl_lhs_head LH ON LH.row_id = LD.lhs_det2lhs_head
        LEFT JOIN tbl_bus_cust VC ON VC.row_id = LH.lhs_veh_vendor2bus_cust
        INNER JOIN tbl_branch B1 ON B1.row_id = LH.lhs_org_br2branch
        INNER JOIN tbl_branch B2 ON B2.row_id = LH.lhs_final_br2branch
        --LEFT JOIN tbl_city ct1 ON ct1.row_id=LR.lr_city2city
		left join tbl_area a1 on LR.lr_colled_at2area=a1.row_id     
        LEFT JOIN tbl_city ct1 ON a1.area_belongs2city=ct1.row_id
        LEFT JOIN tbl_city ct2 ON ct2.row_id=LR.lr_tocity
        LEFT JOIN tbl_branch LrB1 ON LrB1.row_id = LR.lr_frm2branch
        LEFT JOIN TBL_BUS_DEPT LrDt ON LrDt.row_id = LR.lr_created2bus_dept
        LEFT JOIN TBL_BUS_CUST LrCust ON LrCust.row_id = LR.lr_billingparty2bc_cust

        WHERE
            (@FromDate IS NULL OR CAST(LR.creation_dt AS DATE) >= CAST(@FromDate AS DATE))
            AND (@ToDate IS NULL OR CAST(LR.creation_dt AS DATE) <= CAST(@ToDate AS DATE))
   --         AND 
			--(
   --                 @sUmbrellaSearchText = '%'
   --                 OR LR.lr_id LIKE @sUmbrellaSearchText
   --                 OR LH.lhs_no LIKE @sUmbrellaSearchText
   --             )
   AND
(
    @sUmbrellaSearchText IS NULL
    OR @sUmbrellaSearchText IN ('%', '%%')
    OR CAST(LR.lr_id AS VARCHAR(50)) IN
    (
        SELECT LTRIM(RTRIM(value))
        FROM STRING_SPLIT(@sUmbrellaSearchText, ',')
    )
    OR CAST(LH.lhs_no AS VARCHAR(50)) IN
    (
        SELECT LTRIM(RTRIM(value))
        FROM STRING_SPLIT(@sUmbrellaSearchText, ',')
    )
)


			and  1 = case                          
   when @FromBranch =-1 then 1                          
   when LR.lr_created_at2branch = @FromBranch then 1                          
          else 0                          
  end    
  		and  1 = case                          
   when @ToBranch =-1 then 1                          
   when LR.lr_to2branch = @ToBranch then 1                          
          else 0                          
  end 
  		and  1 = case                          
   when @Vendor =-1 then 1                          
   when LH.lhs_veh_vendor2bus_cust = @Vendor then 1                          
          else 0                          
  end
  		and  1 = case                          
   when @Party =-1 then 1                          
   when LR.lr_billingparty2bc_cust = @Party then 1                          
          else 0                          
  end
  and  1 = case                          
   when @dept =-1 then 1                          
   when LR.lr_created2bus_dept = @dept then 1                          
          else 0                          
  end
    )
    SELECT
        DocketNo,
		DocketDate,
        TotalWeight,
        TripNo,
        LHSNo,
		TripDate,
        VendorName,
        FromBranch,
        ToBranch,
        Costing
		,TotalAmount
		,LrFromCity
		,LrToCity
		,LrFromBranch
		,LrDepartment
		,LrCustomer
    FROM Base
    ORDER BY DocketNo, TripNo;
END

