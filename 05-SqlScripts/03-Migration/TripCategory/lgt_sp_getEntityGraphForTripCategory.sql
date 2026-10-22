
 -- lgt_sp_getEntityGraphForTripCategory 2000
--exec lgt_sp_getEntityGraphForTripCategory  @nEntityRowId=-1

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphForTripCategory') and type = 'P')
begin
   drop procedure lgt_sp_getEntityGraphForTripCategory;
end

go
create PROCEDURE lgt_sp_getEntityGraphForTripCategory 
(
    @nEntityRowId INT
)
AS
BEGIN
    SELECT		  
	    
	TC.row_id , 
	TC.category ,
	TC.prefix 



 FROM dbo.TBL_TRIP_CATEGORY TC	

	
    WHERE TC.row_id = @nEntityRowId

	
	 PRINT('Data fetched')
END


