
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectItem_ForManageAsset') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_SelectItem_ForManageAsset;
END
GO
 --      lgt_sp_SelectItem_ForManageAsset   200,'%','','',805308383

CREATE PROCEDURE [dbo].[lgt_sp_SelectItem_ForManageAsset]
(

	@nTopRows int,                  
	@sUserSearchText varchar(30)='%',                  
	@sUmbrellaSearchText varchar(30)='%',                  
	@sExcludeRowIds varchar(2000),
	@sSelectedCategoryId INT=0
-- , @sLoginBranchRowId int 
)
AS
BEGIN TRY
    -- Error handling variables
    declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';   
            
    -- Fix empty search text
    IF (@sUserSearchText = '' OR @sUserSearchText IS NULL)
    SET @sUserSearchText = '%';

SELECT TOP (@nTopRows)
    itmstr.row_id AS Code,
    itmstr.ITEM_NAME AS Text
   -- ISNULL(SUM(inv.quantity), 0) AS AvlQuantity
FROM
    TBL_ITEM_PURCHASE itmstr WITH (NOLOCK)
LEFT JOIN tbl_inventory inv ON itmstr.row_id = inv.stock_det2item_master
WHERE
    itmstr.ITEM_NAME LIKE @sUserSearchText
    AND ( @sSelectedCategoryId = 0 
        OR itmstr.ITEM_CATEGORY_ID = @sSelectedCategoryId
    )
GROUP BY
    itmstr.row_id,
    itmstr.ITEM_NAME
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