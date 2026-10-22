
--   lgt_sp_getViewListForAssetRepair  '','',268436333,268435552,'%'

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getViewListForAssetRepair') and type = 'P')
begin
 drop procedure lgt_sp_getViewListForAssetRepair;
end
go

create PROCEDURE lgt_sp_getViewListForAssetRepair (
 
    @FromDate datetime,
	@ToDate datetime,
	@nLoginBranch INT , 
    @nLoginUser INT = 0, 
    @sUmbrellaSearchText VARCHAR(30)

)
AS
BEGIN
  SELECT TOP 1000 

    RH.row_id,
	isnull(RH.repair_issue_no,'') AS 'Repair Issue Number',
	isnull(RH.repair_issue_dt,'') AS' Repair Issue Date',	
	isnull(BC.cust_name,'') AS 'Vendor',
	isnull(RH.remarks,'') AS Remarks,
	--isnull(RD.category,'') AS Category,
	isnull (CATM.category_name,'') AS  Category,
	isnull(ITM.ITEM_NAME,'') AS Item,
	isnull(RD.quantity,'') AS Quantity,
	isnull(RD.running_km,'') AS KMS

  FROM TBL_REPAIR_ISSUE_HEAD RH 

    LEFT JOIN TBL_BUS_CUST BC with (nolock) ON RH.repair_iss_vendor2bus_cust = BC.row_id
	LEFT JOIN TBL_REPAIR_ISSUE_DETAIL RD with (nolock) ON RD.row_id2repairIssueHead = RH.row_id
	LEFT JOIN TBL_ITEM_PURCHASE ITM WITH (NOLOCK)  on ITM.row_id = RD.repair_iss2item_master
	LEFT JOIN TBL_CATEGORY_MASTER CATM WITH (NOLOCK)  on CATM.row_id =RD.category


  WHERE 
 
   1 = CASE  
            WHEN RH.repair_issue_no LIKE @sUmbrellaSearchText THEN 1  
            WHEN bc.cust_name LIKE @sUmbrellaSearchText THEN 1  
            ELSE 0  
        END
		and  RH.createdByBranch = @nLoginBranch
		AND (ISNULL(NULLIF(@FromDate, ''), NULL) IS NULL OR RH.repair_issue_dt >= CAST(@FromDate AS DATE))
  AND 
  (ISNULL(NULLIF(@ToDate, ''), NULL) IS NULL OR RH.repair_issue_dt <= CAST(@ToDate AS DATE))
       
    ORDER BY RH.row_id DESC;
END;




















