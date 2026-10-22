

if exists(select 1 from s_combo_dialog_config where lower(id) = lower('SelectCountryForDriver') and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) =  lower('SelectCountryForDriver') and version = 0;
end

go

INSERT [dbo].[s_combo_dialog_config] ( [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], 
[is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], 
[user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], 
[cs_method_id], [sql_query]) 
VALUES ( N'SelectCountryForDriver', 0, 0, 0, 1, N'Select Country', NULL, NULL, NULL, NULL, NULL, 
NULL, 2, 1, 200, 0, NULL,  N'[{ "title": "Country Name", "data": "Text", "width": 170 }]', 1, N'', N'lgt_sp_SelectCountry_Party_Master')

go
exec sp_helptext lgt_sp_SelectCountry_Party_Master

  
  
create procedure [dbo].[lgt_sp_SelectCountry_Party_Master]    
(                    
 @nTopRows int,                    
 @sUserSearchText varchar(30),                    
 @sUmbrellaSearchText varchar(30),                    
 @sExcludeRowIds varchar(2000)               
 -- @sLoginBranchRowId int                
)  
               
as                        
begin try                        
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                
         
 select top (@nTopRows)                    
  row_id as Code, country_name as Text from tbl_country        
  where         
     country_name like @sUserSearchText          
  order by country_name        
goto Normal_Exit;     
                  
Custom_Error_Exit:                    
 raiserror (@sCustomErrMsg, 0, 0) with nowait;            
                     
Normal_Exit:          
                  
end try                        
begin catch                         
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                    
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                    
end catch;