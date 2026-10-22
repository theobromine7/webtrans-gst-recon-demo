IF EXISTS (SELECT 1 From sys.objects Where LOWER(name) = 'lgt_sp_SelectOwnerForVehicle' AND type = 'P')
BEGIN
    DROP Procedure lgt_sp_SelectOwnerForVehicle;
End
GO
-- lgt_sp_SelectOwnerForVehicle 200,'%','%%','';
Create procedure [dbo].lgt_sp_SelectOwnerForVehicle (                    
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
   
--SELECT TOP (@nTopRows)  
--   row_id AS Code,  
--   isnull(salutation,'')+' ' +isnull( fname ,'')+ ' ' + ISNULL(mname, '') + ' ' + ISNULL(lname, '') AS Text  
--FROM TBL_CONTACT  
--WHERE   
--   isnull(salutation,'')+' ' +isnull( fname ,'') + ' ' + ISNULL(mname, '') + ' ' + ISNULL(lname, '') LIKE @sUserSearchText  
--  -- and contact_role2app_elm=( select row_id from TBL_APP_LIST_ELM where [name] = 'Vehicle Owner Type'  )  
--ORDER BY fname ASC;      
--goto Normal_Exit;       
  
 select top (@nTopRows)                  
   bc.row_id as Code, bc.cust_name as Text  
   from TBL_BUS_CUST bc
   LEFT JOIN TBL_APP_LIST_ELM elm ON elm.row_id = bc.bc_type2app_elm
   
   where elm.elm_ref in ('VEHICLE_AGENT','OTHER_VENDOR')     
AND       
     cust_name like @sUserSearchText  --and bc_type2app_elm=( select row_id from TBL_APP_LIST_ELM where [name] = 'Vehicle Vendor'  )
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
  