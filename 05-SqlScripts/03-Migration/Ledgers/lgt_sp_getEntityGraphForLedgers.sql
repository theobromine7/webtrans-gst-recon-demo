

 -- lgt_sp_getEntityGraphForLedgers 2003
-- lgt_sp_getEntityGraphForLedgers  @nEntityRowId=805309517

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphForLedgers') and type = 'P')
begin
   drop procedure lgt_sp_getEntityGraphForLedgers;
end

go
create PROCEDURE lgt_sp_getEntityGraphForLedgers 
(
    @nEntityRowId INT
)
AS
BEGIN
    SELECT		    

   --TM.category_id as CategoryId_Code,
   --CM.category_name as CategoryId_Text

    LG.row_id ,	 
	LG.sub_name ,
	LG.sub_openbal,
	LG.short_name,
	LG.billwisebalance,
	LG.ledgers2maingroup as Ledgers2Maingroup_Code,
	--LG.groupname as 'Groupname',	need to discuss
	isnull((select groupname from TBL_MAINGROUP with(nolock) where row_id = LG.ledgers2maingroup),'')  as Ledgers2Maingroup_Text, 
	LG.obj_status2app_elm as Status_Code ,
	isnull((select name from TBL_APP_LIST_ELM with(nolock) where row_id = LG.obj_status2app_elm),'')  as  Status_Text, 
	LG.ledgers_obj_type2app_elm as LedgersObjType2AppElm_Code,
	isnull((select name from TBL_APP_LIST_ELM with(nolock) where row_id = LG.ledgers_obj_type2app_elm),'')  as LedgersObjType2AppElm_Text,
    LG.cost_center_appl 
	--LG.currency2currency as Currencytype_Code,
	--	isnull((select name from TBL_APP_LIST_ELM with(nolock) where row_id = LG.currency2currency),'')  as  Currencytype_Text 


 FROM dbo.TBL_LEDGERS LG	
 	 	
    WHERE LG.row_id = @nEntityRowId

  select 
    L2C.row_id_137,
	L2C.row_id_179 AS CostCategory_Code,
	CC.category AS  CostCategory_Text

	FROM dbo.TBL_M2M_M2M_LEDGERS2COST_CATEGORY  L2C

	LEFT JOIN TBL_LEDGERS LD with (nolock) on  L2C.row_id_137 = LD.row_id
	 LEFT JOIN TBL_COST_CATEGORY CC with (nolock) on L2C.row_id_179 = CC.row_id

	WHERE
		L2C.row_id_137= @nEntityRowId

	select 
		L2D.row_id,
		L2D.ledger2ledgers ,
		L2D.dept2bus_dept AS Department_Code,
		bd.name AS  Department_Text

 FROM dbo.TBL_LEDGERS_DEPT  L2D
		
		LEFT JOIN TBL_LEDGERS LD with (nolock) on  L2D.ledger2ledgers = LD.row_id
		LEFT JOIN tbl_bus_dept bd with (nolock) on L2D.dept2bus_dept = bd.row_id

	WHERE
		L2D.ledger2ledgers  = @nEntityRowId

	 PRINT('Data fetched')
END


