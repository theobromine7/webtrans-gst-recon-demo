IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = 'lgt_sp_employee_Report_grid' 
    AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_employee_Report_grid;
END
GO
--lgt_sp_employee_Report_grid  '',''
CREATE PROCEDURE lgt_sp_employee_Report_grid
(
    --@sFromDate VARCHAR(20) = NULL,
    --@sToDate   VARCHAR(20) = NULL,
    --@sEmpNo VARCHAR(MAX) = NULL,
    @sStatus VARCHAR(MAX) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    PRINT 'Start Employee SP';

    SELECT 
        emp.row_id,
 ISNULL(elm.name, 0) AS type2app_elm,
    ISNULL(emp.blood_group, '') AS blood_group,

    ISNULL(FORMAT(emp.joining_date,'dd/MM/yyyy'),'') AS joining_date,

    ISNULL(emp.empl_no, '') AS empl_no,
    ISNULL(emp.name, '') AS name,
    ISNULL(emp.mobile, '') AS mobile,
    ISNULL(emp.home_phone, '') AS home_phone,
    ISNULL(emp.email, '') AS email,
    ISNULL(emp.address, '') AS address,
    ISNULL(emp.address_line2, '') AS address_line2,
    ISNULL(emp.country, '') AS country,
    ISNULL(emp.state, '') AS state,
    ISNULL(emp.city, '') AS city,
    ISNULL(emp.pincode, '') AS pincode,

    ISNULL(emp.dlno, '') AS dlno,
    ISNULL(emp.aadhaarno, '') AS aadhaarno,
    ISNULL(emp.pan_no, '') AS pan_no,
    ISNULL(emp.badge_no, '') AS badge_no,

    ISNULL(emp.license_class, '') AS license_class,
    ISNULL(emp.license_state, '') AS license_state,
    ISNULL(emp.dl_remarks, '') AS dl_remarks,
    ISNULL(emp.current_trip, '') AS current_trip,

    ISNULL(emp.status, 0) AS status,
    ISNULL(emp.salary, 0) AS salary,
    ISNULL(emp.salary_type, '') AS salary_type,

    ISNULL(FORMAT(emp.leave_date,'dd/MM/yyyy'),'') AS leave_date,

    ISNULL(emp.bank_account_number, '') AS bank_account_number,
    ISNULL(emp.bank_ifsc_number, '') AS bank_ifsc_number,
    ISNULL(emp.bank_name, '') AS bank_name,

    ISNULL(emp.esi_percentage, 0) AS esi_percentage,
    ISNULL(emp.pf_percentage, 0) AS pf_percentage,

    ISNULL(emp.insurance_number, '') AS insurance_number,
    ISNULL(emp.esi_number, '') AS esi_number,
    ISNULL(emp.pf_number, '') AS pf_number,

    ISNULL(emp.qualification, '') AS qualification,
    ISNULL(emp.languages, '') AS languages,
    ISNULL(emp.other_training, '') AS other_training,
    ISNULL(emp.certificates, '') AS certificates,

    ISNULL(emp.ref_name, '') AS ref_name,
    ISNULL(emp.ref_phone_number, '') AS ref_phone_number,
    ISNULL(emp.area_pincode, '') AS area_pincode,

    ISNULL(emp.created_by, 0) AS created_by,
    ISNULL(FORMAT(emp.created_date,'dd/MM/yyyy HH:mm:ss'),'') AS created_date,
    ISNULL(emp.created_ip, '') AS created_ip,

    ISNULL(emp.updated_by, 0) AS updated_by,
    ISNULL(FORMAT(emp.updated_date,'dd/MM/yyyy HH:mm:ss'),'') AS updated_date,
    ISNULL(emp.updated_ip, '') AS updated_ip,

    ISNULL(emp.groupname, '') AS groupname,
	'' AS ReferenceAddress,
    '' AS Passport_No,
    '' AS Nrc,

        -- Document Aggregation
        ISNULL(doc.uploadimg_cnt,0) AS uploadimg_cnt,
        ISNULL(doc.attachment_id,'') AS attachment_id,

        NULL AS emp_ledger2ledgers,
        NULL AS experience,
        NULL AS employee_master2branch

    FROM tbl_employee_master emp

  left join TBL_APP_LIST_ELM elm on emp.type2app_elm  = elm.row_id

    LEFT JOIN (
        SELECT 
            rowid2employee_master,
            COUNT(*) AS uploadimg_cnt,
            MAX(attachmentid) AS attachment_id
        FROM tbl_employee_documents
        GROUP BY rowid2employee_master
    ) doc ON emp.row_id = doc.rowid2employee_master

    WHERE
	--    (
 --       (@sFromDate IS NULL OR @sFromDate = '')
 --       OR
 --       emp.joining_date >= CONVERT(DATE, @sFromDate)
 --   )
 --   AND
 --   (
 --       (@sToDate IS NULL OR @sToDate = '')
 --       OR
 --       emp.joining_date < DATEADD(DAY, 1, CONVERT(DATE, @sToDate))
 --   )
	--and
 --   (
 --       @sEmpNo IS NULL OR @sEmpNo = ''
 --       OR emp.empl_no LIKE '%' + @sEmpNo + '%'
 --   )
 --   AND
    (
        @sStatus IS NULL OR @sStatus = ''
        OR EXISTS (
            SELECT 1
            FROM dbo.fn_String_To_Table(@sStatus, ',', 1)
            WHERE CAST(val AS INT) = emp.type2app_elm
        )
    )

    ORDER BY emp.row_id DESC;

    PRINT 'SP Completed';

END
GO