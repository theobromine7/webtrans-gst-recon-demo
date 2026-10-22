if exists(select 1 from sys.objects where lower(name) = 'lgt_get_customer_list' and type = 'P')
begin
   drop procedure lgt_get_customer_list;
end

go
   -- lgt_get_customer_list '%','%%',200,''
   
 create procedure  lgt_get_customer_list            
 @sUserSearchText VARCHAR(30) ,  
 @sUmbrellaSearchText varchar(30),
 @nTopRows int, 
 @sExcludeRowIds varchar(2000)              --@sLoginBranchRowId int = 0   
as          
begin     
 select top (@nTopRows)   
    bc.row_id as Code,  
 bc.cust_name as Text  
 from  TBL_BUS_CUST  bc inner join tbl_app_list_elm on tbl_app_list_elm.row_id = bc.bc_type2app_elm    
 where     
   (@sUserSearchText = '%' OR     
    bc.cust_name like @sUserSearchText and  name =   'Corporate Customer'   
 )    
 order by bc.row_id desc;          
end; 