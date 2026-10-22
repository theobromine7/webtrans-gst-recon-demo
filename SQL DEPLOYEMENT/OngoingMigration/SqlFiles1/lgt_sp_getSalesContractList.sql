  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getSalesContractList') and type = 'P')
begin
 drop procedure lgt_sp_getSalesContractList;
end
go

  -- lgt_sp_getSalesContractList '45677999999'
CREATE procedure lgt_sp_getSalesContractList  
 --@nLoginBranch int,  
 @sUmbrellaSearchText varchar(30)  
  
as  
begin  
declare @livedate as date ='' 
declare @searchPattern varchar(34) = '%' + @sUmbrellaSearchText + '%';
 SELECT TOP 1000  
    cnths.row_id as RowId,
    isnull(cnths.contract_id,'') as ContractId,
	isnull(bc.cust_name,'') 
    + case 
    when bc.note is not null and ltrim(rtrim(bc.note)) <> '' 
    then ' - ' + bc.note 
    else '' 
  end as Customer,
  isnull(cs.name,'') as ContractType,
    isnull(cse.name,'') as ContractState,

	--isnull(cnths.description,'') as Description,
    isnull(convert(varchar, cnths.start_date, 120), '') as StartDate,
	isnull(convert(varchar, cnths.end_date, 120), '') as EndDate
FROM 
    tbl_contract_head cnths
LEFT JOIN 
    tbl_bus_cust bc ON cnths.customer2bus_cust = bc.row_id
LEFT JOIN 
    TBL_APP_LIST_ELM cs ON cnths.ContractType_2app_list_elm= cs.row_id
LEFT JOIN 
    TBL_APP_LIST_ELM cse ON cnths.status2app_elm= cse.row_id

WHERE 
    --cnths.branch2branch  = @nLoginBranch
  CAST(cnths.create_date AS DATE) > @livedate   
 and  1 = case  
   when @sUmbrellaSearchText ='%' then 1  
   when cnths.contract_id like @searchPattern then 1  
   when bc.cust_name like @searchPattern then 1  
   else 0  
  end     
 order by cnths.create_date desc;  
end;  
  