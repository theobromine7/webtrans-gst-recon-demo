    
   
   
   if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectDelivery_Agent_ForBranch_Master' and type = 'P')
    begin
       drop procedure lgt_sp_SelectDelivery_Agent_ForBranch_Master;
    end
    
    go    
    create procedure [dbo].[lgt_sp_SelectDelivery_Agent_ForBranch_Master]     ---     lgt_sp_SelectDelivery_Agent_ForBranch_Master 0,'','','200'  
    (                      
     @nTopRows int,                      
     @sUserSearchText varchar(30)='%',                      
     @sUmbrellaSearchText varchar(30)='%',                      
     @sExcludeRowIds varchar(2000)                 
     --@sRowId int                  
    )    
                     
    as                          
    begin try                          
     declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                  
    
     select top 100 
	 bc.bc_type2app_elm,
      bc.row_id as Code, 
      bc.cust_name as [Text]     
    
      from tbl_bus_cust bc
        LEFT JOIN       
                TBL_APP_LIST_ELM elm ON elm.row_id = bc.bc_type2app_elm      
     
      
     where (bc.cust_name LIKE @sUserSearchText OR @sUserSearchText = '')
	 AND (bc.bc_type2app_elm = 268435518  and elm.elm_ref = 'FRANCHISE_AGENT')
        
      order by bc.cust_name  
	  
    goto Normal_Exit;       
                        
    Custom_Error_Exit:                      
     raiserror (@sCustomErrMsg, 0, 0) with nowait;              
                           
    Normal_Exit:            
                        
    end try                          
    begin catch                           
     select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                      
     raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                      
    end catch;    
    
    
