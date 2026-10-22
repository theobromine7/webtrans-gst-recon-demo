--EXEC lgt_sp_SelectAssetRepairNo_Details_RR 100, '', '', 2002;

IF EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE name = 'lgt_sp_SelectAssetRepairNo_Details_RR'
      AND type = 'P'
)
DROP PROCEDURE lgt_sp_SelectAssetRepairNo_Details_RR;
GO

CREATE PROCEDURE lgt_sp_SelectAssetRepairNo_Details_RR
(
    @nTopRows INT,
    @sUserSearchText VARCHAR(30),
    @sExcludeRowIds VARCHAR(2000),
    @nARHeadRowId INT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        PH.row_id AS ARHeadRowId,
        PD.row_id AS ARDetailRowId,
        PD.repair_iss2item_master AS ItemId_Code,
        IM.ITEM_NAME AS ItemId_Text,
		PD.quantity as ARQty,
		pd.row_id as row_id2repair_issue_details
    FROM TBL_REPAIR_ISSUE_HEAD PH WITH (NOLOCK)
    INNER JOIN TBL_REPAIR_ISSUE_DETAIL PD WITH (NOLOCK)
        ON PH.row_id = PD.row_id2repairIssueHead
    LEFT JOIN TBL_ITEM_PURCHASE IM WITH (NOLOCK)
        ON IM.row_id = PD.repair_iss2item_master
	--LEFT JOIN TBL_INVENTORY INV WITH (NOLOCK)
--    ON INV.row_id = PD.repair_iss2item_master
--LEFT JOIN TBL_ITEM_PURCHASE IM WITH (NOLOCK)
--    ON IM.row_id = INV.stock_det2Purchase_master
    WHERE PH.row_id = @nARHeadRowId;
END
GO


