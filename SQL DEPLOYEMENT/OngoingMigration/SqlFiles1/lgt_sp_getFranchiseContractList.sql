  
  -- lgt_sp_getFranchiseContractList '%%'
Create procedure lgt_sp_getFranchiseContractList  
 --@nLoginBranch int,  
 @sUmbrellaSearchText varchar(30)  
  
as  
begin  
declare @livedate as date ='' 
declare @searchPattern varchar(34) = '%' + @sUmbrellaSearchText + '%';
 SELECT TOP 1000  
    cnthf.row_id as RowId,
    isnull(cnthf.contract_id,'') as ContractId,
	isnull(bc.cust_name,'') as Customer,
	isnull(cnthf.description,'') as Description,
    isnull(convert(varchar, cnthf.start_date, 120), '') as StartDate,
	isnull(convert(varchar, cnthf.end_date, 120), '') as EndDate
FROM 
    tbl_contract_head_franchise cnthf
JOIN 
    tbl_bus_cust bc ON cnthf.customer2bus_cust = bc.row_id
WHERE 
    --cnths.branch2branch  = @nLoginBranch
  CAST(cnthf.create_date AS DATE) > @livedate   
 and  1 = case  
   when @sUmbrellaSearchText ='%' then 1  
   when cnthf.contract_id like @searchPattern then 1  
   when bc.cust_name like @searchPattern then 1  
   else 0  
  end     
 order by cnthf.create_date desc;  
end;  
  