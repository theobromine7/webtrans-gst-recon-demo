IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE name = 'lgt_sp_SelectAssetRepairNo_Head_RR' --lgt_sp_SelectAssetRepairNo_Head_RR 200,'%%','%%',1

      AND type = 'P'
)
DROP PROCEDURE lgt_sp_SelectAssetRepairNo_Head_RR;
GO
CREATE PROCEDURE lgt_sp_SelectAssetRepairNo_Head_RR
(
    @nTopRows INT,
    @sUserSearchText VARCHAR(30),
    @sUmbrellaSearchText VARCHAR(30),
    @sExcludeRowIds VARCHAR(2000),
    @nARHeadRowId INT = NULL
)
AS
BEGIN
    SET NOCOUNT ON; 
    SELECT DISTINCT TOP (@nTopRows)
        RH.row_id               AS Code,
        RH.repair_issue_no            AS Text,
	    RH.repair_iss_vendor2bus_cust AS Party_Code,
	    BC.cust_name AS Party_Text
    FROM TBL_REPAIR_ISSUE_HEAD RH WITH (NOLOCK)
	  left JOIN TBL_BUS_CUST BC with (nolock) on BC.row_id = RH.repair_iss_vendor2bus_cust 

      --WHERE RH.status2_app_list = 999539051
	  INNER JOIN TBL_APP_LIST_ELM ALE WITH (NOLOCK)
    ON ALE.row_id = RH.status2_app_list
   AND ALE.elm_ref = 'APPROVED'
	  AND NOT EXISTS
     (
      SELECT 1
      FROM TBL_REPAIR_RECEIVE_HEAD RR WITH (NOLOCK)
      WHERE RR.row_id2repair_issue_head = RH.row_id
     )
 
    --AND RH.row_id = @nARHeadRowId

	AND
(
    @nARHeadRowId IS NULL
    OR RH.row_id = @nARHeadRowId
)
    ORDER BY RH.repair_issue_no DESC;
END;
GO
