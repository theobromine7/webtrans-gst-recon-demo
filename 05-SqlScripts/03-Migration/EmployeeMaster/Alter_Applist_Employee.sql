IF NOT EXISTS (SELECT 1 FROM tbl_app_list WHERE name = 'DRIVER_STATUS')
BEGIN
    INSERT INTO tbl_app_list (row_id, name, list_ref, createdate, updatedate)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'driver_status', 'DRIVER_STATUS', NULL, NULL
    FROM tbl_app_list;
END
IF NOT EXISTS (SELECT 1 FROM tbl_app_list WHERE name = 'SALARY_TYPE')
BEGIN
    INSERT INTO tbl_app_list (row_id, name, list_ref, createdate, updatedate)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'Salary_Type', 'SALARY_TYPE', NULL, NULL
    FROM tbl_app_list;
END

IF NOT EXISTS (SELECT 1 FROM tbl_app_list WHERE name = 'DRIVER_DOCTYPE')
BEGIN
    INSERT INTO tbl_app_list (row_id, name, list_ref, createdate, updatedate)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'Driver_Doctype', 'DRIVER_DOCTYPE', NULL, NULL
    FROM tbl_app_list;
END

IF NOT EXISTS (SELECT 1 FROM tbl_app_list WHERE name = 'EMPLOYEE_TYPE')
BEGIN
    INSERT INTO tbl_app_list (row_id, name, list_ref, createdate, updatedate)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'Employee Type', 'EMPLOYEE_TYPE', NULL, NULL
    FROM tbl_app_list;
END

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE name = 'Active' AND list_elm2app_list = (
        SELECT row_id FROM tbl_app_list WHERE name = 'driver_status' ))
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id),0) + 1,'Active',1,'ACTIVE',1,1,(SELECT row_id FROM tbl_app_list WHERE name = 'driver_status'),
        '', GETDATE(), GETDATE(), 0
    FROM TBL_APP_LIST_ELM;
END

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE name = 'Inactive' AND list_elm2app_list = (
        SELECT row_id FROM tbl_app_list WHERE name = 'driver_status' ))
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id),0) + 1,'Inactive',1,'INACTIVE',1,1,(SELECT row_id FROM tbl_app_list WHERE name = 'driver_status'),
        '', GETDATE(), GETDATE(), 0
    FROM TBL_APP_LIST_ELM;
END

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE name = 'Hold' AND list_elm2app_list = (
        SELECT row_id FROM tbl_app_list WHERE name = 'driver_status' ))
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id),0) + 1,'Hold',1,'HOLD',1,1,(SELECT row_id FROM tbl_app_list WHERE name = 'driver_status'),
        '', GETDATE(), GETDATE(), 0
    FROM TBL_APP_LIST_ELM;
END

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE name = 'Resign' AND list_elm2app_list = (
        SELECT row_id FROM tbl_app_list WHERE name = 'driver_status' ))
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id),0) + 1,'Resign',1,'RESIGN',1,1,(SELECT row_id FROM tbl_app_list WHERE name = 'driver_status'),
        '', GETDATE(), GETDATE(), 0
    FROM TBL_APP_LIST_ELM;
END

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE name = 'Suspend' AND list_elm2app_list = (
        SELECT row_id FROM tbl_app_list WHERE name = 'driver_status' ))
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id),0) + 1,'Suspend',1,'SUSPEND',1,1,(SELECT row_id FROM tbl_app_list WHERE name = 'driver_status'),
        '', GETDATE(), GETDATE(), 0
    FROM TBL_APP_LIST_ELM;
END

--salary type 
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE name = 'Daily' AND list_elm2app_list = (
        SELECT row_id FROM tbl_app_list WHERE name = 'Salary_Type' ))
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id),0) + 1,'Daily',1,'DAILY',1,1,(SELECT row_id FROM tbl_app_list WHERE name = 'Salary_Type'),
        '', GETDATE(), GETDATE(), 0
    FROM TBL_APP_LIST_ELM;
END

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE name = 'Weekly' AND list_elm2app_list = (
        SELECT row_id FROM tbl_app_list WHERE name = 'Salary_Type' ))
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id),0) + 1,'Weekly',1,'WEEKLY',1,1,(SELECT row_id FROM tbl_app_list WHERE name = 'Salary_Type'),
        '', GETDATE(), GETDATE(), 0
    FROM TBL_APP_LIST_ELM;
END

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE name = 'Monthly' AND list_elm2app_list = (
        SELECT row_id FROM tbl_app_list WHERE name = 'Salary_Type' ))
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id),0) + 1,'Monthly',1,'MONTHLY',1,1,(SELECT row_id FROM tbl_app_list WHERE name = 'Salary_Type'),
        '', GETDATE(), GETDATE(), 0
    FROM TBL_APP_LIST_ELM;
END

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE name = 'Yearly' AND list_elm2app_list = (
        SELECT row_id FROM tbl_app_list WHERE name = 'Salary_Type' ))
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id),0) + 1,'Yearly',1,'YEARLY',1,1,(SELECT row_id FROM tbl_app_list WHERE name = 'Salary_Type'),
        '', GETDATE(), GETDATE(), 0
    FROM TBL_APP_LIST_ELM;
END

--Designation

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE name = 'Driver' AND list_elm2app_list = (
        SELECT row_id FROM tbl_app_list WHERE name = 'Employee Type' ))
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id),0) + 1,'Driver',1,'DRIVER',1,1,(SELECT row_id FROM tbl_app_list WHERE name = 'Employee Type'),
        '', GETDATE(), GETDATE(), 0
    FROM TBL_APP_LIST_ELM;
END
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE name = 'Others' AND list_elm2app_list = (
        SELECT row_id FROM tbl_app_list WHERE name = 'Employee Type' ))
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id),0) + 1,'Others',1,'OTHERS',1,1,(SELECT row_id FROM tbl_app_list WHERE name = 'Employee Type'),
        '', GETDATE(), GETDATE(), 0
    FROM TBL_APP_LIST_ELM;
END


--Doc type 
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE name = 'Aadhar Card' AND list_elm2app_list = (
        SELECT row_id FROM tbl_app_list WHERE name = 'Driver_Doctype' ))
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id),0) + 1,'Aadhar Card',1,'AADHAAR CARD',1,1,(SELECT row_id FROM tbl_app_list WHERE name = 'Driver_Doctype'),
        '', GETDATE(), GETDATE(), 0
    FROM TBL_APP_LIST_ELM;
END
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE name = 'Driving License' AND list_elm2app_list = (
        SELECT row_id FROM tbl_app_list WHERE name = 'Driver_Doctype' ))
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id),0) + 1,'Driving License',1,'DRIVING LICENSE',1,1,(SELECT row_id FROM tbl_app_list WHERE name = 'Driver_Doctype'),
        '', GETDATE(), GETDATE(), 0
    FROM TBL_APP_LIST_ELM;
END
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE name = 'Pan Card' AND list_elm2app_list = (
        SELECT row_id FROM tbl_app_list WHERE name = 'Driver_Doctype' ))
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id),0) + 1,'Pan Card',1,'PAN CARD',1,1,(SELECT row_id FROM tbl_app_list WHERE name = 'Driver_Doctype'),
        '', GETDATE(), GETDATE(), 0
    FROM TBL_APP_LIST_ELM;
END
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE name = 'Passport Details' AND list_elm2app_list = (
        SELECT row_id FROM tbl_app_list WHERE name = 'Driver_Doctype' ))
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id),0) + 1,'Passport Details',1,'PASSPORTDETAILS',1,1,(SELECT row_id FROM tbl_app_list WHERE name = 'Driver_Doctype'),
        '', GETDATE(), GETDATE(), 0
    FROM TBL_APP_LIST_ELM;
END