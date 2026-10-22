
 -- lgt_sp_getEntityGraphForTDSNature 2003
--exec lgt_sp_getEntityGraphForTDSNature  @nEntityRowId=-1

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphForTDSNature') and type = 'P')
begin
   drop procedure lgt_sp_getEntityGraphForTDSNature;
end

go
create PROCEDURE lgt_sp_getEntityGraphForTDSNature 
(
    @nEntityRowId INT
)
AS
BEGIN
    SELECT	
	    
	TN.row_id , 
	TN.tds_nature,     
    TN.tds_nature2app_elm as Status_Code ,	                               
    (select name from TBL_APP_LIST_ELM with(nolock) where row_id = TN.tds_nature2app_elm)  as Status_Text, 
    TN.tds_nature2ledger as Ledger_Code,
	(select  sub_name from  TBL_LEDGERS with (nolock) where  row_id = TN.tds_nature2ledger ) as Ledger_Text
   --TM.category_id as CategoryId_Code,
   --CM.category_name as CategoryId_Text


 FROM dbo.TBL_TDS_NATURE TN
	
	 -- LEFT JOIN TBL_TDS_MASTER TM with (nolock) on TM.tds_master2tds_nature = TN.row_id
	 -- LEFT JOIN TBL_APP_LIST_ELM elm1 with (nolock) on TM.TdsMaster2AppElm = elm1.row_id
	  --LEFT JOIN TBL_CATEGORY_MASTER CM with (nolock) on TM.category_id = CM.row_id
	
    WHERE TN.row_id = @nEntityRowId

	
	 PRINT('Data fetched')
END


