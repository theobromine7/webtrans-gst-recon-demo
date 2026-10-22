if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getDocketTatList') and type = 'P')
begin
 drop procedure lgt_sp_getDocketTatList;
end
go
-- lgt_sp_getDocketTatList '%'
create PROCEDURE lgt_sp_getDocketTatList (
 --@dFromDate date,                  
 --@dToDate date,
 @sUmbrellaSearchText varchar(30)
)
AS
BEGIN
  SELECT TOP 1000 

    dt.row_id AS RowId,
    isnull(b1.branch_name,'') AS FromBranch,
    isnull(b2.branch_name,'') AS ToBranch,
    isnull(c1.city_name,'') AS FromCity,
    isnull(c2.city_name,'') AS ToCity,
    dt.from_km As FromKm,
    dt.to_km As ToKm,
    isnull(cus.cust_name,'') AS Customer,
    isnull(dt.tatdays_internal,0) As TatDaysInternal,
    isnull(dt.tatdays_customer,0) As TatDaysCustomer,
    isnull(dt.cutoff_time,'') As CutOfftime,
	isnull(dt.DktFlag, 0) AS DktFlag

  FROM tbl_docket_tat dt

  left JOIN TBL_BRANCH b1 with (nolock) ON dt.from_branch2branch = b1.row_id
  left JOIN TBL_BRANCH b2 with (nolock) ON dt.to_branch2branch = b2.row_id
  left JOIN TBL_CITY c1 with (nolock) ON dt.from_city2city = c1.row_id
  left JOIN TBL_CITY c2 with (nolock) ON dt.to_city2city = c2.row_id
  left JOIN TBL_BUS_CUST cus with (nolock) ON dt.customer2bus_cust = cus.row_id

  WHERE (cus.cust_name LIKE '%' + @sUmbrellaSearchText + '%'
  OR b1.branch_name LIKE '%' + @sUmbrellaSearchText + '%'
  OR b2.branch_name LIKE '%' + @sUmbrellaSearchText + '%'
  OR c1.city_name LIKE '%' + @sUmbrellaSearchText + '%'
  OR c2.city_name LIKE '%' + @sUmbrellaSearchText + '%')
  --And (isnull(@dFromDate, '') = '' or dt.createdDate >= CAST(@dFromDate AS DATE))
  --And (isnull(@dToDate, '') = '' or dt.createdDate >= CAST(@dToDate AS DATE))

  -- Add more OR conditions for other searchable columns if needed
  ORDER BY dt.row_id DESC;
END;













