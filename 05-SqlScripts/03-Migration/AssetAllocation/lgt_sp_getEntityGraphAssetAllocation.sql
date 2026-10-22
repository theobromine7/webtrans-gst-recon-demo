
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphAssetAllocation') and type = 'P')
begin
 drop procedure lgt_sp_getEntityGraphAssetAllocation;
end
go

--    lgt_sp_getEntityGraphAssetAllocation  2178 

CREATE PROCEDURE lgt_sp_getEntityGraphAssetAllocation
(
    @nEntityRowId INT 
)

AS
BEGIN
 --   SELECT
 --     issueh.row_id,
	--  issueh.issue_no,
	--  issueh.issue_dt,
	--  issueh.issue_2branch AS IssueBranch_Code,
	--  (SELECT isebrnch.branch_name FROM TBL_BRANCH isebrnch WITH (NOLOCK) WHERE isebrnch.row_id = issueh.issue_2branch) AS IssueBranch_Text,
	--  issue_2contact AS IssueContact_Code,
	--  (SELECT isecnt.fname FROM TBL_CONTACT isecnt WITH (NOLOCK) WHERE isecnt.row_id = issueh.issue_2contact) AS IssueContact_Text,
	--  issueh.issue_created2branch AS IssueCreatedBranch_Code,
	--  (SELECT cretbranch.branch_name FROM TBL_BRANCH cretbranch WITH (NOLOCK) WHERE cretbranch.row_id = issueh.issue_created2branch) AS IssueCreatedBranch_Text,
	--  issueh.CreatedBy AS CreatedBy_Code,
	--  (SELECT usr.login_id FROM TBL_USER usr WITH (NOLOCK) WHERE usr.row_id = issueh.CreatedBy) AS CreatedBy_Text,
	--    issueh.assigneeType AS IssueDetToAppList_Code,
 --  (SELECT applst.[name] FROM TBL_APP_LIST_ELM applst WITH (NOLOCK) WHERE applst.row_id = issueh.assigneeType ) AS IssueDetToAppList_Text,
 --  issueh.assignee AS AssignTo_Code,
 --  COALESCE(brnch.branch_name, vmst.rto_no) AS AssignTo_Text

 --  FROM
 --     TBL_ISSUE_HEAD issueh WITH (NOLOCK) 
	--LEFT JOIN TBL_BRANCH brnch ON brnch.row_id = issueh.assignee
 --   LEFT JOIN TBL_VEHICLE_MASTER vmst WITH (NOLOCK) ON vmst.row_id = issueh.assignee
 --  WHERE
 --       issueh.row_id = @nEntityRowId;

 DECLARE @BranchRowId INT = dbo.rwf_fn_getAppListElmRowId('LIST_ITEM', 'BRANCH');
DECLARE @EmployeeRowId INT = dbo.rwf_fn_getAppListElmRowId('LIST_ITEM', 'EMPLOYEE');
DECLARE @VehicleRowId INT = dbo.rwf_fn_getAppListElmRowId('LIST_ITEM', 'VEHICLE');

SELECT
      issueh.row_id,
	  issueh.issue_no,
	  issueh.issue_dt,
	  issueh.remark,
	  issueh.issue_2branch AS IssueBranch_Code,
	  (SELECT isebrnch.branch_name FROM TBL_BRANCH isebrnch WITH (NOLOCK) WHERE isebrnch.row_id = issueh.issue_2branch) AS IssueBranch_Text,
	  issue_2contact AS IssueContact_Code,
	  (SELECT isecnt.fname FROM TBL_CONTACT isecnt WITH (NOLOCK) WHERE isecnt.row_id = issueh.issue_2contact) AS IssueContact_Text,
	  issueh.issue_created2branch AS IssueCreatedBranch_Code,
	  (SELECT cretbranch.branch_name FROM TBL_BRANCH cretbranch WITH (NOLOCK) WHERE cretbranch.row_id = issueh.issue_created2branch) AS IssueCreatedBranch_Text,
	  issueh.CreatedBy AS CreatedBy_Code,
	  (SELECT usr.login_id FROM TBL_USER usr WITH (NOLOCK) WHERE usr.row_id = issueh.CreatedBy) AS CreatedBy_Text,
	  issueh.assigneeType AS IssueDetToAppList_Code,
      (SELECT applst.[name] FROM TBL_APP_LIST_ELM applst WITH (NOLOCK) WHERE applst.row_id = issueh.assigneeType) AS IssueDetToAppList_Text,
      issueh.assignee AS AssignTo_Code,
      CASE issueh.assigneeType
          WHEN @BranchRowId THEN
              (SELECT brnch.branch_name FROM TBL_BRANCH brnch WITH (NOLOCK) WHERE brnch.row_id = issueh.assignee)
          WHEN @EmployeeRowId THEN
              (SELECT emp.name FROM tbl_employee_master emp WITH (NOLOCK) WHERE emp.row_id = issueh.assignee)
          WHEN @VehicleRowId THEN
              (SELECT vmst.rto_no FROM TBL_VEHICLE_MASTER vmst WITH (NOLOCK) WHERE vmst.row_id = issueh.assignee)
          ELSE NULL
      END AS AssignTo_Text
   FROM
      TBL_ISSUE_HEAD issueh WITH (NOLOCK)
   WHERE
        issueh.row_id = @nEntityRowId;
		--					
   select 
   issueDet.row_id,
   issueDet.category,
   issueDet.item_name,
   issueDet.unit,
   issueDet.qty,  
   issueDet.issue_det2issue_head AS ParentRowId,

   --issueDet.issue_det2item_master AS IssueDetToItemMaster_Code,
   --(SELECT itmstr.ITEM_NAME FROM TBL_ITEM_PURCHASE itmstr WITH (NOLOCK) WHERE itmstr.row_id = issueDet.issue_det2item_master ) AS IssueDetToItemMaster_Text,

    issueDet.issue_det2item_master AS IssueDetToItemMaster_Code,
    itm.ITEM_NAME AS IssueDetToItemMaster_Text,

   issueDet.iisue_det2challen_head AS ChallenId_Code,
   (SELECT chalhed.challen_id FROM TBL_CHALLEN_HEAD chalhed WITH (NOLOCK) WHERE chalhed.row_id = issueDet.iisue_det2challen_head ) AS ChallenId_Text,

   issueDet.iissue_det2category_head AS CategoryName_Code,
   (SELECT catmstr.category_name FROM TBL_CATEGORY_MASTER catmstr WITH (NOLOCK) WHERE catmstr.row_id = issueDet.iissue_det2category_head ) AS CategoryName_Text,

   issueDet.issue_start,
   issueDet.issu_end,
   issueDet.km,
   issueDet.amount,  
   issueDet.issue_det2issue_vehiclemaster AS IssueDetailToVehicleMaster_Code,
   (SELECT vehmstr.rto_no FROM TBL_VEHICLE_MASTER vehmstr WITH (NOLOCK) WHERE vehmstr.row_id = issueDet.issue_det2issue_vehiclemaster ) AS IssueDetailToVehicleMaster_Text,
   issueDet.issue_det2issue_contact AS IssueContact_Code,
   (SELECT cont.fname FROM TBL_CONTACT cont WITH (NOLOCK) WHERE cont.row_id = issueDet.issue_det2issue_contact ) AS IssueContact_Text,
   issueDet.issue_det2issue_branch AS IssueBranch_Code,
   (SELECT bnch.branch_name FROM TBL_BRANCH bnch WITH (NOLOCK) WHERE bnch.row_id = issueDet.issue_det2issue_branch ) AS IssueBranch_Text,
   issueDet.issue_det2stock_detail AS StockDetails_Code,
   (SELECT stckdet.stock_quantity FROM TBL_STOCK_DETAIL stckdet WITH (NOLOCK) WHERE stckdet.row_id = issueDet.issue_det2stock_detail ) AS StockDetails_Text,
    issueDet.issue_det2cost_centers AS CostCentersRowId_Code,
   (SELECT costdet.name FROM TBL_COST_CENTERS costdet WITH (NOLOCK) WHERE costdet.row_id = issueDet.issue_det2cost_centers ) AS CostCentersRowId_Text,
   -- Corrected logic for AssignTo_Text
		issueDet.serialNo
    FROM
        TBL_ISSUE_DETAIL issueDet
		LEFT JOIN TBL_INVENTORY inv
    ON inv.row_id = issueDet.issue_det2item_master

LEFT JOIN TBL_ITEM_PURCHASE itm
    ON itm.row_id = inv.stock_det2item_master

   
    WHERE
        issueDet.issue_det2issue_head = @nEntityRowId;

END





