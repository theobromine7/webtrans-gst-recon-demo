CREATE  or alter  PROCEDURE lgt_sp_getDriverMasterEntityGraph          
    @nEntityRowId INT          
AS          
BEGIN          
    SET NOCOUNT ON;          
          
    SELECT       
        dm.row_id,      
        dm.empl_no,      
        dm.name,      
        dm.mobile,      
        dm.home_phone,      
        dm.email,      
        dm.address,      
        dm.address_line2,      
      
        -- Country      
        dm.country          AS Country_Code,      
        ctry.country_name   AS Country_Text,      
      
        -- Area      
        dm.area_pincode     AS AreaPincode_Code,      
        ar.name             AS AreaPincode_Text,      
        ar.pincode          AS AreaPincode_Value, -- optional extra field      
      
        -- State      
        dm.state            AS State_Code,      
        st.state_name       AS State_Text,      
      
        -- City      
        dm.city             AS City_Code,      
        ct.city_name        AS City_Text,      
      
        dm.pincode,      
        dm.dlno,      
        dm.aadhaarno,      
        dm.pan_no,      
        dm.badge_no,      
        dm.license_class,      
      
        -- License State      
        dm.license_state    AS LicenseState_Code,      
        lst.state_name      AS LicenseState_Text,      
      
        dm.dl_remarks,      
        dm.current_trip,      
      
        -- Status      
        dm.status           AS Status_Code,      
        sstatus.name        AS Status_Text,      
      
        dm.salary,      
      
        -- Salary Type      
        dm.salary_type      AS SalaryType_Code,      
        ssalary.name        AS SalaryType_Text,      
      
        dm.leave_date,      
        dm.bank_account_number,      
        dm.bank_ifsc_number,      
        dm.bank_name,      
        dm.esi_percentage,      
        dm.pf_percentage,      
        dm.insurance_number,      
        dm.esi_number,      
        dm.pf_number,      
        dm.qualification,      
        dm.blood_group,      
        dm.languages,      
        dm.other_training,      
        dm.certificates,      
        dm.ref_name,      
        dm.ref_phone_number      
    FROM tbl_driver_master dm      
        LEFT JOIN tbl_app_list_elm sstatus       
            ON dm.status = sstatus.row_id      
        LEFT JOIN tbl_app_list_elm ssalary       
            ON dm.salary_type = ssalary.row_id      
        LEFT JOIN tbl_country ctry       
            ON dm.country = ctry.row_id      
        LEFT JOIN tbl_state st       
            ON dm.state = st.row_id      
        LEFT JOIN tbl_city ct       
            ON dm.city = ct.row_id      
        LEFT JOIN tbl_state lst      
            ON dm.license_state = lst.row_id      
        LEFT JOIN tbl_area ar       
            ON dm.area_pincode = ar.row_id      
    WHERE dm.row_id = @nEntityRowId       
 select     
 doc.docpath,    
 doc.row_id,  
 doc.renueamt,
 doc.rowid2drivermstr,    
 doc.doctype2applist,    
 doc.doctype2applist as DocType2AppList_Code,    
 a.name as DocType2AppList_Text,    
 doc.filename    
 from tbl_driver_documents doc   
 join tbl_app_list_elm a    
 on a.row_id=doc.doctype2applist    
 where rowid2drivermstr=@nEntityRowId  
     
END 