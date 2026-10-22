IF EXISTS (SELECT 1 From sys.objects Where LOWER(name) = 'lgt_sp_SelectTLinkToBranchForVehicle' AND type = 'P')
BEGIN
    DROP Procedure lgt_sp_SelectTLinkToBranchForVehicle;
End
GO
-- lgt_sp_SelectTLinkToBranchForVehicle 200,'','','';
Create procedure [dbo].lgt_sp_SelectTLinkToBranchForVehicle (                    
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
   row_id as Code, branch_name as Text  from TBL_BRANCH         
  where         
     branch_name like @sUserSearchText          
  order by branch_name        
goto Normal_Exit;                    
                    
Custom_Error_Exit:                    
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                    
                    
Normal_Exit:                    
                    
end try                        
begin catch                         
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                    
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                    
end catch;     
  