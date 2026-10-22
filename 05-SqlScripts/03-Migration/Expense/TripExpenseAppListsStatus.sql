
/* =========================================================
   SCRIPT : Trip Expense App Lists & Status Elements
   AUTHOR : ---
   DATE   : ---
   ========================================================= */

SET NOCOUNT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    /* =========================================================
       1. VERIFY EXISTING DATA (OPTIONAL CHECKS)
       ========================================================= */
    SELECT * 
    FROM TBL_APP_LIST_ELM 
    WHERE name = 'Initiated';

    SELECT * 
    FROM TBL_APP_LIST 
    WHERE row_id = 268435661;


    /* =========================================================
       2. INSERT APP LIST : Trip_expense_process
       ========================================================= */
    IF NOT EXISTS (
        SELECT 1 FROM TBL_APP_LIST WHERE name = 'Trip_expense_process'
    )
    BEGIN
        INSERT INTO TBL_APP_LIST
        (
            row_id, name, list_ref, createdate, updatedate
        )
        VALUES
        (
            (SELECT ISNULL(MAX(row_id),0) + 1 FROM TBL_APP_LIST),
            'Trip_expense_process',
            'TRIP_EXPENSE_PROCESS',
            GETDATE(),
            GETDATE()
        );
    END;

    DECLARE @TripExpenseProcessListId BIGINT;
    SELECT @TripExpenseProcessListId = row_id
    FROM TBL_APP_LIST
    WHERE name = 'Trip_expense_process';


    /* =========================================================
       3. INSERT APP LIST : Trip_expense_OpsStatus
       ========================================================= */
    IF NOT EXISTS (
        SELECT 1 FROM TBL_APP_LIST WHERE name = 'Trip_expense_OpsStatus'
    )
    BEGIN
        INSERT INTO TBL_APP_LIST
        (
            row_id, name, list_ref, createdate, updatedate
        )
        VALUES
        (
            (SELECT ISNULL(MAX(row_id),0) + 1 FROM TBL_APP_LIST),
            'Trip_expense_OpsStatus',
            'TRIP_EXPENSE_OPSSTATUS',
            GETDATE(),
            GETDATE()
        );
    END;

    DECLARE @TripExpenseOpsStatusListId BIGINT;
    SELECT @TripExpenseOpsStatusListId = row_id
    FROM TBL_APP_LIST
    WHERE name = 'Trip_expense_OpsStatus';


    /* =========================================================
       4. INSERT STATUS ELEMENTS : Trip_expense_process
       ========================================================= */
    IF NOT EXISTS (
        SELECT 1 FROM TBL_APP_LIST_ELM 
        WHERE list_elm2app_list = @TripExpenseProcessListId
    )
    BEGIN
        INSERT INTO TBL_APP_LIST_ELM
        (
            row_id, name, pos, elm_ref, is_default, active,
            list_elm2app_list, statname,
            createdate, updatedate, IsNOnGSTItem
        )
        VALUES
        ((SELECT ISNULL(MAX(row_id),0) + 1 FROM TBL_APP_LIST_ELM), 'Initiated', 1, 'INITIATED', 0, 0, @TripExpenseProcessListId, NULL, GETDATE(), GETDATE(), 0),
        ((SELECT ISNULL(MAX(row_id),0) + 1 FROM TBL_APP_LIST_ELM), 'Approved',  2, 'APPROVED',  0, 0, @TripExpenseProcessListId, NULL, GETDATE(), GETDATE(), 0),
        ((SELECT ISNULL(MAX(row_id),0) + 1 FROM TBL_APP_LIST_ELM), 'Rejected',  3, 'REJECTED',  0, 0, @TripExpenseProcessListId, NULL, GETDATE(), GETDATE(), 0),
        ((SELECT ISNULL(MAX(row_id),0) + 1 FROM TBL_APP_LIST_ELM), 'Hold',      4, 'HOLD',      0, 0, @TripExpenseProcessListId, NULL, GETDATE(), GETDATE(), 0);
    END;


    /* =========================================================
       5. INSERT STATUS ELEMENTS : Trip_expense_OpsStatus
       ========================================================= */
    IF NOT EXISTS (
        SELECT 1 FROM TBL_APP_LIST_ELM 
        WHERE list_elm2app_list = @TripExpenseOpsStatusListId
    )
    BEGIN
        INSERT INTO TBL_APP_LIST_ELM
        (
            row_id, name, pos, elm_ref, is_default, active,
            list_elm2app_list, statname,
            createdate, updatedate, IsNOnGSTItem
        )
        VALUES
        ((SELECT ISNULL(MAX(row_id),0) + 1 FROM TBL_APP_LIST_ELM), 'Open',  1, 'OPEN',  0, 0, @TripExpenseOpsStatusListId, NULL, GETDATE(), GETDATE(), 0),
        ((SELECT ISNULL(MAX(row_id),0) + 1 FROM TBL_APP_LIST_ELM), 'Close', 2, 'CLOSE', 0, 0, @TripExpenseOpsStatusListId, NULL, GETDATE(), GETDATE(), 0);
    END;


    /* =========================================================
       6. FINAL VERIFICATION
       ========================================================= */
    SELECT * FROM TBL_APP_LIST 
    WHERE name IN ('Trip_expense_process', 'Trip_expense_OpsStatus');

    SELECT * FROM TBL_APP_LIST_ELM
    WHERE list_elm2app_list IN (@TripExpenseProcessListId, @TripExpenseOpsStatusListId);

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    ROLLBACK TRANSACTION;

    THROW;
END CATCH;
