  
  
  if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_SelectCustomerSalesContract' and type = 'P')
begin
   drop procedure lgt_sp_SelectCustomerSalesContract;
end
--EXEC lgt_sp_SelectCustomerSalesContract  500,'%a%','%','',Sales;
--EXEC lgt_sp_SelectCustomerSalesContract  500,'%a%','%','',Purchase;
--EXEC lgt_sp_SelectCustomerSalesContract  500,'%a%','%','',Franchise;


go
CREATE procedure lgt_sp_SelectCustomerSalesContract   
(                    
 @nTopRows int,                    
 @sUserSearchText varchar(30),                    
 @sUmbrellaSearchText varchar(30),                    
 @sExcludeRowIds varchar(2000),
 @sContractTypeText  varchar(2000) = NULL
 -- @sLoginBranchRowId int                 
)                    
as                        
begin try                        
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '',                  
       @customer_type2app_elm int,@sales int,@purchase int, @franchise int;

	   select @sales   = row_id from TBL_APP_LIST_ELM where elm_ref in ('CORPORATE_CUSTOMER')
	   select @purchase   = row_id from TBL_APP_LIST_ELM where elm_ref in ('VEHICLE_AGENT')
	  select @franchise  = row_id from TBL_APP_LIST_ELM where elm_ref in ('FRANCHISE_AGENT')



 
 SELECT  top (@nTopRows)
    C.row_id AS Code, 
    CASE 
        WHEN C.note IS NOT NULL 
             AND LTRIM(RTRIM(C.note)) <> ''
        THEN C.cust_name + ' - ' + C.note
        ELSE C.cust_name
    END AS Text  
FROM TBL_BUS_CUST  C

   --inner join TBL_CNTR_HEAD  ct on c.row_id=ct.cntr_party2bus_cust
   --inner JOIN TBL_APP_LIST_ELM ALE ON ALE.row_id = c.bc_type2app_elm

  where         
     cust_name like @sUserSearchText 
	 and is_contract = 1
and (
      (@sContractTypeText = 'Sales'   
            and  (c.bc_type2app_elm IN (@sales))  
        )  
        OR   
        (@sContractTypeText = 'Purchase'   
           and  (c.bc_type2app_elm  IN ( @purchase ))  
        )
		 OR   
        (@sContractTypeText = 'Franchise'   
           and  (c.bc_type2app_elm   IN ( @franchise ))  
        )
)
	 	  -- ✅ FINAL FILTER
 --AND (
 --       @sContractTypeCode IS NULL
 --       OR ALE.row_id = @sContractTypeCode
 --    )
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







