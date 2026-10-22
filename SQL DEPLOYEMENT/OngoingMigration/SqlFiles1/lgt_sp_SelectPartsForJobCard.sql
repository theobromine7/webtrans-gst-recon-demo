
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectPartsForJobCard') and type = 'P')
begin
   drop procedure lgt_sp_SelectPartsForJobCard;
end

go
--lgt_sp_SelectPartsForJobCard  500,'%','%%',''          
CREATE   procedure lgt_sp_SelectPartsForJobCard (                                  
 @nTopRows int,                                  
 @sUserSearchText varchar(30),                                  
 @sUmbrellaSearchText varchar(30),                                  
 @sExcludeRowIds varchar(2000)              
)                                  
as                                      
begin try                  
                               
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                  
                   
          
       
  select distinct --top (1500)              
  itm.row_id as Code,itm.Part_no AS Text ,             
     ISNULL(itm.ITEM_NAME, 'N/A') AS part_name ,
 -- i.quantity,i.amount,i.rate  
 --SUM(ISNULL(i.quantity, 0)) AS quantity,
 ISNULL(MAX(ist.quantity), 0) AS quantity,
	--SUM(ISNULL(i.amount, 0))   AS amount,
    MAX(i.rate)                AS rate ,
	 itm.MODEL,
	  itm.MAKE,
	   itm.Unit2unit as UnitCode,  
  isnull(unit.name,'') as UnitText,ALE.row_id ITEM_NATURE_Code,
	ist.status2app_elm as ReqDetailStockStatus_Code,
   (select name from TBL_APP_LIST_ELM where row_id=ist.status2app_elm ) as ReqDetailStockStatus_Text   
  from TBL_ITEM_PURCHASE itm  
   left JOIN TBL_INVENTORY i with (nolock) ON itm.row_id = i.stock_det2item_master
   left JOIN tbl_inventory_StockBalance ist with (nolock) ON itm.row_id = ist.Item2Item_purchase
     LEFT JOIN TBL_HSN_HEAD HD  on itm.HSN_CODE =HD.row_id  
   LEFT JOIN TBL_APP_LIST_ELM ALE ON ALE.row_id = itm.ITEM_NATURE  
   LEFT JOIN TBL_APP_LIST_ELM unit ON unit.row_id = itm.Unit2unit 
  where           
        
   (itm.Part_no like @sUmbrellaSearchText+'%' )           
   --or (itm.ITEM_NAME like @sUmbrellaSearchText+'%' )      
   GROUP BY itm.row_id, itm.Part_no, itm.ITEM_NAME,itm.MODEL,itm.MAKE,itm.Unit2unit,unit.name,ALE.row_id,ist.status2app_elm
ORDER BY itm.row_id DESC;         
goto Normal_Exit;                                  
                                  
Custom_Error_Exit:                                  
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                                  
                                  
Normal_Exit:                                  
                                  
end try                                      
begin catch                                       
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                                  
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                                  
end catch;