if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getAreaList') and type = 'P')
begin
   drop procedure lgt_sp_getAreaList;
end

go
  -- lgt_sp_getAreaList '%%'
CREATE PROCEDURE lgt_sp_getAreaList      
(   
    @sUmbrellaSearchText VARCHAR(30) = '%'      
)      
AS      
BEGIN      
    select   top 2000
        V.row_id as RowId,      
        V.name AS Name,      
        isnull(V.pincode,'') AS Pincode,      
        --isnull(V.area_belongs2district,'') AS area_belongs2district,      
        --isnull(V.area_belongs2city,'') AS area_belongs2city      
  isnull(c.city_name,'') as City,      
  isnull(b.district_name,'') as District      
    from dbo.TBL_AREA V      
    left join TBL_CITY c on c.row_id = v. area_belongs2city      
 left join TBL_DISTRICT b on b.row_id = v. area_belongs2district      
        where ( @sUmbrellaSearchText = '' or @sUmbrellaSearchText = '%' or V.name LIKE '%' + @sUmbrellaSearchText + '%' or V.pincode LIKE '%' + @sUmbrellaSearchText + '%') 
    ORDER BY V.row_id Asc;      
END 
Go