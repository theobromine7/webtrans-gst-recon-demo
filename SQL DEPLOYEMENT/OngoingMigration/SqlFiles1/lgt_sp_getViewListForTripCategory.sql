--delete  from TBL_TRIP_CATEGORY where category in('Metro','giufdf','&^')
--select * from TBL_TRIP_CATEGORY
--  EXEC lgt_sp_getViewListForTripCategory   '','',268436333,268435552,'%'
--  EXEC lgt_sp_getViewListForTripCategory   268436333,268435552,'%'

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getViewListForTripCategory') and type = 'P')
begin
 drop procedure lgt_sp_getViewListForTripCategory;
end
go

CREATE PROCEDURE lgt_sp_getViewListForTripCategory 
(   
   -- @FromDate datetime,
	--@ToDate datetime,
	--@nLoginBranch INT , 
    --@nLoginUser INT = 0, 
    @sUmbrellaSearchText VARCHAR(30)
)

AS
BEGIN
   SELECT	
	    
	TC.row_id , 
	TC.category as Category,
	TC.prefix as Prefix 

 FROM dbo.TBL_TRIP_CATEGORY TC	
		
	  WHERE 
	    (
		@sUmbrellaSearchText IS NULL 
		OR LTRIM(RTRIM(@sUmbrellaSearchText)) = ''
		OR TC.category LIKE '%' + LTRIM(RTRIM(@sUmbrellaSearchText)) + '%'
		)

	 -- AND 
	 -- TC.created_branch = @nLoginBranch
		
   --   AND (@FromDate IS NULL 
   --   OR TC.create_date >= @FromDate)
   --   AND (@ToDate IS NULL 
   --   OR TC.create_date < DATEADD(DAY, 1, @ToDate))

    ORDER BY TC.row_id DESC;
	
    PRINT('Data fetched')
END

