
 --exec lgt_sp_selectArea_Party_Master                 
 --@nTopRows =200,                  
 --@sUserSearchText='%b%',                  
 --@sUmbrellaSearchText='%b%', 
 --@sExcludeRowIds = ''

 if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_selectArea_Party_Master' and type = 'P')
begin
   drop procedure lgt_sp_selectArea_Party_Master;
end

go   
    
        
CREATE procedure [dbo].[lgt_sp_selectArea_Party_Master]     --- lgt_sp_selectArea_Party_Master 12000,'%SAYYED NAGAR HADAPSAR 411028%','',''      
(                          
 @nTopRows int,                          
 @sUserSearchText varchar(30)='%',                          
 @sUmbrellaSearchText varchar(30)='%',                          
 @sExcludeRowIds varchar(2000)                     
 --@sRowId int                      
)        
                     
as                              
begin try                              
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                      
    
 select top 2000                          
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
          
    inner  JOIN     --left      
            TBL_CITY ct ON a.area_belongs2city  = ct.row_id   
     inner JOIN        --left   
            TBL_DISTRICT d ON ct.city2district = d.row_id    
 inner join     --left    
   tbl_state st on d.district2state = st.row_id     
 inner join     --left    
   TBL_COUNTRY country on st.state2country = country.row_id    
      
 where ( @sUserSearchText = '' or @sUserSearchText = '%' or a.name LIKE '%' + @sUserSearchText + '%' or a.pincode LIKE '%' + @sUserSearchText + '%')              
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
go