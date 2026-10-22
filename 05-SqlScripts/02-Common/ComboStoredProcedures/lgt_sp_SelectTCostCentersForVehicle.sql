IF EXISTS (SELECT 1 From sys.objects Where LOWER(name) = 'lgt_sp_SelectTCostCentersForVehicle' AND type = 'P')
BEGIN
    DROP Procedure lgt_sp_SelectTCostCentersForVehicle;
End
GO
-- lgt_sp_SelectTCostCentersForVehicle 500,'','','';
Create procedure [dbo].lgt_sp_SelectTCostCentersForVehicle (                    
 @nTopRows int,                    
 @sUserSearchText varchar(30),                    
 @sUmbrellaSearchText varchar(30) ,  
 @sExcludeRowIds varchar(2000)    
)                    
as                        
begin try                        
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                    
         

		 If NullIf(@sUserSearchText, '') Is Null 
        Set @sUserSearchText = '%';
    Else
        Set @sUserSearchText = '%' + @sUserSearchText + '%';

 select top (@nTopRows)                    
   row_id as Code, [name] as Text  from TBL_COST_CENTERS         
  where         
     [name] like @sUserSearchText  and  center2cost_category = (select row_id from TBL_COST_CATEGORY where category='VEHICLE')       
  order by [name]        
goto Normal_Exit;                    
                    
Custom_Error_Exit:                    
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                    
                    
Normal_Exit:                    
                    
end try                        
begin catch                         
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                    
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                    
end catch;     
  