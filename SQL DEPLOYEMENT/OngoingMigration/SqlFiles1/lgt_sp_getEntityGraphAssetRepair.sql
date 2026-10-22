
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphAssetRepair') and type = 'P')
begin
 drop procedure lgt_sp_getEntityGraphAssetRepair;
end
go

--    lgt_sp_getEntityGraphAssetRepair  2007    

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
		RHD.remarks
	
   FROM
      TBL_REPAIR_ISSUE_HEAD RHD 

     left JOIN TBL_BUS_CUST BC WITH (NOLOCK)  on BC.row_id = RHD.repair_iss_vendor2bus_cust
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

   WHERE
        RDT.row_id2repairIssueHead = @nEntityRowId;


END





