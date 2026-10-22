if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getPurchaseList' and type = 'P')
begin
   drop procedure lgt_sp_getPurchaseList;
end

go

 --lgt_sp_getPurchaseList '','','','','',''
create PROCEDURE lgt_sp_getPurchaseList (
   
 @nLoginBranch INT = 0,   
 @nLoginUser INT = 0,   
 @sUmbrellaSearchText VARCHAR(30),    
 @lIsShowOpenReceiptList BIT 
)
AS
BEGIN
  SELECT TOP 1000 

    pr.ROW_ID AS RowId,
	--isnull(pr.ITEM_NATURE,'') AS [Item Nature],
	  isnull(pr.Part_no,'') AS [Part Number],
    isnull(pr.ITEM_NAME,'') AS [Part Name],
  
	 isnull(pr.MAKE,'') AS Make,
	 isnull(pr.MODEL,'') AS Model,
	--isnull(pr.ITEM_CATEGORY_ID,'') AS Category,
	 isnull(pr.HSN_CODE,'') AS HNC,
	  isnull(pr.MAKE,'') AS Make,
	 --isnull(pr.IS_GST_EXEMPTED,'') AS [IS GST EXEMPTED],
	 isnull(pr.REMARK,'') AS Remark,
	 	 isnull(pr.min_qty,'') AS [Minimun Quantity]
	


  FROM TBL_ITEM_PURCHASE pr
  left join TBL_APP_LIST_ELM  ITEM_NATURE on pr.ITEM_NATURE = ITEM_NATURE.ROW_ID


  WHERE (pr.ITEM_NAME LIKE '%' + @sUmbrellaSearchText + '%')


  -- Add more OR conditions for other searchable columns if needed
  ORDER BY pr.ROW_ID DESC;
END;


--lgt_sp_getPartyList '%' ,1


GO


