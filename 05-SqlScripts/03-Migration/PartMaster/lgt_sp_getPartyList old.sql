-- lgt_sp_getPartList '','',268436333,268435552,'%',''
ALter PROCEDURE lgt_sp_getPartList (
 @FromDate DATE = null,                                                                                                                        
 @ToDate DATE = null,   
 @nLoginBranch INT,  
 @nLoginUser int , 
 @sUmbrellaSearchText VARCHAR(30) ,   
 @lIsShowOpenReceiptList BIT = null
)
AS
BEGIN

  SELECT TOP 1000 
    itm.row_id AS RowId,
    isnull(itm.itemname,'') AS [Item name],
    isnull(itm.shortname,'') AS [Short name],
	isnull(itm.Make,'') AS Make,
	isnull(itm.model_no,'') AS Model,
	isnull(itm.item2category,'') AS [Category Name],
	isnull(itm.HSN_CODE,'') AS HNC,
	isnull(itm.is_gst_exempted,'') AS [Is Gst Exempted],
	 isnull(itm.remarks,'') AS Remarks
  FROM TBL_ITEM_MASTER itm
  left JOIN TBL_CATEGORY_MASTER cm with (nolock) ON itm.item2category = itm.row_id
  WHERE (itm.itemname LIKE '%' + @sUmbrellaSearchText + '%')


  -- Add more OR conditions for other searchable columns if needed
  ORDER BY itm.row_id DESC;
END;



GO


