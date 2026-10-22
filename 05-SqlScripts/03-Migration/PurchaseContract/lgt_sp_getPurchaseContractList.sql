  
  -- lgt_sp_getPurchaseContractList '%%'
Create procedure lgt_sp_getPurchaseContractList  
 --@nLoginBranch int,  
 @sUmbrellaSearchText varchar(30)  
  
as  
begin  
declare @livedate as date ='' 
declare @searchPattern varchar(34) = '%' + @sUmbrellaSearchText + '%';
 SELECT TOP 1000  
    cnthp.row_id as RowId,
    isnull(cnthp.contract_id,'') as ContractId,
	isnull(bc.cust_name,'') as Customer,
	isnull(cnthp.description,'') as Description,
    isnull(convert(varchar, cnthp.start_date, 120), '') as StartDate,
	isnull(convert(varchar, cnthp.end_date, 120), '') as EndDate
FROM 
    tbl_contract_head_purchase cnthp
JOIN 
    tbl_bus_cust bc ON cnthp.customer2bus_cust = bc.row_id
WHERE 
    --cnths.branch2branch  = @nLoginBranch
  CAST(cnthp.create_date AS DATE) > @livedate   
 and  1 = case  
   when @sUmbrellaSearchText ='%' then 1  
   when cnthp.contract_id like @searchPattern then 1  
   when bc.cust_name like @searchPattern then 1  
   else 0  
  end     
 order by cnthp.create_date desc;  
end;  
  