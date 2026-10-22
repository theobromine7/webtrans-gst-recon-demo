
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphAssetTransfer') and type = 'P')
begin
 drop procedure lgt_sp_getEntityGraphAssetTransfer;
end
go

--    lgt_sp_getEntityGraphAssetTransfer 2031

CREATE PROCEDURE lgt_sp_getEntityGraphAssetTransfer
(
    @nEntityRowId INT 
)

AS
BEGIN
    SELECT
      ehead.row_id,
	  ehead.exchange_no,
	  ehead.ex_created_date,
	  ehead.exchanged_qty,
	  ehead.frm_km,
	  ehead.to_km,
	  ehead.remarks,
	  ehead.exchange_head2item_master AS ExchangeHeadToItemMaster_Code,
	  (SELECT imastr.ITEM_NAME FROM TBL_ITEM_PURCHASE imastr WITH (NOLOCK) WHERE imastr.row_id = ehead.exchange_head2item_master) AS ExchangeHeadToItemMaster_Text,
	  ehead.exchange_headfrm2vehicle_master AS FromVehicleMaster_Code,
	  (SELECT vehmastr.rto_no FROM TBL_VEHICLE_MASTER vehmastr WITH (NOLOCK) WHERE vehmastr.row_id = ehead.exchange_headfrm2vehicle_master) AS FromVehicleMaster_Text,
	  ehead.exchange_headfrm2branch AS FromBranch_Code,
	  (SELECT frmbrch.branch_name FROM TBL_BRANCH frmbrch WITH (NOLOCK) WHERE frmbrch.row_id = ehead.exchange_headfrm2branch) AS FromBranch_Text,
	  ehead.exchange_headfrm2contact AS FromContact_Code,
	  (SELECT cont.fname FROM TBL_CONTACT cont WITH (NOLOCK) WHERE cont.row_id = ehead.exchange_headfrm2contact) AS FromContact_Text,
	  ehead.exchange_headto2vehicle_master AS ToVehicleMaster_Code,
	  (SELECT toveh.rto_no FROM TBL_VEHICLE_MASTER toveh WITH (NOLOCK) WHERE toveh.row_id = ehead.exchange_headto2vehicle_master) AS ToVehicleMaster_Text,
	  ehead.exchange_headto2branch AS ToBranch_Code,
	  (SELECT tobrch.branch_name FROM TBL_BRANCH tobrch WITH (NOLOCK) WHERE tobrch.row_id = ehead.exchange_headto2branch) AS ToBranch_Text,
	  ehead.exchange_headto2contact AS ToContact_Code,
	  (SELECT cont.fname FROM TBL_CONTACT cont WITH (NOLOCK) WHERE cont.row_id = ehead.exchange_headto2contact) AS ToContact_Text,
	  ehead.exchange_head2issue_details AS IssueDetailsRowId_Code,
	  (SELECT isuDet.category FROM TBL_ISSUE_DETAIL isuDet WITH (NOLOCK) WHERE isuDet.row_id = ehead.exchange_head2issue_details) AS IssueDetailsRowId_Text,
	  ehead.assigneeType AS AssigneeType_Code,
	  (SELECT elm.elm_ref FROM TBL_APP_LIST_ELM elm WITH (NOLOCK) WHERE elm.row_id = ehead.assigneeType) AS AssigneeType_Text,

	   ehead.assignee AS AssignTo_Code,
        CASE
          
            WHEN EXISTS (SELECT 1 FROM TBL_BRANCH brn WITH (NOLOCK) WHERE brn.row_id = ehead.assignee)
                THEN (SELECT brn.branch_name FROM TBL_BRANCH brn WITH (NOLOCK) WHERE brn.row_id = ehead.assignee)
  
            WHEN EXISTS (SELECT 1 FROM TBL_VEHICLE_MASTER vm WITH (NOLOCK) WHERE vm.row_id = ehead.assignee)
                THEN (SELECT vm.rto_no FROM TBL_VEHICLE_MASTER vm WITH (NOLOCK) WHERE vm.row_id = ehead.assignee)
            ELSE NULL
        END AS AssignTo_Text,
        ehead.inventoryAssigneeType AS InventoryAssigneeType_Code,
        (SELECT elm.elm_ref FROM TBL_APP_LIST_ELM elm WITH (NOLOCK) WHERE elm.row_id = ehead.inventoryAssigneeType) AS InventoryAssigneeType_Text,

        ehead.inventoryAssignee AS InventoryAssignee_Code,
        CASE
        
            WHEN EXISTS (SELECT 1 FROM TBL_BRANCH brn WITH (NOLOCK) WHERE brn.row_id = ehead.inventoryAssignee)
                THEN (SELECT brn.branch_name FROM TBL_BRANCH brn WITH (NOLOCK) WHERE brn.row_id = ehead.inventoryAssignee)

            WHEN EXISTS (SELECT 1 FROM TBL_VEHICLE_MASTER vm WITH (NOLOCK) WHERE vm.row_id = ehead.inventoryAssignee)
                THEN (SELECT vm.rto_no FROM TBL_VEHICLE_MASTER vm WITH (NOLOCK) WHERE vm.row_id = ehead.inventoryAssignee)
            ELSE NULL
        END AS InventoryAssignee_Text,
        ehead.inventorySerial_no
		,ehead.exchange_head2inventory 

   FROM
      TBL_EXCHANGE_HEAD ehead WITH (NOLOCK) 
   WHERE
        ehead.row_id = @nEntityRowId;
END









