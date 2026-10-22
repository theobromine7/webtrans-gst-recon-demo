  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectDistrict_City_Master') and type = 'P')
begin
   drop procedure lgt_sp_SelectDistrict_City_Master;
end

go        
create procedure lgt_sp_SelectDistrict_City_Master     --- lgt_sp_SelectCity_Area_Master 200,'%','%%','',268436597      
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
  dst.row_id as Code,     
 dst.district_name as Text    
  from TBL_DISTRICT dst    
 WHERE (dst.district_name LIKE '%' + @sUserSearchText + '%' )    
 and isnull(dst.district_name,'')!= ''    
  order by district_name             
goto Normal_Exit;           
                        
Custom_Error_Exit:                          
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                           
Normal_Exit:                
                        
end try                              
begin catch                               
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                          
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                          
end catch;       