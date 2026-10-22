

   IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectPartyForStationryMaster') AND type = 'P')
   BEGIN
       DROP PROCEDURE	lgt_sp_SelectPartyForStationryMaster;
   END;
   GO


   --    lgt_sp_SelectPartyForStationryMaster 2000,'%%','',null
   
   create procedure [dbo].lgt_sp_SelectPartyForStationryMaster (                  
    @nTopRows int,                  
    @sUserSearchText varchar(30),                  
    @sUmbrellaSearchText varchar(30),                  
    @sExcludeRowIds varchar(2000),              
    @sLoginBranchRowId int   =0           
   )  
   
   as                      
   begin try  
                  
    declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
    select top (@nTopRows)  
	
     bc.row_id as Code, cust_name as Text  from TBL_BUS_CUST  bc
	 left join TBL_APP_LIST_ELM elm ON elm.row_id = bc.bc_type2app_elm


     where       
        cust_name like @sUserSearchText 
		and (elm.elm_ref = 'CORPORATE_CUSTOMER' and bc.iscreditallowed = 1)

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


