if exists (select 1 from sys.objects where name = 'lgt_sp_CheckDuplicateParty' and type = 'P')
DROP PROCEDURE lgt_sp_CheckDuplicateParty;
GO

CREATE PROCEDURE lgt_sp_CheckDuplicateParty  
(  
    @CustName  VARCHAR(200) = NULL,  
    @CustCode  VARCHAR(100) = NULL,  
    @RowId     INT = 0,
    @GstList   VARCHAR(MAX) = NULL  -- comma-separated GSTs of the party being saved
)  
AS  
BEGIN  
    SET NOCOUNT ON;  

    -- Parse the incoming GST list into a temp table
    CREATE TABLE #IncomingGST (GstNo VARCHAR(50));

    IF ISNULL(LTRIM(RTRIM(@GstList)), '') <> ''
    BEGIN
        INSERT INTO #IncomingGST (GstNo)
        SELECT LTRIM(RTRIM(value))
        FROM STRING_SPLIT(@GstList, ',')
        WHERE LTRIM(RTRIM(value)) <> '';
    END

    -- ----------------------------------------------------------------
    -- DUPLICATE CHECK:
    -- Same party name AND at least one GST from incoming list
    -- already exists under a DIFFERENT party
    -- ----------------------------------------------------------------
    IF ISNULL(LTRIM(RTRIM(@CustName)), '') <> ''
    BEGIN
        -- Only do GST-based check if GSTs were provided
        IF EXISTS (SELECT 1 FROM #IncomingGST)
        BEGIN
            IF EXISTS (
                SELECT 1
                FROM TBL_BUS_CUST bc
                INNER JOIN TBL_ADDRESS a ON a.party2bus_cust = bc.row_id
                INNER JOIN #IncomingGST ig 
                    ON LTRIM(RTRIM(LOWER(a.gst_no))) = LTRIM(RTRIM(LOWER(ig.GstNo)))
                WHERE LOWER(LTRIM(RTRIM(bc.cust_name))) = LOWER(LTRIM(RTRIM(@CustName)))
                AND bc.row_id <> @RowId
                AND ISNULL(LTRIM(RTRIM(a.gst_no)), '') <> ''
            )
            BEGIN
                SELECT 1 AS IsDuplicate, 
                       'A party with the same Name and GST Number already exists.' AS Message;
                DROP TABLE #IncomingGST;
                RETURN;
            END
        END
        ELSE
        BEGIN
            -- No GST provided at all — fall back to name+code check
            IF EXISTS (
                SELECT 1
                FROM TBL_BUS_CUST
                WHERE LOWER(LTRIM(RTRIM(cust_name))) = LOWER(LTRIM(RTRIM(@CustName)))
                AND row_id <> @RowId
                AND ISNULL(LTRIM(RTRIM(@CustCode)), '') <> ''
                AND LTRIM(RTRIM(LOWER(bus_cust_id))) = LTRIM(RTRIM(LOWER(@CustCode)))
            )
            BEGIN
                SELECT 1 AS IsDuplicate, 
                       'Party with same Name and Code already exists.' AS Message;
                DROP TABLE #IncomingGST;
                RETURN;
            END
        END
    END

    DROP TABLE #IncomingGST;
    SELECT 0 AS IsDuplicate, '' AS Message;
END
--CREATE PROCEDURE lgt_sp_CheckDuplicateParty
--(
--    @CustName VARCHAR(200) = NULL,
--    @CustCode VARCHAR(100) = NULL,
--    @RowId INT = 0
--)
--AS
--BEGIN
--    SET NOCOUNT ON;

--    --------------------------------------------------
--    -- Party Name Duplicate Check
--    --------------------------------------------------
--    IF ISNULL(LTRIM(RTRIM(@CustName)),'') <> ''
--    BEGIN
--        IF EXISTS (
--            SELECT 1 
--            FROM TBL_BUS_CUST 
--            WHERE LOWER(LTRIM(RTRIM(cust_name))) = LOWER(LTRIM(RTRIM(@CustName)))
--            AND row_id <> @RowId
--        )
--        BEGIN
--            SELECT 1 AS IsDuplicate, 'Party Name Already Exists' AS Message;
--            RETURN;
--        END
--    END


--    IF ISNULL(LTRIM(RTRIM(@CustCode)),'') <> ''
--    BEGIN
--        IF EXISTS (
--            SELECT 1 
--            FROM TBL_BUS_CUST 
--            WHERE bus_cust_id IS NOT NULL
--            AND LTRIM(RTRIM(LOWER(bus_cust_id))) = LTRIM(RTRIM(LOWER(@CustCode)))
--            AND row_id <> @RowId
--        )
--        BEGIN
--            SELECT 1 AS IsDuplicate, 'Party Code Already Exists' AS Message;
--            RETURN;
--        END
--    END

--    --------------------------------------------------
--    SELECT 0 AS IsDuplicate, '' AS Message;

--END
--GO