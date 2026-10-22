
--  EXEC lgt_sp_getViewListForTDSNature   '','',268436333,268435552,'%%'
--  EXEC lgt_sp_getViewListForTDSNature  '2025-11-19','2025-11-26',268436333,268435552,'%%'


if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getViewListForTDSNature') and type = 'P')
begin
 drop procedure lgt_sp_getViewListForTDSNature;
end
go

CREATE PROCEDURE [dbo].[lgt_sp_getViewListForTDSNature]
(   
   -- @FromDate datetime,
   --@ToDate datetime,
	@nLoginBranch INT , 
    @nLoginUser INT = 0, 
    @sUmbrellaSearchText VARCHAR(30)
)

AS
BEGIN
   SELECT	
	    
	TN.row_id ,	 
	isnull(TN.tds_nature,'') as 'Tds Nature',                                   
    isnull((select name from TBL_APP_LIST_ELM with(nolock) where row_id = TN.tds_nature2app_elm),'')  as 'Status', 
    isnull((select  sub_name from  TBL_LEDGERS with (nolock) where  row_id = TN.tds_nature2ledger ),'') as' Ledger'


 FROM TBL_TDS_NATURE TN
	
	 -- LEFT JOIN TBL_TDS_NATURE TN with (nolock) on TM.tds_master2tds_nature = TN.row_id
	  LEFT JOIN TBL_APP_LIST_ELM elm1 with (nolock) on TN.tds_nature2app_elm = elm1.row_id
	 -- LEFT JOIN TBL_CATEGORY_MASTER CM with (nolock) on TM.category_id = CM.row_id
	
	  WHERE 
 
   1 = CASE  
            WHEN TN.tds_nature LIKE  @sUmbrellaSearchText THEN 1  
            
            ELSE 0  
        END
		--and  TN.createdby_branch = @nLoginBranch
	
      -- AND (@FromDate IS NULL   OR  TN.create_date >= @FromDate)
       --AND (@ToDate IS NULL   OR  TN.create_date < DATEADD(DAY, 1, @ToDate))
    ORDER BY TN.row_id DESC;

	
    PRINT('Data fetched')
END

