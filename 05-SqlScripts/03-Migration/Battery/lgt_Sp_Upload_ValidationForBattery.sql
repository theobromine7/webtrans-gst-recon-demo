IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_Sp_Upload_ValidationForBattery') AND type = 'P') 
BEGIN
    DROP PROCEDURE dbo.lgt_Sp_Upload_ValidationForBattery;
END
GO

CREATE PROCEDURE [dbo].[lgt_Sp_Upload_ValidationForBattery]
(
    @Json_BatteryInventory NVARCHAR(MAX),
    @LoginId INT
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        DECLARE @BatteryInventory TABLE
        (
            BatteryDetailsItem NVARCHAR(200),
            Model NVARCHAR(50),
            BrandName NVARCHAR(100),
            SerialNo NVARCHAR(50),
            BatteryNo NVARCHAR(50),
            BatterySize NVARCHAR(50),
            CapacityAh NVARCHAR(50),
            MFGDate DATETIME,
            EXPDate DATETIME
        );

        -- Parse JSON input
        INSERT INTO @BatteryInventory 
        (
            BatteryDetailsItem, Model, BrandName, SerialNo, BatteryNo, BatterySize, CapacityAh, MFGDate, EXPDate
        )
        SELECT 
            BatteryDetailsItem,
            Model,
            BrandName,
            SerialNo,
            BatteryNo,
            BatterySize,
            CapacityAh,
            MFGDate,
            EXPDate
        FROM OPENJSON(@Json_BatteryInventory)
        WITH (
            BatteryDetailsItem NVARCHAR(200) '$.BatteryDetailsItem',
            Model NVARCHAR(50) '$.Model',
            BrandName NVARCHAR(100) '$.BrandName',
            SerialNo NVARCHAR(50) '$.SerialNo',
            BatteryNo NVARCHAR(50) '$.BatteryNo',
            BatterySize NVARCHAR(50) '$.BatterySize',
            CapacityAh NVARCHAR(50) '$.CapacityAh',
            MFGDate DATETIME '$.MFGDate',
            EXPDate DATETIME '$.EXPDate'
        );

        -- Empty file check
        IF NOT EXISTS (SELECT 1 FROM @BatteryInventory)
        BEGIN
            SELECT -1 AS status, 'No valid rows found in uploaded file.' AS Return_Msg;
            RETURN;
        END;

        -- Duplicate check
        ;WITH CTE_Duplicates AS
        (
            SELECT BatteryDetailsItem, Model, BrandName, COUNT(*) AS DuplicateCount
            FROM @BatteryInventory
            GROUP BY BatteryDetailsItem, Model, BrandName
            HAVING COUNT(*) > 1
        )
        SELECT * INTO #Duplicates FROM CTE_Duplicates;

        IF EXISTS (SELECT 1 FROM #Duplicates)
        BEGIN
            SELECT -1 AS status, 'Duplicate battery entries found in uploaded file.' AS Return_Msg;
            SELECT * FROM #Duplicates;
            DROP TABLE #Duplicates;
            RETURN;
        END;
        DROP TABLE #Duplicates;

        -- MAIN VALIDATION: match with Item Master
        SELECT 
            ISNULL(M.row_id, -1) AS BatteryDetailsItem_Code,
            B.BatteryDetailsItem AS BatteryDetailsItem_Text,
            B.Model,
            B.BrandName,
            B.SerialNo,
            B.BatteryNo,
            B.BatterySize,
            B.CapacityAh,
            B.MFGDate,
            B.EXPDate
        INTO #FinalResult
        FROM @BatteryInventory B
        LEFT JOIN TBL_ITEM_MASTER M
            ON ISNULL(M.itemname, '') LIKE '%' + ISNULL(B.BatteryDetailsItem, '') + '%'
            AND ISNULL(M.item2category, '') IS NOT NULL
            AND ISNULL(M.itemcategorytype, '') = 'BATTERY';

        -- Missing battery items
        IF EXISTS (SELECT 1 FROM #FinalResult WHERE BatteryDetailsItem_Code = -1)
        BEGIN
            DECLARE @MissingItems NVARCHAR(MAX);

            SELECT @MissingItems = STUFF((SELECT ', ' + BatteryDetailsItem_Text
                                          FROM #FinalResult
                                          WHERE BatteryDetailsItem_Code = -1
                                          FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, '');

            SELECT 0 AS status, 
                   'Some batteries not found in Item Master. First enter items in Master Table. Missing Items: ' 
                   + ISNULL(@MissingItems, '') AS Return_Msg;
        END
        ELSE
        BEGIN
            SELECT 
                1 AS status, 
                'All batteries matched successfully with Item Master.' AS Return_Msg;
        END;

        -- FINAL OUTPUT
        SELECT 
            BatteryDetailsItem_Code,
            BatteryDetailsItem_Text,
            Model AS model_no,
            BrandName AS brand_name,
            SerialNo AS serial_no,
            BatteryNo AS battery_no,
            BatterySize AS battery_size,
            CapacityAh AS capacityAh,
            MFGDate AS manufacture_date,
            EXPDate AS expiry_date
        FROM #FinalResult;

        DROP TABLE #FinalResult;
    END TRY
    BEGIN CATCH
        SELECT -1 AS status, ERROR_MESSAGE() AS Return_Msg;
    END CATCH;
END;
GO
