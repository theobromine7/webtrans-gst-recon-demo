if exists(select 1 from sys.objects where lower(name) = 'LGT_SP_GetMerchantIdBranchWise' and type = 'P')
begin
   drop procedure LGT_SP_GetMerchantIdBranchWise;
end

go
CREATE procedure LGT_SP_GetMerchantIdBranchWise    -- SP_GetMerchantIdBranchWise 'CS2200226503'          
@chal_row_id varchar(50)           
as            
begin          
select  
 'RKTPLANAKAPALLI' as Merchant_Id ,'8a6fba97-de96-4fff-b90f-1bf3f5731cd6' as Merchant_Key                 
end  
  
  
  	---- 3301f586-d013-43f1-abc9-0938f3cf9508   --RKTPLADONI
  -- 8a6fba97-de96-4fff-b90f-1bf3f5731cd6  -- RKTPLANAKAPALLI