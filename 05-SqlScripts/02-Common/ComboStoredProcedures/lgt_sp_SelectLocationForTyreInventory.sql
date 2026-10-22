 
 if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectLocationForTyreInventory') and type = 'P')
begin
   drop procedure lgt_sp_SelectLocationForTyreInventory;
end

go     
create procedure [dbo].[lgt_sp_SelectLocationForTyreInventory]     --- lgt_sp_SelectLocationForTyreInventory 0,'','','200'    
  (  
   @nTopRows INT,          
    @sUserSearchText VARCHAR(30),          
    @sUmbrellaSearchText VARCHAR(30),          
    @sExcludeRowIds VARCHAR(2000),          
    @sLoginBranchRowId INT = 0    
 )  
as                            
begin try                            
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                    
  
 select                        
  a.row_id as Code,   
  (a.name +' '+ a.pincode) as Text ,  
  -- +isnull( a.pincode ,'')as pincode,  
  a.pincode as pincode,  
  d.row_id as district_Code,  
  d.district_name as districtname_Text,  
  st.row_id as state_Code,  
  st.state_name as state_Text,  
  ct.row_id as city_Code,  
  ct.city_name as cityname_Text,  
  country.row_id as country_Code,  
  country.country_name as country_Text  
  
  
  from tbl_area a  
    LEFT JOIN         
            TBL_DISTRICT d ON a.area_belongs2district = d.row_id        
    left  JOIN         
            TBL_CITY ct ON a.area_belongs2city  = ct.row_id   
 left join   
   tbl_state st on d.district2state = st.row_id   
 left join   
   TBL_COUNTRY country on st.state2country = country.row_id  
    
   
 WHERE (a.name LIKE '%' + @sUserSearchText + '%' OR a.pincode LIKE '%' + @sUserSearchText + '%')  
  
  order by name            
goto Normal_Exit;         
                      
Custom_Error_Exit:                        
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                
                         
Normal_Exit:              
                      
end try                            
begin catch                             
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                        
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                        
end catch;     
  