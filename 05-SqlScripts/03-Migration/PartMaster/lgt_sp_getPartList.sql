-- lgt_sp_getPartList '','',268436333,268435552,'%',''

if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getPartList' and type = 'P')
begin
   drop procedure lgt_sp_getPartList;
end

go
create PROCEDURE lgt_sp_getPartList (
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
  	isnull(cm.category_name,'') AS [Category Name],
	isnull(itm.Make,'') AS Make,
	isnull(itm.model_no,'') AS Model,
	--isnull(itm.item2hsn_head,'') AS HNC,
	--isnull(itm.is_gst_exempted,'') AS [Is Gst Exempted],
	 isnull(itm.remarks,'') AS Remarks
  FROM TBL_ITEM_MASTER itm
  left JOIN TBL_CATEGORY_MASTER cm with (nolock) ON itm.item2category = cm.row_id
 


  WHERE (itm.itemname LIKE '%' + @sUmbrellaSearchText + '%')


  -- Add more OR conditions for other searchable columns if needed
  ORDER BY itm.row_id DESC;
END;
GO



