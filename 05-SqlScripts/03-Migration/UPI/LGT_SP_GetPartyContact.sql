if exists(select 1 from sys.objects where lower(name) = 'LGT_SP_GetPartyContact' and type = 'P')
begin
   drop procedure LGT_SP_GetPartyContact;
end

go
CREATE procedure LGT_SP_GetPartyContact     
-- SP_GetPartyContact 'CS2200167778'     
@chal_row_id varchar(50)      
as       
begin      
select isnull(cust.phone_nos,0) as phone_nos ,br.branch_name from TBL_CHALLEN_HEAD_SALES ch with(nolock)      
left join tbl_bus_cust cust with(nolock) on ch.chal_for2bus_cust=cust.row_id     
left join  tbl_branch br with(nolock) on br.row_id =ch.chal_createdby2branch    
where (  ch.challen_id=@chal_row_id)      
       
end    
    