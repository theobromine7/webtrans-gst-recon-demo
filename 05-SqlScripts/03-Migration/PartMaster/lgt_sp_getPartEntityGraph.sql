--lgt_sp_getPartEntityGraph  805308417
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getPartEntityGraph' and type = 'P')
begin
   drop procedure lgt_sp_getPartEntityGraph;
end

go
  create PROCEDURE lgt_sp_getPartEntityGraph
    @nEntityRowId INT

AS
BEGIN
    -- Fetch part master details
    SELECT 
        i.row_id, 
        i.shortname, 
        i.remarks, 
        i.itemname, 
        i.item2category AS ItemCategory_Code,
		 (select category_name from TBL_CATEGORY_MASTER with(nolock) where row_id = i.item2category) as ItemCategory_Text,
       i.itemcategorytype,
	   i.model_no,
	  i.Make,
	   i.item2hsn_head as hsn_Code,
	    (select hsn_no from TBL_HSN_HEAD with(nolock) where row_id = i.item2hsn_head) as hsn_Text,
	   --i.IsNonGSTItem,
	   i.is_gst_exempted,
	   i.new_master_row_id,
	   i.HSN_CODE ,
	   i.IsCapitalItem,
	   i.item_nature as ItemNature_Code,
	    (select item_nature from TBL_APP_LIST with(nolock) where row_id = i.item_nature) as ItemNature_Text,
	    i.status2app_elm as Status_Code,
	   (select name from tbl_app_list_elm a with(nolock) where a.row_id = i.status2app_elm) as Status_Text

    FROM TBL_ITEM_MASTER i
    WHERE i.row_id = @nEntityRowId;

   
END;
GO








