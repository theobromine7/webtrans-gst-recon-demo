CREATE OR ALTER PROCEDURE dbo.lgt_sp_migrate_lhs_additional_exp
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.TBL_LHS_ADDITIONAL_EXP) RETURN;

    DECLARE @LhsType int = dbo.rwf_fn_getAppListElmRowId('CHALLAN_DOC_TYPE', 'LHS'),
            @Credit int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES', 'CREDIT'),
            @Initiated int = dbo.rwf_fn_getAppListElmRowId('TRIP_EXPENSE_APPROVAL_STATUS', 'INITIATED'),
            @Open int = dbo.rwf_fn_getAppListElmRowId('TRIP_EXPENSE_STATUS', 'OPEN'),
            @HomeCurrency int = (SELECT TRY_CONVERT(int, def_value)
                                 FROM dbo.TBL_APP_CONFIG_VAR WHERE var_name='LGT_HOME_CURRENCY');

    IF ISNULL(@LhsType, 0) <= 0 OR ISNULL(@Credit, 0) <= 0
       OR ISNULL(@Initiated, 0) <= 0 OR ISNULL(@Open, 0) <= 0
        THROW 52300, 'LHS expense migration requires LHS, credit and expense status configuration.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF EXISTS
        (
            SELECT 1 FROM dbo.TBL_LHS_ADDITIONAL_EXP a
            LEFT JOIN dbo.TBL_LHS_HEAD h ON h.row_id = a.lhs_addexp2lhs_head
            WHERE h.row_id IS NULL OR DATALENGTH(a.perticulars) > 500 OR DATALENGTH(a.remark) > 500
        )
            THROW 52301, 'Legacy expenses contain an invalid LHS or text longer than 500 characters.', 1;

        --IF EXISTS
        --(
        --    SELECT 1 FROM dbo.TBL_LHS_ADDITIONAL_EXP
        --    WHERE (ISNULL(currency2currency,0)>0 AND
        --           (ISNULL(@HomeCurrency,0)<=0 OR currency2currency<>@HomeCurrency))
        --       OR (exc_rate_add_exp IS NOT NULL AND exc_rate_add_exp NOT IN (0,1))
        --       OR (rate IS NOT NULL AND rate NOT IN (0,1))
        --       OR ISNULL(amt_in_usd,0)<>0 OR ISNULL(amt_in_zmw,0)<>0
        --)
        --    THROW 52303, 'Legacy foreign-currency expenses require manual migration.', 1;

        IF EXISTS
        (
            SELECT 1 FROM dbo.TBL_LHS_ADDITIONAL_EXP a
            JOIN dbo.TBL_TRIP_EXPENSE_DETAILS e
              ON e.lhs_id2lhs_head = a.lhs_addexp2lhs_head
              OR (ISNULL(e.lhs_id2lhs_head,0)<=0 AND e.Doc_Id=a.lhs_addexp2lhs_head
                  AND e.Doc_Type2app_list=@LhsType)
        )
            THROW 52302, 'An LHS has both legacy and shared expenses; resolve possible duplicates before migration.', 1;

        INSERT INTO dbo.TBL_TRIP_EXPENSE_DETAILS
            (row_id, vehicle2vehicle_master, lhs_id2lhs_head, trip_id2trip_head,
             Doc_Type2app_list, Doc_Id, charge2charge_head, description, amount,
             payment_mode2app_elm, transaction_date, approval_status2app_elm,
             status2app_elm, remark, create_branch2branch, dept2dept, bus_acc2acc,
             create_date, create_user, IsExcluded)
        SELECT NEXT VALUE FOR dbo.seq_TRIP_EXPENSE_DETAILS,
               h.veh_no2vehicle_master, h.row_id, t.row_id,
               @LhsType, h.row_id, a.exp2chrghead, a.perticulars, a.amount,
               @Credit, COALESCE(a.linked_dt, h.create_dt), @Initiated, @Open,
               a.remark, h.lhs_org_br2branch, h.lhs_created2bus_dept,
               h.lhs_created2bus_acc, COALESCE(a.linked_dt, h.create_dt),
               h.lhs_create2user, 0
        FROM dbo.TBL_LHS_ADDITIONAL_EXP a
        JOIN dbo.TBL_LHS_HEAD h ON h.row_id = a.lhs_addexp2lhs_head
        LEFT JOIN dbo.tbl_trip t ON t.row_id = h.lhs_head2trip
            AND TRY_CONVERT(int, t.vehicle_no) = h.veh_no2vehicle_master;

        DELETE FROM dbo.TBL_LHS_ADDITIONAL_EXP;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
