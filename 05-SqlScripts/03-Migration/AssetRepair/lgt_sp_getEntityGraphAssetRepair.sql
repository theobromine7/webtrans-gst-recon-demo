
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphAssetRepair') and type = 'P')
begin
 drop procedure lgt_sp_getEntityGraphAssetRepair;
end
go

--    lgt_sp_getEntityGraphAssetRepair  2141    

CREATE PROCEDURE lgt_sp_getEntityGraphAssetRepair
(
    @nEntityRowId INT 
)

AS
BEGIN
    SELECT
        RHD.row_id,
	    RHD.repair_issue_no,
		RHD.repair_issue_dt,
		RHD.repair_iss_vendor2bus_cust  AS RepairIssVendor2BusCust_Code,
		isnull(BC.cust_name,'')  AS  RepairIssVendor2BusCust_Text,
		RHD.remarks,
		RHD.status2_app_list AS Status_Code,
        al1.name AS Status_Text,
		RHD.IsFinal,
		case 
	       when RHD.IsFinal=1 then 1 else 0 end 
	       as IsDisable,

      RHD.createdBy as CreatedBy_Code,
	  u.login_id as CreatedBy_Text,
	  RHD.updatedBy as UpdatedBy_Code,
	  ui.login_id as UpdatedBy_Text,
	  RHD.asseterepair2jobcard as JobCardNo_Code,
	  jh.job_no as JobCardNo_Text


	
   FROM
      TBL_REPAIR_ISSUE_HEAD RHD 

     left JOIN TBL_BUS_CUST BC WITH (NOLOCK)  on BC.row_id = RHD.repair_iss_vendor2bus_cust
	 LEFT JOIN TBL_APP_LIST_ELM al1 WITH (NOLOCK) ON al1.row_id = RHD.status2_app_list
	 left join TBL_USER u WITH (NOLOCK) ON  u.row_id=RHD.createdBy
	 left join TBL_USER ui WITH (NOLOCK) ON  ui.row_id=RHD.updatedBy
     left join TBL_JOBCARD_HEAD jh WITH (NOLOCK) ON  jh.row_id=RHD.asseterepair2jobcard


   WHERE
        RHD.row_id = @nEntityRowId;


	SELECT 
        RDT.row_id,
		RDT.row_id2repairIssueHead ,
		RDT.category  AS Category_Code,
		CATM.category_name AS  Category_Text,		
		RDT.repair_iss2item_master AS RepairIss2ItemMaster_Code,
		ITM.ITEM_NAME AS RepairIss2ItemMaster_Text,
		RDT.quantity,
		RDT.running_km
	
   FROM
		 TBL_REPAIR_ISSUE_DETAIL RDT 


	 LEFT JOIN TBL_CATEGORY_MASTER CATM WITH (NOLOCK)  on CATM.row_id = RDT.category
	 LEFT JOIN TBL_ITEM_PURCHASE ITM WITH (NOLOCK)  on ITM.row_id = RDT.repair_iss2item_master
	 --LEFT JOIN TBL_INVENTORY INV
  --  ON INV.row_id = RDT.repair_iss2item_master

--LEFT JOIN TBL_ITEM_PURCHASE ITM
--    ON ITM.row_id = INV.stock_det2Purchase_master

   WHERE
        RDT.row_id2repairIssueHead = @nEntityRowId;


END





