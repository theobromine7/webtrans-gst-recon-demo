IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectItem_Asset_Allocation') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_SelectItem_Asset_Allocation;
END
GO
 --      lgt_sp_SelectItem_Asset_Allocation   200,'%','','',805308383

CREATE PROCEDURE [dbo].[lgt_sp_SelectItem_Asset_Allocation]
(

	@nTopRows int,                  
	@sUserSearchText varchar(30)='%',                  
	@sUmbrellaSearchText varchar(30)='%',                  
	@sExcludeRowIds varchar(2000),
	@sSelectedCategoryId INT
-- , @sLoginBranchRowId int 
)
AS
BEGIN TRY
    -- Error handling variables
    declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';   
            
    -- Fix empty search text
    IF (@sUserSearchText = '' OR @sUserSearchText IS NULL)
    SET @sUserSearchText = '%';

SELECT distinct TOP (@nTopRows)
    itmstr.row_id AS Code,
    itmstr.ITEM_NAME AS Text,
	itmstr.ITEM_CATEGORY_ID AS CategoryName_Code,
        CATM.category_name AS Category_Text,inv.serial_no as SerialNo
   -- ISNULL(SUM(inv.quantity), 0) AS AvlQuantity
FROM
    TBL_ITEM_PURCHASE itmstr WITH (NOLOCK)
LEFT JOIN tbl_inventory inv ON itmstr.row_id = inv.stock_det2item_master
INNER JOIN TBL_CATEGORY_MASTER CATM WITH (NOLOCK) ON CATM.row_id = itmstr.ITEM_CATEGORY_ID
WHERE
    itmstr.ITEM_NAME LIKE @sUserSearchText
	AND(@sSelectedCategoryId IS NULL OR @sSelectedCategoryId = -1 OR itmstr.ITEM_CATEGORY_ID =@sSelectedCategoryId)
   -- AND itmstr.ITEM_CATEGORY_ID = @sSelectedCategoryId
GROUP BY
    itmstr.row_id,CATM.category_name,
    itmstr.ITEM_NAME,itmstr.ITEM_CATEGORY_ID,inv.serial_no
ORDER BY
    itmstr.ITEM_NAME;


    RETURN; -- Normal exit

END TRY
BEGIN CATCH
    -- Error capture and re-raise
    SELECT @sErrMsg = ERROR_MESSAGE(),
           @nErrServ = ERROR_SEVERITY(),
           @nErrState = ERROR_STATE();

    RAISERROR (@sErrMsg, @nErrServ, @nErrState) WITH NOWAIT;
END CATCH;
GO