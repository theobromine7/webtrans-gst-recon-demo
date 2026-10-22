
--EXEC lgt_sp_getViewListForAssetRepair NULL, NULL,268436333,268435552,'%',1;
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getViewListForAssetRepair') and type = 'P')
begin
 drop procedure lgt_sp_getViewListForAssetRepair;
end
go

CREATE PROCEDURE lgt_sp_getViewListForAssetRepair
(
    @FromDate DATETIME,
    @ToDate DATETIME,
    @nLoginBranch INT,
    @nLoginUser INT = 0,
    @sUmbrellaSearchText VARCHAR(30),
    @lIsShowOpenGrnList BIT  

)
AS
BEGIN

    SELECT TOP 1000
        RH.row_id,
        ISNULL(RH.repair_issue_no, '') AS [Repair Issue Number],
        RH.repair_issue_dt AS [Repair Issue Date],
        ISNULL(BC.cust_name, '') AS [Vendor],
        ISNULL(RH.remarks, '') AS Remarks,
		RH.status2_app_list,
		ISNULL(tp.name, '') AS [Status],
        ISNULL(
        (
            SELECT STRING_AGG(CATM.category_name, ', ')
            FROM TBL_REPAIR_ISSUE_DETAIL RD1
            LEFT JOIN TBL_CATEGORY_MASTER CATM
                ON CATM.row_id = RD1.category
            WHERE RD1.row_id2repairIssueHead = RH.row_id
        ), '') AS Category,

        ISNULL(
        (
            SELECT STRING_AGG(ITM.ITEM_NAME, ', ')
            FROM TBL_REPAIR_ISSUE_DETAIL RD1
            LEFT JOIN TBL_ITEM_PURCHASE ITM
                ON ITM.row_id = RD1.repair_iss2item_master
            WHERE RD1.row_id2repairIssueHead = RH.row_id
        ), '') AS Item,

        ISNULL(
        (
            SELECT STRING_AGG(CAST(RD1.quantity AS VARCHAR(20)), ', ')
            FROM TBL_REPAIR_ISSUE_DETAIL RD1
            WHERE RD1.row_id2repairIssueHead = RH.row_id
        ), '') AS Quantity,

        ISNULL(
        (
            SELECT STRING_AGG(CAST(RD1.running_km AS VARCHAR(20)), ', ')
            FROM TBL_REPAIR_ISSUE_DETAIL RD1
            WHERE RD1.row_id2repairIssueHead = RH.row_id
        ), '') AS KMS,
CASE
    WHEN EXISTS (
        SELECT 1
        FROM TBL_REPAIR_RECEIVE_HEAD RRH
        WHERE RRH.row_id2repair_issue_head = RH.row_id
    )
    THEN 1
    ELSE 0
END AS isreceivecreated
    FROM TBL_REPAIR_ISSUE_HEAD RH
    LEFT JOIN TBL_BUS_CUST BC WITH (NOLOCK) ON RH.repair_iss_vendor2bus_cust = BC.row_id
	left join TBL_APP_LIST_ELM tp WITH (NOLOCK) ON RH.status2_app_list =tp.row_id
	 
    WHERE
        (
            RH.repair_issue_no LIKE @sUmbrellaSearchText
            OR BC.cust_name LIKE @sUmbrellaSearchText
        )
        AND RH.createdByBranch = @nLoginBranch
        AND (
            @FromDate IS NULL
            OR RH.repair_issue_dt >= CAST(@FromDate AS DATE)
        )
        AND (
            @ToDate IS NULL
            OR RH.repair_issue_dt <= CAST(@ToDate AS DATE)
        )


		--AND (
  --          (@lIsShowOpenGrnList = 1 AND RH.IsFinal = 0) OR
  --          (@lIsShowOpenGrnList = 0 AND RH.IsFinal = 1) OR
  --          (@lIsShowOpenGrnList IS NULL)
  --      )
--  AND
--(
--    @lIsShowOpenGrnList = 1
--    OR
--    (@lIsShowOpenGrnList = 0 AND RH.IsFinal = 1)
--)


--AND
--(
--    (@lIsShowOpenGrnList = 1
--        AND RH.status2_app_list <> 999539158)     -- Not Closed

--    OR

--    (@lIsShowOpenGrnList = 0
--        AND RH.status2_app_list = 999539158)      -- Closed
--)

AND
(
    (@lIsShowOpenGrnList = 1
        AND ISNULL(tp.name, '') <> 'Closed')

    OR

    (@lIsShowOpenGrnList = 0
        AND ISNULL(tp.name, '') = 'Closed')
)
    ORDER BY RH.row_id DESC;

END
GO














