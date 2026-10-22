
-- lgt_sp_getStateList '%'
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getStateList' and type = 'P')
begin
   drop procedure lgt_sp_getStateList;
end

go
create procedure lgt_sp_getStateList      
 @sUmbrellaSearchText VARCHAR(30)     
        
as        
begin   
 select top 200   
    R.row_id as RowId,
	R.Title as Title,
	isnull (bc.cust_name, '' )as Customer
 
   
 from  tbl_region_head  R
    left join TBL_BUS_CUST bc on bc.row_id = R.customer2bus_cust 
 
 where   
   (@sUmbrellaSearchText = '%' OR   
    R.Title like @sUmbrellaSearchText  
   
 )  
 order by R.row_id desc;        
end;  
GO


