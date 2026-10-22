


 -- lgt_sp_getEntityGraphForFuelRate 2006
--exec lgt_sp_getEntityGraphForFuelRate  @nEntityRowId=-1

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphForFuelRate') and type = 'P')
begin
   drop procedure lgt_sp_getEntityGraphForFuelRate;
end

go
create PROCEDURE [dbo].lgt_sp_getEntityGraphForFuelRate 
(
    @nEntityRowId INT
)
AS
BEGIN
     SELECT	
	    
	FR.row_id , 
	FR.fuel_type2app_elm as FuelType_Code,
	ELM.name as  FuelType_Text,
	FR.from_date,
	FR.to_date,
    FR.[month] ,  
    FR.[year],
	FR.rate 	  


 FROM dbo.TBL_FUEL_RATE FR	

     -- LEFT JOIN TBL_APP_LIST_ELM elm1 with (nolock) on TM.TdsMaster2AppElm = elm1.row_id
	 LEFT JOIN TBL_APP_LIST_ELM ELM with(nolock) on ELM.row_id = FR.fuel_type2app_elm
	
	
    WHERE FR.row_id = @nEntityRowId

	
	 PRINT('Data fetched')
END


