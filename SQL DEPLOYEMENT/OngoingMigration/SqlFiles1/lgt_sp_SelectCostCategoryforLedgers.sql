
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectCostCategoryforLedgers' and type = 'P')
begin
   drop procedure lgt_sp_SelectCostCategoryforLedgers;
end

go
create procedure lgt_sp_SelectCostCategoryforLedgers   
(                    
    @nTopRows INT ,
	@sUserSearchText VARCHAR(30) = '%',
	@sUmbrellaSearchText VARCHAR(30) = '',
	@sExcludeRowIds varchar(2000) , 
	@sLoginBranchRowId INT = 0     
	--, @ExcludeCode VARCHAR(max) = ''
)    
as                        
begin try                        
 declare @sErrMsg as nvarchar(1000),
 @nErrServ as smallint,
 @nErrState as smallint,
 @sCustomErrMsg varchar(255) = '';                
         
 select top (@nTopRows)                
  row_id as Code,
   category as Text
 from TBL_COST_CATEGORY     

  where    
      --(
      --      ISNULL(@ExcludeCode, '') = ''
      --      OR row_id NOT IN (
      --          SELECT TRY_CAST(items AS INT) FROM dbo.Split(@ExcludeCode, ',')
      --          WHERE ISNUMERIC(items) = 1
      --      )
      --  )and
      category like @sUserSearchText      
  order by category       
goto Normal_Exit;     
                  
Custom_Error_Exit:                    
 raiserror (@sCustomErrMsg, 0, 0) with nowait;            
                     
Normal_Exit:          
                  
end try                        
begin catch                         
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                    
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                    
end catch;