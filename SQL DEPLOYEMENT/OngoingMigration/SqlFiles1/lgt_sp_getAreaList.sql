if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getAreaList') and type = 'P')
begin
   drop procedure lgt_sp_getAreaList;
end

go
  -- lgt_sp_getAreaList '%'
CREATE PROCEDURE lgt_sp_getAreaList      
(      
    @sUmbrellaSearchText VARCHAR(30) = '%'      
)      
AS      
BEGIN      
    SELECT  
 --TOP 3000      
       
 v.row_id as RowId,      
        V.name AS Name,      
        isnull(V.pincode,'') AS Pincode,      
        --isnull(V.area_belongs2district,'') AS area_belongs2district,      
        --isnull(V.area_belongs2city,'') AS area_belongs2city      
  c.city_name as City,      
  b.district_name as District      
    FROM dbo.TBL_AREA V      
    join TBL_CITY c on c.row_id = v. area_belongs2city      
 join TBL_DISTRICT b on b.row_id = v. area_belongs2district      
        
    ORDER BY V.row_id DESC;      
END 