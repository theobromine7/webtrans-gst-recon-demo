  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectCustomerMulti') and type = 'P')
begin
   drop procedure lgt_sp_SelectCustomerMulti;
end
go  
 -- exec [lgt_sp_SelectCustomerMulti] 200,'%','','',0,'268435552,268575195'
Create procedure [dbo].[lgt_sp_SelectCustomerMulti]        
(                        
 @nTopRows int,                        
 @sUserSearchText varchar(30),                        
 @sUmbrellaSearchText varchar(30),                        
 @sExcludeRowIds varchar(2000) ,                 
 @LoginUserRowId  int =0 ,
 @ExcludeCode VARCHAR(max) = ''
)      
                   
as                            
begin try                            
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                    
   declare @CustRowId int;
  select @CustRowId= row_id from TBL_APP_LIST_ELM where name like '%Corporate Customer%'
  --select @CustRowId
	  select  a.row_id as Code, a.cust_name as Text from tbl_bus_cust a  
	    -- left JOIN tbl_app_list_elm c ON a.bc_type2app_elm = c.row_id   

	  where  a.row_id in (select warehouse2bus_cust from tbl_warehouseStock) and a.bc_type2app_elm = @CustRowId
	      and (
            ISNULL(@ExcludeCode, '') = ''
            OR a.row_id NOT IN (
                SELECT TRY_CAST(items AS INT) FROM dbo.Split(@ExcludeCode, ',')
                WHERE ISNUMERIC(items) = 1
            )
        )
       
        AND a.cust_name LIKE @sUserSearchText
    ORDER BY a.cust_name;

goto Normal_Exit;         
                      
Custom_Error_Exit:                        
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                
                         
Normal_Exit:              
                      
end try                            
begin catch                             
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                        
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                        
end catch;