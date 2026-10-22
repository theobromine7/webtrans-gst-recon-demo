
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectItemForTyreInventory') and type = 'P')
begin
   drop procedure lgt_sp_SelectItemForTyreInventory;
end

go
create procedure [dbo].[lgt_sp_SelectItemForTyreInventory]  --  lgt_sp_SelectItemForTyreInventory '','','','200'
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
  IM.row_id as Code,  
  IM.itemname as Text,
  --TI.tyre_size as Size,
  IM.model_no as model,
  IM.brand_name as brand
  --HD.hsn_no,  

  from TBL_ITEM_MASTER IM   
 -- LEFT JOIN TBL_HSN_HEAD HD  on IM.item2hsn_head =HD.row_id  
  -- LEFT JOIN TBL_Tyre_Inventory_Detail TI  on TI.tyre_det2item_master =IM.row_id 
  where     (IM.itemname LIKE '%' + @sUserSearchText + '%')    
    
  --order by itemname    
   
goto Normal_Exit;     
                  
Custom_Error_Exit:                    
 raiserror (@sCustomErrMsg, 0, 0) with nowait;            
                     
Normal_Exit:          
                  
end try                        
begin catch                         
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                    
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                    
end catch;