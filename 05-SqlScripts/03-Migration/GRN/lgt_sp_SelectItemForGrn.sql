
--lgt_sp_SelectItemForGrn 200,'%%','%%',''
 


if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectItemForGrn') and type = 'P')
begin
   drop procedure lgt_sp_SelectItemForGrn;
end
go
create procedure [dbo].[lgt_sp_SelectItemForGrn]  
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
       
 select top (@nTopRows)                  
  IM.row_id as Code,
  IM.ITEM_NAME as Text,
  HD.hsn_no as HSN,
  --isnull (HD.cgst,0) AS cgst,
  --isnull (HD.sgst,0) AS sgst,
  --isnull (HD.ugst,0) AS ugst,
  --isnull (HD.igst,0) AS igst 

  CASE WHEN ISNULL(HD.IsActive, 0) = 1 THEN ISNULL(HD.cgst, 0) ELSE 0 END AS cgst,
  CASE WHEN ISNULL(HD.IsActive, 0) = 1 THEN ISNULL(HD.sgst, 0) ELSE 0 END AS sgst,
  CASE WHEN ISNULL(HD.IsActive, 0) = 1 THEN ISNULL(HD.ugst, 0) ELSE 0 END AS ugst,
  CASE WHEN ISNULL(HD.IsActive, 0) = 1 THEN ISNULL(HD.igst, 0) ELSE 0 END AS igst
 
  
 
  from TBL_ITEM_PURCHASE IM 
  LEFT JOIN TBL_HSN_HEAD HD  on IM.HSN_CODE =HD.row_id
  where       
     IM.ITEM_NAME like @sUserSearchText 
  order by ITEM_NAME  
 
goto Normal_Exit;   
                
Custom_Error_Exit:                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;          
                   
Normal_Exit:        
                
end try                      
begin catch                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
end catch;