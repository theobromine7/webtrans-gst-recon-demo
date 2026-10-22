
--lgt_sp_SelectCategoryNameforItemMaster 200,'%','','',0,''  
  IF EXISTS (    SELECT 1     FROM sys.objects     WHERE LOWER(name) = 'lgt_sp_SelectCategoryNameforItemMaster'     AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_SelectCategoryNameforItemMaster;
END
GO
create procedure lgt_sp_SelectCategoryNameforItemMaster   
(                    
    @nTopRows INT ,
	@sUserSearchText VARCHAR(30) = '%',
	@sUmbrellaSearchText VARCHAR(30) = '',
	 @sExcludeRowIds varchar(2000) , 
	@sLoginBranchRowId INT = 0     
	, @ExcludeCode VARCHAR(max) = ''
)    
as                        
begin try                        
 declare @sErrMsg as nvarchar(1000),
 @nErrServ as smallint,
 @nErrState as smallint,
 @sCustomErrMsg varchar(255) = '';                
         
 select top (@nTopRows)                
  row_id as Code,
  category_name as Text
 from TBL_CATEGORY_MASTER     

  where    
      (
            ISNULL(@ExcludeCode, '') = ''
            OR row_id NOT IN (
                SELECT TRY_CAST(items AS INT) FROM dbo.Split_01(@ExcludeCode, ',')
                WHERE ISNUMERIC(items) = 1
            )
        )
    and  category_name like @sUserSearchText      
  order by category_name       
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