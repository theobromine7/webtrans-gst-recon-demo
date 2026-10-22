if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getDockettatEntityGraph') and type = 'P')
begin
 drop procedure lgt_sp_getDockettatEntityGraph;
end
go
-- lgt_sp_getDockettatEntityGraph 2005  
create PROCEDURE lgt_sp_getDockettatEntityGraph     
(    
    @nEntityRowId INT    
)    
AS    
BEGIN    
    SELECT       
        d.row_id,    
        d.from_branch2branch as FromBranch_Code,    
        fb.branch_name AS FromBranch_Text,    
        d.to_branch2branch as ToBranch_Code,    
        tb.branch_name AS ToBranch_Text,    
        d.from_city2city as FromCity_Code,    
        fc.city_name  AS FromCity_Text,    
        d.to_city2city as ToCity_Code,    
        tc.city_name AS ToCity_Text,    
        d.from_km,    
        d.to_km,    
        d.customer2bus_cust as Customer_Code,    
        cust.cust_name AS Customer_Text,    
        d.tatdays_internal,    
        d.tatdays_customer,    
        d.cutoff_time,
		d.DktFlag as dktFlag
		  
    FROM     
        tbl_docket_tat d 
  left join tbl_branch fb with (nolock) on fb.row_id = d.from_branch2branch 
  left join tbl_branch tb with (nolock) on tb.row_id = d.to_branch2branch   
  left join tbl_city fc with (nolock) on fc.row_id = d.from_city2city  
  left join tbl_city tc with (nolock) on tc.row_id = d.to_city2city  
  left join tbl_bus_cust cust with (nolock) on cust.row_id=d.customer2bus_cust  
    WHERE     
        d.row_id = @nEntityRowId; 
		
		print('Data fetched')   
END



