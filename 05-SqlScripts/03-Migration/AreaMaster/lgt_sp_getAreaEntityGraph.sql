if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getAreaEntityGraph') and type = 'P')
begin
   drop procedure lgt_sp_getAreaEntityGraph;
end

go
-- lgt_sp_getAreaEntityGraph 268546198 
Create PROCEDURE lgt_sp_getAreaEntityGraph(   
    @nEntityRowId INT  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  
      
    -- Fetch Area Head Details  
   select   
    l.row_id,  
    l.name AS name,  
    l.pincode AS pincode,  
    l.area_belongs2district AS District_Code,  
    d.district_name AS District_Text,  
    l.area_belongs2city AS City_Code,  
 c.city_name As City_Text  
from TBL_AREA l  
LEFT JOIN TBL_DISTRICT d ON l.area_belongs2district = d.row_id  
left join TBL_CITY c On l.area_belongs2city = c.row_id  
where l.row_id = @nEntityRowId;  
  
  
    SET NOCOUNT OFF;  
END;  