

   IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectDataTypesForAppVariable') AND type = 'P')
   BEGIN
       DROP PROCEDURE	lgt_sp_SelectDataTypesForAppVariable;
   END;
   GO


   --    lgt_sp_SelectDataTypesForAppVariable 100,'%%','',null
   
   create procedure [dbo].lgt_sp_SelectDataTypesForAppVariable (                  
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
	
     l.row_id as Code, l.[Name] as Text  from TBL_APP_LIST_ELM  l	 
	 left join TBL_APP_LIST l1 on l1.row_id = l.list_elm2app_list

     where       
        l.[Name] like @sUserSearchText and l1.list_ref = 'DATA_TYPES'   

     order by l.[Name]      

   goto Normal_Exit;                  
                     
   Custom_Error_Exit:                  
    raiserror (@sCustomErrMsg, 0, 0) with nowait;                  
                     
   Normal_Exit:                  
                     
   end try                      
   begin catch                       
    select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                  
    raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                  
   end catch;   


