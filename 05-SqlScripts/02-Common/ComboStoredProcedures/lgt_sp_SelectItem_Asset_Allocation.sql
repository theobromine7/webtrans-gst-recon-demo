IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectItem_Asset_Allocation') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_SelectItem_Asset_Allocation;
END
GO
 --      lgt_sp_SelectItem_Asset_Allocation   200,'%','','',805308391

CREATE PROCEDURE [dbo].[lgt_sp_SelectItem_Asset_Allocation]
(

	@nTopRows int,                  
	@sUserSearchText varchar(30)='%',                  
	@sUmbrellaSearchText varchar(30)='%',                  
	@sExcludeRowIds varchar(2000),
	@sSelectedCategoryId INT
 , @exclude varchar(2000)=''
)
AS
BEGIN TRY
    -- Error handling variables
    declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = ''; 
	
	 -- Get IN_STOCK App List Element Row Id
    DECLARE @InStock INT;
    SET @InStock = dbo.rwf_fn_getAppListElmRowId('REQUISITION_STOCK_STATUS','IN_STOCK');
            
    -- Fix empty search text
    IF (@sUserSearchText = '' OR @sUserSearchText IS NULL)
    SET @sUserSearchText = '%';



SELECT TOP (@nTopRows)
       inv.row_id AS Code,                  
       itmstr.ITEM_NAME AS Text,
       itmstr.ITEM_CATEGORY_ID AS CategoryName_Code,
       CATM.category_name AS Category_Text,
       inv.serial_no AS SerialNo,
       inv.model_no AS ModelNo,
       inv.brand_name AS BrandName
FROM TBL_INVENTORY inv WITH (NOLOCK)
INNER JOIN TBL_ITEM_PURCHASE itmstr
    ON inv.stock_det2item_master = itmstr.row_id
INNER JOIN TBL_CATEGORY_MASTER CATM
    ON CATM.row_id = itmstr.ITEM_CATEGORY_ID
WHERE itmstr.ITEM_NAME LIKE @sUserSearchText
  AND (@sSelectedCategoryId IS NULL
       OR @sSelectedCategoryId = -1
       OR itmstr.ITEM_CATEGORY_ID = @sSelectedCategoryId)
  AND EXISTS
  (
      SELECT 1
      FROM TBL_APP_LIST_ELM ale
      WHERE ale.row_id = itmstr.ITEM_NATURE
        AND ale.ELM_REF = 'ASSET'
  )
  AND inv.serial_no IS NOT NULL
   --AND inv.stock_status2app_list_elm = 999539116      -- Only In Stock items
  AND
(
    ISNULL(@exclude, '') = ''
    OR inv.row_id NOT IN
    (
        SELECT TRY_CAST(value AS BIGINT)
        FROM STRING_SPLIT(@exclude, ',')
    )
)
ORDER BY itmstr.ITEM_NAME, inv.serial_no;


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