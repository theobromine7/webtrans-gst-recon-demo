
--  select * from TBL_LEDGERS order by row_id desc
--  EXEC lgt_sp_getViewListForLedgers   '','',268436333,268435552,'%%'
--  EXEC lgt_sp_getViewListForLedgers  '2025-11-19','2025-12-31',268436333,268435552,'%%'


if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getViewListForLedgers') and type = 'P')
begin
 drop procedure lgt_sp_getViewListForLedgers;
end
go

CREATE PROCEDURE [dbo].[lgt_sp_getViewListForLedgers]
(   
   -- @FromDate datetime,
   --@ToDate datetime,
	--@nLoginBranch INT , 
 --   @nLoginUser INT = 0, 
    @sUmbrellaSearchText VARCHAR(30)
)

AS
BEGIN
   SELECT	
	    
	LG.row_id ,	 
	LG.sub_name as 'Ledger',
	isnull(LG.sub_openbal,'') as 'Open balance',
	--isnull(LG.billwisebalance,'') as 'Billwise Balance',
	--LG.ledgers2maingroup as '',
	--LG.groupname as 'Groupname',	need to discuss
	isnull((select groupname from TBL_MAINGROUP with(nolock) where row_id = LG.ledgers2maingroup),'')  as 'Groupname', 
	isnull((select name from TBL_APP_LIST_ELM with(nolock) where row_id = LG.obj_status2app_elm),'')  as 'Status', 
	isnull((select name from TBL_APP_LIST_ELM with(nolock) where row_id = LG.ledgers_obj_type2app_elm),'')  as 'Ledgers Type'
   
	
 FROM TBL_LEDGERS LG	
	
	 -- LEFT JOIN TBL_APP_LIST_ELM elm1 with (nolock) on TN.tds_nature2app_elm = elm1.row_id
	 -- LEFT JOIN TBL_CATEGORY_MASTER CM with (nolock) on TM.category_id = CM.row_id
	
	  WHERE 
 
   1 = CASE  
            WHEN LG.sub_name LIKE  @sUmbrellaSearchText THEN 1  
            
            ELSE 0  
        END

      -- AND (@FromDate IS NULL OR  LG.create_date >= @FromDate)
     --  AND (@ToDate IS NULL  OR  LG.create_date < DATEADD(DAY, 1, @ToDate))
		-- and  LG.createdby_branch = @nLoginBranch
    ORDER BY LG.row_id DESC;

	
    PRINT('Data fetched')
END

