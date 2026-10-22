

   IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectChargeHeadForIncomeLedger') AND type = 'P')
   BEGIN
       DROP PROCEDURE	lgt_sp_SelectChargeHeadForIncomeLedger;
   END;
   GO
   
   create procedure [dbo].lgt_sp_SelectChargeHeadForIncomeLedger (                  
    @nTopRows int,                  
    @sUserSearchText varchar(30),                  
    @sUmbrellaSearchText varchar(30),                  
    @sExcludeRowIds varchar(2000),              
    @sLoginBranchRowId int   =0           
   )  
   
   as                      
   begin try  
                  
    declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
         declare @vehicle_status2app_elm int;  
    select top (@nTopRows)                  
     row_id as Code, sub_name as Text  from TBL_LEDGERS     
     where       
        sub_name like @sUserSearchText        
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


