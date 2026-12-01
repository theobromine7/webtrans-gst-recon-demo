CREATE OR ALTER PROCEDURE dbo.lgt_sp_getEntityGraphTripExpense  
(  
    @nEntityRowId INT  
)  
AS  
BEGIN  
    SET NOCOUNT ON;  
  
    SELECT distinct  
        thead.row_id,  
        thead.expense_id,  
        thead.description,  
        thead.remark,  
      
  
        -- Vehicle  
        thead.vehicle2vehicle_master AS Vehicle_Code,  
        (SELECT vm.rto_no   
         FROM TBL_VEHICLE_MASTER vm WITH (NOLOCK)   
         WHERE vm.row_id = thead.vehicle2vehicle_master) AS Vehicle_Text,  
  
    -- Lhs  
        thead.lhs_id2lhs_head AS LhsHead_Code,  
        (SELECT lh.lhs_no  
         FROM TBL_LHS_HEAD lh WITH (NOLOCK)   
         WHERE lh.row_id = thead.lhs_id2lhs_head) AS LhsHead_Text,  
        thead.Doc_Type2app_list AS DocType_Code,
        CASE
            WHEN thead.lhs_id2lhs_head IS NOT NULL THEN 'LHS'
            WHEN EXISTS (SELECT 1 FROM TBL_TEMPOSHEET_HEAD ts WITH (NOLOCK) WHERE ts.row_id = thead.Doc_Id) THEN 'DRS'
            WHEN EXISTS (SELECT 1 FROM TBL_LHS_HEAD lh WITH (NOLOCK) WHERE lh.row_id = thead.Doc_Id) THEN 'LHS'
            ELSE COALESCE((SELECT elm.name FROM TBL_APP_LIST_ELM elm WITH (NOLOCK)
                           WHERE elm.row_id = thead.Doc_Type2app_list), '')
        END AS DocType_Text,
        COALESCE(thead.Doc_Id, thead.lhs_id2lhs_head) AS DocNo_Code,
        CASE
            WHEN thead.lhs_id2lhs_head IS NULL
                 AND EXISTS (SELECT 1 FROM TBL_TEMPOSHEET_HEAD ts WITH (NOLOCK) WHERE ts.row_id = thead.Doc_Id)
                THEN (SELECT ts.temposheet_no FROM TBL_TEMPOSHEET_HEAD ts WITH (NOLOCK)
                      WHERE ts.row_id = thead.Doc_Id)
            ELSE (SELECT lh.lhs_no FROM TBL_LHS_HEAD lh WITH (NOLOCK)
                  WHERE lh.row_id = COALESCE(thead.Doc_Id, thead.lhs_id2lhs_head))
        END AS DocNo_Text,
        -- Trip  
        thead.trip_id2trip_head AS TripHead_Code,  
        (SELECT trip.trip_id   
         FROM tbl_trip trip WITH (NOLOCK)   
         WHERE trip.row_id = thead.trip_id2trip_head) AS TripHead_Text,  
  
        -- Charge Head  
        thead.charge2charge_head AS ChargeHead_Code,  
        (SELECT ch.title   
         FROM TBL_CHRG_HEAD ch WITH (NOLOCK)   
         WHERE ch.row_id = thead.charge2charge_head) AS ChargeHead_Text,  
  
        thead.amount,  
  
        -- Payment Mode  
        thead.payment_mode2app_elm AS PaymentMode_Code,  
        (SELECT elm.name   
         FROM TBL_APP_LIST_ELM elm WITH (NOLOCK)   
         WHERE elm.row_id = thead.payment_mode2app_elm) AS PaymentMode_Text,  

        -- Bank / Ledger
        thead.bankledger2ledger AS BankName_Code,
        (SELECT ledger.sub_name
         FROM TBL_LEDGERS ledger WITH (NOLOCK)
         WHERE ledger.row_id = thead.bankledger2ledger) AS BankName_Text,
  
        thead.transaction_date,  
        thead.transaction_id,  
  
        -- Approval Status  
        thead.approval_status2app_elm AS ApprovalStatus_Code,  
        (SELECT elm.elm_ref   
         FROM TBL_APP_LIST_ELM elm WITH (NOLOCK)   
         WHERE elm.row_id = thead.approval_status2app_elm) AS ApprovalStatus_Text,  
  
        -- Status  
        thead.status2app_elm AS OpsStatus_Code,  
        (SELECT elm.name   
         FROM TBL_APP_LIST_ELM elm WITH (NOLOCK)   
         WHERE elm.row_id = thead.status2app_elm) AS OpsStatus_Text,  
  
        -- Branch  
        thead.create_branch2branch AS CreateBranch_Code,  
        (SELECT br.branch_name   
         FROM TBL_BRANCH br WITH (NOLOCK)   
         WHERE br.row_id = thead.create_branch2branch) AS CreateBranch_Text,  
  
        -- Dept  
        thead.dept2dept AS Dept_Code, '' As Dept_Text, 
        
  
        -- Business Account  
        thead.bus_acc2acc AS BusAccount_Code,  
        (SELECT a.bus_ac_id   
         FROM TBL_BUS_ACC a WITH (NOLOCK)   
         WHERE a.row_id = thead.bus_acc2acc) AS BusAccount_Text,  
  
        -- Financial Year  
        thead.fin_year2fin_year AS FinYear_Code,  
        (SELECT fy.year1   
         FROM TBL_FIN_YEAR fy WITH (NOLOCK)   
         WHERE fy.row_id = thead.fin_year2fin_year) AS FinYear_Text,  
  
        -- Audit fields  
        thead.create_date,  
        thead.create_user,  
        thead.modify_date,  
        thead.modify_user,
		thead.createdIp,
		thead.updatedIp
  
    FROM  
        TBL_TRIP_EXPENSE_DETAILS thead WITH (NOLOCK)  
    WHERE  
        thead.row_id = @nEntityRowId;  
END;  
