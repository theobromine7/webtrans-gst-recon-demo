
 -- lgt_sp_getEntityGraphForTDS 2003
--exec lgt_sp_getEntityGraphForTDS  @nEntityRowId=-1

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphForTDS') and type = 'P')
begin
   drop procedure lgt_sp_getEntityGraphForTDS;
end

go
create PROCEDURE lgt_sp_getEntityGraphForTDS 
(
    @nEntityRowId INT
)
AS
BEGIN
    SELECT	
	    
	TM.row_id , 
	TM.title,
    TM.effectivedate,  
	--TM.tds,	
    TM.taxrate,
	TM.single_threshold,
	TM.cumulative_threshold,
    TM.tds_master2tds_nature as TdsNature_Code,
	TN.tds_nature as TdsNature_Text,   
    TM.tdsmaster2app_elm as Status_Code ,	                               
    (select name from TBL_APP_LIST_ELM with(nolock) where row_id = TM.tdsmaster2app_elm)  as Status_Text, 
 --   TM.tds2ledger as Ledger_Code,
	--(select  sub_name from  TBL_LEDGERS with (nolock) where  row_id = TM.tds2ledger ) as Ledger_Text
   TM.category_id as CategoryId_Code,
   CM.category_name as CategoryId_Text


 FROM dbo.TBL_TDS_MASTER TM
	
	  LEFT JOIN TBL_TDS_NATURE TN with (nolock) on TM.tds_master2tds_nature = TN.row_id
	 -- LEFT JOIN TBL_APP_LIST_ELM elm1 with (nolock) on TM.TdsMaster2AppElm = elm1.row_id
	  LEFT JOIN TBL_CATEGORY_MASTER CM with (nolock) on TM.category_id = CM.row_id
	
    WHERE TM.row_id = @nEntityRowId

	
	 PRINT('Data fetched')
END


