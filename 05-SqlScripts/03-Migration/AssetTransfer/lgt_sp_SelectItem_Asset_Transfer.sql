IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectItem_Asset_Transfer') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_SelectItem_Asset_Transfer;
END
GO

-- Exec Example:
--                   lgt_sp_SelectItem_Asset_Transfer 1000, '', '', ''

CREATE PROCEDURE [dbo].[lgt_sp_SelectItem_Asset_Transfer]
(
    @nTopRows INT,
    @sUserSearchText VARCHAR(30) = '%%',
    @sUmbrellaSearchText VARCHAR(30) = '%%',
    @sExcludeRowIds VARCHAR(2000)
)
AS
BEGIN TRY

    DECLARE @sErrMsg NVARCHAR(1000),
            @nErrServ SMALLINT,
            @nErrState SMALLINT,
            @sCustomErrMsg VARCHAR(255) = '';

    IF LTRIM(RTRIM(@sUserSearchText)) = ''
    BEGIN
        SET @sUserSearchText = '%%';
    END

    IF LTRIM(RTRIM(@sUmbrellaSearchText)) = ''
    BEGIN
        SET @sUmbrellaSearchText = '%%';
    END

    ;WITH ItemWith AS (
        SELECT
            itmstr.row_id AS Code,
            itmstr.ITEM_NAME AS Text,
			inv.serial_no AS Inventory_SerialNo,
            elm.elm_ref AS AssigneeType,
            CASE WHEN elm.elm_ref = 'Branch' THEN br.branch_name WHEN elm.elm_ref = 'VEHICLE_ ' THEN vm.rto_no   ELSE NULL   END AS Assignee,

			inv.row_id AS InventoryRowId,
			Invelm.elm_ref AS Inventory_AssigneeType,
			CASE WHEN Invelm.elm_ref = 'Branch' THEN InvAssbrnch.branch_name  WHEN Invelm.elm_ref = 'VEHICLE_ ' THEN InvAssVm.rto_no  ELSE NULL  END AS Inventory_Assignee,

			inv.assigneeType As Inventory_AssigneeType_RowId,
			inv.assignee As Inventory_Assignee_RowId,
				  

            ROW_NUMBER() OVER (
                PARTITION BY itmstr.row_id, itmstr.ITEM_NAME 
                ORDER BY inv.row_id 
            ) AS rn

        FROM TBL_INVENTORY inv WITH (NOLOCK)
        LEFT JOIN TBL_ITEM_PURCHASE itmstr ON itmstr.row_id = inv.stock_det2item_master
        LEFT JOIN TBL_APP_LIST_ELM elm ON elm.row_id = inv.assigneeType
        LEFT JOIN TBL_BRANCH br ON br.row_id = inv.assignee AND elm.elm_ref = 'Branch'
        LEFT JOIN TBL_VEHICLE_MASTER vm ON vm.row_id = inv.assignee AND elm.elm_ref = 'VEHICLE_ '

        LEFT JOIN TBL_APP_LIST_ELM Invelm ON Invelm.row_id = inv.assigneeType

		LEFT JOIN TBL_BRANCH InvAssbrnch ON InvAssbrnch.row_id = inv.assignee AND elm.elm_ref = 'Branch'
        LEFT JOIN TBL_VEHICLE_MASTER InvAssVm ON vm.row_id = inv.assignee AND elm.elm_ref = 'VEHICLE_ '

        WHERE
            itmstr.ITEM_NAME LIKE @sUserSearchText
            AND itmstr.ITEM_NAME LIKE @sUmbrellaSearchText
            AND (ISNULL(@sExcludeRowIds, '') = '' OR CHARINDEX(',' + CAST(itmstr.row_id AS VARCHAR) + ',', ',' + @sExcludeRowIds + ',') = 0)
    )
    SELECT TOP (@nTopRows)
        Code,
        [Text],
		Inventory_SerialNo,
        AssigneeType,
        Assignee,
		InventoryRowId,
		Inventory_AssigneeType,
		Inventory_Assignee,
		Inventory_AssigneeType_RowId,
		Inventory_Assignee_RowId

    FROM ItemWith
    WHERE rn = 1
    ORDER BY Text;

    RETURN;

END TRY
BEGIN CATCH

    SELECT @sErrMsg = ERROR_MESSAGE(),
           @nErrServ = ERROR_SEVERITY(),
           @nErrState = ERROR_STATE();

    RAISERROR (@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;

END CATCH;
GO
