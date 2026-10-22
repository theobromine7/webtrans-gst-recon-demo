

--lgt_sp_SelectLedgerforpayabalereport 200,'%','','',0,''  
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectLedgerforpayabalereport' and type = 'P')
begin
   drop procedure lgt_sp_SelectLedgerforpayabalereport;
end

go
  
create procedure lgt_sp_SelectLedgerforpayabalereport   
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
  sub_name as Text
from TBL_LEDGERS     

  where    
   ledgers2maingroup IN (268435489, 268435493) and
      (
            ISNULL(@ExcludeCode, '') = ''
            OR row_id NOT IN (
                SELECT TRY_CAST(items AS INT) FROM dbo.Split_01(@ExcludeCode, ',')
                WHERE ISNUMERIC(items) = 1
            )
        )
    and  sub_name like @sUserSearchText      
  order by sub_name       
goto Normal_Exit;     
                  
Custom_Error_Exit:                    
 raiserror (@sCustomErrMsg, 0, 0) with nowait;            
                     
Normal_Exit:          
                  
end try                        
begin catch                         
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                    
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                    
end catch;