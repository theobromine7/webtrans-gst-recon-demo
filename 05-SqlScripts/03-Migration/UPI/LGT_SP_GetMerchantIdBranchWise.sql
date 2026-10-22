if exists(select 1 from sys.objects where lower(name) = 'LGT_SP_GetMerchantIdBranchWise' and type = 'P')
begin
   drop procedure LGT_SP_GetMerchantIdBranchWise;
end

go
CREATE procedure LGT_SP_GetMerchantIdBranchWise    -- SP_GetMerchantIdBranchWise 'CS2200226503'          
@chal_row_id varchar(50)           
as            
begin          
select  isnull(cust.phone_nos,0) as phone_nos ,br.branch_name,MR.Merchant_Id ,MR.Merchant_Key from TBL_CHALLEN_HEAD_SALES ch with(nolock)      
left join tbl_bus_cust cust with(nolock) on ch.chal_for2bus_cust=cust.row_id          
left join  tbl_branch br with(nolock) on br.row_id =ch.chal_createdby2branch         
left JOIN tbl_Branchwise_MerchantId_Phonepay MR WITH(NOLOCK) ON MR.BranchRow_id=BR.row_id where (ch.challen_id=@chal_row_id)                 
end  
  
  
  
  