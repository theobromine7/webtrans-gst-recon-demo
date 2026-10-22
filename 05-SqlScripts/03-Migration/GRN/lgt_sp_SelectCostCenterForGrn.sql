

 
 exec lgt_sp_SelectCostCenterForGrn                 
 @nTopRows =200,                  
 @sUserSearchText='%b%',                  
 @sUmbrellaSearchText='%b%', 
 @sExcludeRowIds = ''
 --@sLoginBranchRowId=0

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectCostCenterForGrn') and type = 'P')
begin
   drop procedure lgt_sp_SelectCostCenterForGrn;
end
go
create procedure [dbo].[lgt_sp_SelectCostCenterForGrn]  
(                  
 @nTopRows int,                  
 @sUserSearchText varchar(30)='%',                  
 @sUmbrellaSearchText varchar(30)='%',                  
 @sExcludeRowIds varchar(2000)            
-- , @sLoginBranchRowId int              
)
             
as                      
begin try                      
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';              
       
 --select top (@nTopRows)                  
  --row_id as Code, itemname as Text from TBL_ITEM_MASTER IM   
 -- where       
    -- itemname like @sUserSearchText 
 -- order by itemname 
  select top (@nTopRows)   
   -- IM.row_id as ItemCode,
   -- IM.itemname as ItemName,
    CM. category_name as ItemCategory,
    L.sub_name as Ledger,
    CC.name as CostCenter
 from TBL_ITEM_MASTER IM
 left join TBL_CATEGORY_MASTER CM on IM.item2category = CM.row_id
 left join tbl_ledgers L on CM.category2ledger = L.row_id
 --left join TBL_M2M_M2M_LEDGERS2COSTHEADS LC on L.row_id = LC.ledgerid
 left join TBL_COST_CENTERS CC on CM.row_id = CC.center2cost_category
 where IM.itemname like @sUserSearchText 
 order by IM.itemname;

goto Normal_Exit;   
                
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;          
                   
Normal_Exit:        
                
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;