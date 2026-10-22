

   IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectChargeHeadForChargeTemplate') AND type = 'P')
   BEGIN
       DROP PROCEDURE	lgt_sp_SelectChargeHeadForChargeTemplate;
   END;
   GO
   
   create procedure [dbo].lgt_sp_SelectChargeHeadForChargeTemplate (                  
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


  SELECT TOP (@nTopRows)                  
    row_id AS Code,
    title AS [Text],
    chrg_code AS ChargeCode
   FROM TBL_CHRG_HEAD 

     WHERE       
        title like @sUserSearchText        
     order by title      

   goto Normal_Exit;                  
                     
   Custom_Error_Exit:                  
    raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                     
   Normal_Exit:                  
                     
   end try                      
   begin catch                       
    select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
    raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
   end catch;   







  

