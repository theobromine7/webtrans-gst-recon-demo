IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = LOWER('lgt_sp_getDriverListData') 
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_getDriverListData;
END
GO

CREATE PROCEDURE lgt_sp_getDriverListData      
(      
    @FromDate datetime,
	@ToDate datetime,
	@nLoginBranch INT , 
    @nLoginUser INT = 0, 
    @sUmbrellaSearchText VARCHAR(30) 
)      
AS      
BEGIN      
    SET NOCOUNT ON;      

    SELECT 
        d.row_id,

        ISNULL(d.empl_no, '') AS 'Employee No',
        ISNULL(d.name, '') AS 'Driver Name',
        ISNULL(d.dlno, '') AS 'DL Number',
        ISNULL(st_state.state_name, '') AS 'State',
        ISNULL(ct.city_name, '') AS 'City',
        ISNULL(st_salary.name, '') AS 'Salary Type',
        ISNULL(st_status.name, '') AS 'Status',
        ISNULL(d.mobile, '') AS 'Mobile No',
        ISNULL(d.address, '') AS 'Address'
        --ISNULL(d.license_expiry_date, '') AS 'License Expiry Date'
        --ISNULL(d.joining_date, '') AS 'Joining Date'
		--select * from tbl_driver_master
    FROM dbo.tbl_driver_master d  
        LEFT JOIN dbo.TBL_STATE st_state 
            ON d.state = st_state.row_id  
        LEFT JOIN dbo.TBL_CITY ct 
            ON d.city = ct.row_id  
        LEFT JOIN dbo.TBL_APP_LIST_ELM st_salary 
            ON d.salary_type = st_salary.row_id  
        LEFT JOIN dbo.TBL_APP_LIST_ELM st_status 
            ON d.status = st_status.row_id  
    WHERE 
        @sUmbrellaSearchText IS NULL  
        OR @sUmbrellaSearchText = ''      
        OR d.name LIKE '%' + @sUmbrellaSearchText + '%'      
        OR d.dlno LIKE '%' + @sUmbrellaSearchText + '%' 
        OR d.mobile LIKE '%' + @sUmbrellaSearchText + '%' 
		--and  d.createdby_branch=@nLoginBranch
		AND (ISNULL(NULLIF(@FromDate, ''), NULL) IS NULL OR d.created_date >= CAST(@FromDate AS DATE))
  AND 
  (ISNULL(NULLIF(@ToDate, ''), NULL) IS NULL OR d.created_date <= CAST(@ToDate AS DATE))
    ORDER BY 
        d.row_id DESC;

    PRINT('Driver data fetched successfully');
END
GO
