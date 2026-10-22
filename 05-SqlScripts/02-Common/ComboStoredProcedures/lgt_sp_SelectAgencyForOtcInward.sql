IF EXISTS (SELECT 1 FROM sys.objects WHERE name = 'lgt_sp_SelectAgencyForOtcInward' AND type = 'P')
    DROP PROCEDURE lgt_sp_SelectAgencyForOtcInward;
GO
CREATE procedure [dbo].[lgt_sp_SelectAgencyForOtcInward]   -- lgt_sp_SelectAgencyForOtcInward 200,'%%','%%',1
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
  row_id as Code,
  cust_name as Text
from TBL_BUS_CUST
where 
  cust_name like @sUserSearchText
  AND bc_type2app_elm = 268435518   -- Only Franchise Agent

order by cust_name
       
goto Normal_Exit;                    
                    
Custom_Error_Exit:                    
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                    
                    
Normal_Exit:                    
                    
end try                        
begin catch                         
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                    
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                    
end catch; 