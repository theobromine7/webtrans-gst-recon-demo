if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getCityZoneList' and type = 'P')
begin
   drop procedure lgt_sp_getCityZoneList;
end

go
 

create procedure lgt_sp_getCityZoneList       
 @FromDate DATE ,                                                                                                                        
    @ToDate DATE,   
 @nLoginBranch INT = 0,   
 @nLoginUser INT = 0,   
 @sUmbrellaSearchText VARCHAR(30),    
 @lIsShowOpenReceiptList BIT        
as        
begin   
 select top 200   
    c.row_id as RowId,
	c.Title as Title,
	bc.cust_name as Customer
     
    
       

   
 from  tbl_city_zone_head  c
    left join TBL_BUS_CUST bc on bc.row_id = c.customer2bus_cust 
 
 where   
   (@sUmbrellaSearchText = '%' OR   
    c.Title like @sUmbrellaSearchText  
   
 )  
 order by c.row_id desc;        
end;  
GO


