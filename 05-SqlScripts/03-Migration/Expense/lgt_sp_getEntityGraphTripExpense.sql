 IF OBJECT_ID('dbo.lgt_sp_getEntityGraphTripExpense', 'P') IS NOT NULL
    DROP PROCEDURE dbo.lgt_sp_getEntityGraphTripExpense;
GO 
CREATE PROCEDURE [dbo].[lgt_sp_getEntityGraphTripExpense]    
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
     
    thead.bankledger2ledger AS BankName_Code,    
        (SELECT lh.sub_name    
         FROM TBL_LEDGERS lh WITH (NOLOCK)     
         WHERE lh.row_id = thead.bankledger2ledger) AS BankName_Text,   
  
  
        -- Trip    
        thead.trip_id2trip_head AS TripHead_Code,    
        (SELECT trip.tripid     
         FROM TBL_TRIP_HEAD trip WITH (NOLOCK)     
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