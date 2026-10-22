if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getPurchaseEntityGraph' and type = 'P')
begin
-- lgt_sp_getPurchaseEntityGraph 2086
   drop procedure lgt_sp_getPurchaseEntityGraph;
end

go
create PROCEDURE lgt_sp_getPurchaseEntityGraph  
    @nEntityRowId INT

AS
BEGIN
    -- Fetch Purchase master details
    SELECT 
        p.ROW_ID, 
        p.ITEM_NAME, 
        p.SHORT_NAME,
        p.REMARK,
       p.MAKE,
	   p.MODEL,
	   p.ITEM_CATEGORY_ID as ItemCategory_Code,
		 (select category_name from TBL_CATEGORY_MASTER with(nolock) where row_id = p.ITEM_CATEGORY_ID) as ItemCategory_Text,
	   p.HSN_CODE as Hsn_Code,
	       (select hsn_no from TBL_HSN_HEAD with(nolock) where row_id = p.HSN_CODE) as Hsn_Text,

	   p.status2app_elm as Status_Code,
	   (select name from tbl_app_list_elm a with(nolock) where a.row_id = p.status2app_elm) as Status_Text,

	   p.IS_GST_EXEMPTED,
	   p.ITEM_NATURE as ItemNature_Code,
	   --  (select list_ref from TBL_APP_LIST with(nolock) where row_id = p.ITEM_NATURE) as ItemNature_Text,
	   (SELECT name FROM TBL_APP_LIST_ELM WITH (NOLOCK) WHERE row_id = p.ITEM_NATURE ) AS ItemNature_Text,
		 p.Part_no,
		 p.brand_name,
		 p.min_qty,
		-- p.Unit2unit,
		  p.Unit2unit as Unit_Code,
	     --(select Unit2unit from TBL_APP_LIST with(nolock) where row_id = p.Unit2unit) as Unit_Text,
		 	   (SELECT name FROM TBL_APP_LIST_ELM WITH (NOLOCK) WHERE row_id = p.Unit2unit ) AS Unit_Text,
	   p.updatedate,
	   p.CREATED_DATE,
	   p.LAST_MODIFIED_BY,
	   p.LAST_MODIFIED_DATE  ,
	   p.CREATED_BY AS CreatedBy_Code,
ISNULL(creBy.login_id, '') AS CreatedBy_Text,

p.UPDATED_BY AS UpdatedBy_Code,
ISNULL(updBy.login_id, '') AS UpdatedBy_Text
	   
    FROM TBL_ITEM_PURCHASE p

	 
     left join tbl_user creBy with (nolock) on creBy.row_id=p.CREATED_BY 
    left join tbl_user updBy with (nolock) on updBy.row_id=p.UPDATED_BY 

    WHERE p.ROW_ID = @nEntityRowId;

   
END;
GO







