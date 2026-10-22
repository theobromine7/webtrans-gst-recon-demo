--EXEC lgt_sp_Trip_Not_Created 268435584,268436345,'','-1';  
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_Trip_Not_Created') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_Trip_Not_Created;
END;
GO
CREATE PROCEDURE lgt_sp_Trip_Not_Created
 --@dFromDate date,                  
-- @dToDate date,
 @iLoginUserRowId int,           
 @iLoginBranchRowId int ,
-- @sSegmentRowId VARCHAR(MAX) = '',
 @sUmbrellaSearchText VARCHAR(MAX) = '',
  @BranchId varchar (Max)

AS
BEGIN
declare @AdminRowId int;
  select @AdminRowId= row_id from tbl_access_class where title like '%Admin%'
  --select @AdminRowId
    SET NOCOUNT ON;

    SELECT 
        isnull(l.lr_id,'') as [Docket No], 
        isnull(l.creation_dt, '') as Date,
        isnull(fbr.branch_name, '') AS FromBranch,
        isnull(tobr.branch_name, '') AS ToBranch,
        isnull(bc.cust_name, '') AS BillingParty,
        isnull(bd.name, '') AS Segment,
        isnull(l.reference_no, '') AS ManualDockNo
    FROM tbl_lr_head l
    INNER JOIN tbl_branch fbr ON l.lr_frm2branch = fbr.row_id
    LEFT JOIN tbl_branch tobr ON l.lr_to2branch = tobr.row_id
    LEFT JOIN tbl_bus_cust bc ON l.lr_billingparty2bc_cust = bc.row_id
    LEFT JOIN tbl_bus_dept bd ON l.lr_created2bus_dept = bd.row_id
    WHERE 
	--l.creation_dt between @dFromDate and @dToDate and
	-- l.lr_created_at2branch = @iLoginBranchRowId
	(
    (SELECT user2access_cls FROM tbl_user WHERE row_id = @iLoginUserRowId) = @AdminRowId
    OR l.lr_created_at2branch IN (
        SELECT wrk_branch2branch 
        FROM TBL_CNTCT_WRKNG_BRNCH 
        WHERE wrkng_cntact2contact IN (
            SELECT row_id 
            FROM tbl_contact 
            WHERE contact_user2user = @iLoginUserRowId
        )
    )
)
	  AND CAST(l.creation_dt AS DATE) >= '2026-04-01'
--	 AND 
--	 1 = (
--  CASE 
--    WHEN @sSegmentRowId = '' OR @sSegmentRowId = '-1' THEN 1
--    WHEN EXISTS (
--      SELECT 1 FROM dbo.Split(@sSegmentRowId, ',') WHERE items = bd.row_id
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
      WHERE
        RTRIM(LTRIM(t.items)) = RTRIM(LTRIM(l.lr_id))       -- Trip No
       OR RTRIM(LTRIM(t.items)) = RTRIM(LTRIM(fbr.branch_name))    -- Origin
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
      WHERE items = CAST(fbr.row_id AS VARCHAR)
    ) THEN 1
    ELSE 0
  END
)
    AND l.row_id NOT IN (
        SELECT lr_dispatched2lr_head 
        FROM tbl_gdm_details
    );
END;
