IF EXISTS (
    SELECT 1 
    From sys.objects 
    Where LOWER(name) = LOWER('lgt_sp_getEmployeeListData') 
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_getEmployeeListData;
END
GO

-- lgt_sp_getEmployeeListData '2025-12-09','2025-12-22',268436333,268435552,'%%'
CREATE PROCEDURE lgt_sp_getEmployeeListData      
(      
    @FromDate datetime,
	@ToDate datetime,
	@nLoginBranch INT , 
    @nLoginUser INT = 0, 
    @sUmbrellAsearchText VARCHAR(30) 
)      
As      
BEGIN      
    SET NOCOUNT On;      

    SELECT 
        d.row_id,
        IsNull(d.empl_no, '') As 'Employee No',
        IsNull(d.name, '') As 'Driver Name',
        IsNull(d.dlno, '') As 'DL Number',
        IsNull(st_state.state_name, '') As 'State',
        IsNull(ct.city_name, '') As 'City',
        IsNull(st_salary.name, '') As 'Salary Type',
        IsNull(st_status.name, '') As 'Status',
        IsNull(d.mobile, '') As 'Mobile No',
        IsNull(d.address, '') As 'Address'
    From tbl_employee_master d  
        Left Join TBL_STATE st_state 
            On d.state = st_state.row_id  
        Left Join TBL_CITY ct 
            On d.city = ct.row_id  
        Left Join TBL_APP_LIST_ELM st_salary 
            On d.salary_type = st_salary.row_id  
        Left Join TBL_APP_LIST_ELM st_status 
            On d.status = st_status.row_id  
    Where 
        @sUmbrellAsearchText IS NULL  
        or @sUmbrellAsearchText = ''      
        or d.name LIKE '%' + @sUmbrellAsearchText + '%'      
        or d.dlno LIKE '%' + @sUmbrellAsearchText + '%' 
        or d.mobile LIKE '%' + @sUmbrellAsearchText + '%' 
		--and  d.createdby_branch=@nLoginBranch
		AND (IsNull(NULLIF(@FromDate, ''), NULL) IS NULL or d.created_date >= CAsT(@FromDate As DATE))
  AND 
  (IsNull(NULLIF(@ToDate, ''), NULL) IS NULL or d.created_date <= CAsT(@ToDate As DATE))
    orDER BY 
        d.row_id DESC;

    PRINT('Driver data fetched successfully');
END
GO
