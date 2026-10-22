if exists (select 1 from sys.objects where name = 'lgt_sp_CheckDuplicateParty' and type = 'P')
DROP PROCEDURE lgt_sp_CheckDuplicateParty;
GO

CREATE PROCEDURE lgt_sp_CheckDuplicateParty
(
    @CustName VARCHAR(200) = NULL,
    @CustCode VARCHAR(100) = NULL,
    @RowId INT = 0
)
AS
BEGIN
    SET NOCOUNT ON;

    --------------------------------------------------
    -- Party Name Duplicate Check
    --------------------------------------------------
    IF ISNULL(LTRIM(RTRIM(@CustName)),'') <> ''
    BEGIN
        IF EXISTS (
            SELECT 1 
            FROM TBL_BUS_CUST 
            WHERE LOWER(LTRIM(RTRIM(cust_name))) = LOWER(LTRIM(RTRIM(@CustName)))
            AND row_id <> @RowId
        )
        BEGIN
            SELECT 1 AS IsDuplicate, 'Party Name Already Exists' AS Message;
            RETURN;
        END
    END


    IF ISNULL(LTRIM(RTRIM(@CustCode)),'') <> ''
    BEGIN
        IF EXISTS (
            SELECT 1 
            FROM TBL_BUS_CUST 
            WHERE bus_cust_id IS NOT NULL
            AND LTRIM(RTRIM(LOWER(bus_cust_id))) = LTRIM(RTRIM(LOWER(@CustCode)))
            AND row_id <> @RowId
        )
        BEGIN
            SELECT 1 AS IsDuplicate, 'Party Code Already Exists' AS Message;
            RETURN;
        END
    END

    --------------------------------------------------
    SELECT 0 AS IsDuplicate, '' AS Message;

END
GO