IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_sp_GetAreaDetailsByPincode')  
    AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_GetAreaDetailsByPincode;
END
GO
-- lgt_sp_GetAreaDetailsByPincode '248001'
create procedure lgt_sp_GetAreaDetailsByPincode
    @Pincode VARCHAR(10)
as
begin
    select top 1
        area.row_id      as AreaCode,
        area.name       as AreaName,
        city.row_id      as CityCode,
        city.city_name       as CityName,
        district.row_id  as DistrictCode,
        district.district_name   as DistrictName,
        state.row_id     as StateCode,
        state.state_name      as StateName,
        country.row_id  as CountryCode,
        country.country_name   as CountryName
    from TBL_AREA area
    inner join TBL_CITY city on area.area_belongs2city = city.row_id
    inner join TBL_DISTRICT district on city.city2district = district.row_id
    inner join TBL_STATE state on district.district2state = state.row_id
    inner join TBL_COUNTRY country on state.state2country = country.row_id
    where area.pincode = @Pincode
End