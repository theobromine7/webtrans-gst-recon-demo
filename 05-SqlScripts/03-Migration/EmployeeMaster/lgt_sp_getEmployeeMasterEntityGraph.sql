IF EXISTS (SELECT 1 From sys.objects Where LOWER(name) = 'lgt_sp_getEmployeeMasterEntityGraph' AND type = 'P')
BEGIN
    DROP Procedure lgt_sp_getEmployeeMasterEntityGraph;
End
GO
-- lgt_sp_getEmployeeMasterEntityGraph 2000
CREATE PROCEDURE lgt_sp_getEmployeeMasterEntityGraph  
(
    @nEntityRowId INT   
)
As          
BEGIN          
    SET NOCOUNT On;          
          
    SELECT       
        dm.row_id,      
        dm.empl_no,      
        dm.name,      
        dm.mobile,      
        dm.home_phOne,      
        dm.email,      
        dm.address, 
		dm.groupname,
        dm.address_line2,
		dm.type2app_elm As Type_Code,
		(select name from TBL_APP_LIST_ELM where row_id = dm.type2app_elm) As Type_Text,
        dm.country          As Country_Code,      
        ctry.country_name   As Country_Text,           
        dm.area_pincode     As AreaPincode_Code,      
        ar.name             As AreaPincode_Text,      
        ar.pincode          As AreaPincode_Value,           
        dm.state            As State_Code,      
        st.state_name       As State_Text,            
        dm.city             As City_Code,      
        ct.city_name        As City_Text,      
        dm.pincode,      
        dm.dlno,      
        dm.aadhaarno,      
        dm.pan_no,      
        dm.badge_no, 
		dm.ref_phone_number,
		dm.joining_date,
		dm.leave_date,
		dm.home_phone,
		dm.current_trip,
        dm.license_class,           
        dm.license_state    As LicenseState_Code,      
        lst.state_name      As LicenseState_Text,      
        dm.dl_remarks,      
        dm.current_trip,          
        dm.status           As Status_Code,      
        sstatus.name        As Status_Text,      
        dm.salary,           
        dm.salary_type      As SalaryType_Code,      
        ssalary.name        As SalaryType_Text,      
        dm.leave_date,      
        dm.bank_account_number,      
        dm.bank_ifsc_number,      
        dm.bank_name,      
        dm.esi_percentage,      
        dm.pf_percentage,      
        dm.insurance_number,      
        dm.esi_number,      
        dm.pf_number,      
        dm.qualificatiOn,      
        dm.blood_group,      
        dm.languages,      
        dm.other_training,      
        dm.certificates,      
        dm.ref_name,      
        dm.ref_phOne_number    
		 ,dm.emp2ledger as Ledger_Code
		,isnull(ld.sub_name,'') as Ledger_text,
    dm.created_by         As CreatedBy_Code,
    isnull(cu.First_Name,'') As CreatedBy_Text,
    dm.created_date,                          -- CHANGED: removed "As CreatedDate"
    dm.created_ip,                            -- CHANGED: removed "As CreatedIP"

    dm.updated_by         As UpdatedBy_Code,
    isnull(uu.First_Name,'') As UpdatedBy_Text,
    dm.updated_date,                          -- CHANGED: removed "As UpdatedDate"
    dm.updated_ip 
    From tbl_employee_mAster dm      
        Left Join tbl_app_list_elm sstatus       
            On dm.status = sstatus.row_id      
        Left Join tbl_app_list_elm ssalary       
            On dm.salary_type = ssalary.row_id      
        Left Join tbl_country ctry       
            On dm.country = ctry.row_id      
        Left Join tbl_state st       
            On dm.state = st.row_id      
        Left Join tbl_city ct       
            On dm.city = ct.row_id      
        Left Join tbl_state lst      
            On dm.license_state = lst.row_id      
        Left Join tbl_area ar       
            On dm.area_pincode = ar.row_id 
			left join TBL_LEDGERS ld
			on ld.row_id=dm.emp2ledger
			Left Join TBL_USER cu On cu.row_id = dm.created_by   -- NEW
    Left Join TBL_USER uu On uu.row_id = dm.updated_by   
    Where dm.row_id = @nEntityRowId 
	
 select     
 doc.docpath,    
 doc.row_id,
 doc.validfrom,
 doc.validupto,
 doc.renueamt,
 doc.Doc_No,
 doc.Doc_Remark,
 doc.rowid2employee_master,   
 doc.img_name,
 doc.attachmentid,
 doc.img_extension,
 doc.doctype2applist,    
 doc.doctype2applist As DocType2AppList_Code,    
 a.name As DocType2AppList_Text,    
 doc.filename    
 From tbl_employee_documents doc   
 join tbl_app_list_elm a    
 On a.row_id=doc.doctype2applist    
 Where rowid2employee_master=@nEntityRowId  
     
End 


