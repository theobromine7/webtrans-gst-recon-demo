if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_getCityZoneCustomer') and type = 'P')
	drop procedure lgt_sp_getCityZoneCustomer;

go	                   
 
 -- lgt_sp_getCityZoneCustomer '%','%%',200,''
Create procedure lgt_sp_getCityZoneCustomer          
 @sUserSearchText VARCHAR(30) ,
 @sUmbrellaSearchText varchar(30),   
 @nTopRows int,  
 @sExcludeRowIds varchar(2000)            
 --@sLoginBranchRowId int = 0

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