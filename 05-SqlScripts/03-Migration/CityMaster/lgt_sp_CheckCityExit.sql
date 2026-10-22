  -- exec lgt_sp_CheckCityExit 'SALEM'
  
  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_CheckCityExit') and type = 'P')
begin
   drop procedure lgt_sp_CheckCityExit;
end

go  
create PROCEDURE lgt_sp_CheckCityExit
(
    @Cityname VARCHAR(500)
)
AS
BEGIN
    SET NOCOUNT ON;
   IF EXISTS (SELECT 1 FROM TBL_CITY WHERE city_name = @Cityname )
    BEGIN
        SELECT 1 AS CityExists, 'City already exists ' AS Message;
    END
    ELSE
    BEGIN
        SELECT 0 AS CityExists, 'City does not exist' AS Message;
    END
END