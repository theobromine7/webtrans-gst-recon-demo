  
  -- lgt_sp_SelectCustomer 1500,'%','%%',''
  if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectCustomerFranchiseContract' and type = 'P')
begin
   drop procedure lgt_sp_SelectCustomerFranchiseContract;
end

go
 -- lgt_sp_SelectCustomerFranchiseContract 1000,'%','%',''
CREATE procedure lgt_sp_SelectCustomerFranchiseContract   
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
      declare @customer_type2app_elm int;    
 select top (@nTopRows)                    
  row_id as Code, cust_name as Text  from TBL_BUS_CUST        
  where         
     cust_name like @sUserSearchText 
	 and bc_type2app_elm = 268435518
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