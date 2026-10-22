IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_Sp_TyreInventory_Upload') AND type = 'P')
BEGIN
    DROP PROCEDURE dbo.lgt_Sp_TyreInventory_Upload;
END
GO

CREATE PROCEDURE [dbo].[lgt_Sp_TyreInventory_Upload]
    @Json_TyreInventory NVARCHAR(MAX),
    @LoginId INT
AS
BEGIN
    SET NOCOUNT ON;
    SET DATEFORMAT DMY;

    DECLARE 
        @status VARCHAR(20),
        @Return_Msg VARCHAR(MAX) = '',
        @InvalidItemsMsg VARCHAR(MAX) = '',
        @DuplicateItemsMsg VARCHAR(MAX) = '',
        @cnt INT = 0,
        @nDuplicateCount INT = 0;

    -- Step 1: Create temp table for parsed JSON data
    CREATE TABLE #TempJsonData (
        TyreDetailsItem NVARCHAR(200),
        TyreSize NVARCHAR(100),
        Model NVARCHAR(100),
        BrandName NVARCHAR(100),
        SerialNo NVARCHAR(100)
       -- Quantity INT,
        --Rate DECIMAL(18,2)
    );

    -- Step 2: Parse JSON data into temp table
    BEGIN TRY
        INSERT INTO #TempJsonData (TyreDetailsItem, TyreSize, Model, BrandName, SerialNo) --, Quantity, Rate)
        SELECT 
            TyreDetailsItem, TyreSize, Model, BrandName, SerialNo  --, Quantity, Rate
        FROM OPENJSON(@Json_TyreInventory)
        WITH (
            TyreDetailsItem NVARCHAR(200) '$."TyreDetailsItem"',
            TyreSize NVARCHAR(100) '$."TyreSize"',
            Model NVARCHAR(100) '$."Model"',
            BrandName NVARCHAR(100) '$."BrandName"',
            SerialNo NVARCHAR(100) '$."SerialNo"'
            --Quantity INT '$."Quantity"',
            --Rate DECIMAL(18,2) '$."Rate"'
        );
    END TRY
    BEGIN CATCH
        SET @status = 'Invalid';
        SET @Return_Msg = 'JSON parsing failed. Error: ' + ERROR_MESSAGE();
        SELECT @status AS 'status', @Return_Msg AS 'Return_Msg';
        RETURN;
    END CATCH;

	 -- Debug 1: See parsed JSON data (for testing)
    --PRINT '--- DEBUG: Parsed JSON Data ---';
    --SELECT * FROM #TempJsonData;


    -- Step 3: Check if file is empty
    IF NOT EXISTS (SELECT 1 FROM #TempJsonData)
    BEGIN
        SET @status = 'Invalid';
        SET @Return_Msg = 'The uploaded file is empty or invalid.';
        SELECT @status AS 'status', @Return_Msg AS 'Return_Msg';
        RETURN;
    END

    -- Step 4: Check for duplicate TyreDetailsItems + SerialNo
    --DECLARE @DuplicateRecords TABLE (TyreDetailsItem NVARCHAR(200), SerialNo NVARCHAR(100));
    --INSERT INTO @DuplicateRecords
    --SELECT TyreDetailsItem, SerialNo
    --FROM #TempJsonData
    --GROUP BY TyreDetailsItem, SerialNo
    --HAVING COUNT(*) > 1;
	  DECLARE @DuplicateRecords TABLE ( SerialNo NVARCHAR(100));
    INSERT INTO @DuplicateRecords
    SELECT  SerialNo
    FROM #TempJsonData
    GROUP BY SerialNo
    HAVING COUNT(*) > 1;

    SELECT @nDuplicateCount = COUNT(*) FROM @DuplicateRecords;

	    -- Debug 2: Show duplicate serial numbers
   -- PRINT '--- DEBUG: Duplicate Serial Numbers ---';
   -- SELECT * FROM @DuplicateRecords;

    -- Step 5: Check for invalid Tyre Items (not in TBL_ITEM_MASTER)
    DECLARE @InvalidItems TABLE (TyreDetailsItem NVARCHAR(200));
    INSERT INTO @InvalidItems
    SELECT DISTINCT t.TyreDetailsItem
    FROM #TempJsonData t
    LEFT JOIN TBL_ITEM_MASTER i ON t.TyreDetailsItem = i.itemname
    WHERE i.itemname IS NULL;

    SELECT @cnt = COUNT(*) FROM @InvalidItems;

	  -- Debug 3: Show invalid tyre items
   -- PRINT '--- DEBUG: Invalid Tyre Items ---';
    --SELECT * FROM @InvalidItems;

    -- Step 6: Construct messages
    IF @cnt > 0
    BEGIN
        SELECT @InvalidItemsMsg = ' Invalid Tyre Items: ' + 
            ISNULL(STUFF((SELECT ', ' + TyreDetailsItem FROM @InvalidItems FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, ''), '');
    END

    IF @nDuplicateCount > 0
    BEGIN
        SELECT @DuplicateItemsMsg = ' Duplicate Tyre Records: ' + 
           -- ISNULL(STUFF((SELECT ', ' + TyreDetailsItem + ' (' + SerialNo + ')' FROM @DuplicateRecords FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, ''), '');
		    ISNULL(STUFF((SELECT ', ' + ' (' + SerialNo + ')' FROM @DuplicateRecords FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 2, ''), '');
 
    END

    -- Step 7: Final validation status
   IF (@cnt > 0 OR @nDuplicateCount > 0)
    BEGIN
        SET @status = 'Invalid';
        SET @Return_Msg = 'Upload failed. The following issues were found:' +
                          ISNULL(@InvalidItemsMsg, '') +
                          IIF(@DuplicateItemsMsg <> '', ' | ' + @DuplicateItemsMsg, '');
    END
    ELSE
    BEGIN
        SET @status = 'Valid';
        SET @Return_Msg = 'Tyre Inventory data validated and saved successfully.';

        MERGE dbo.TBL_Tyre_Inventory_Detail AS Target
USING (
    SELECT 
        i.row_id AS item_id,
        j.TyreSize, j.Model, j.BrandName, j.SerialNo
    FROM #TempJsonData j
    INNER JOIN TBL_ITEM_MASTER i ON i.itemname = j.TyreDetailsItem
) AS Source
ON Target.tyre_det2item_master = Source.item_id AND Target.serial_no = Source.SerialNo
WHEN MATCHED THEN
    UPDATE SET 
        Target.tyre_size = Source.TyreSize,
        Target.model_no = Source.Model,
        Target.brand_name = Source.BrandName
WHEN NOT MATCHED THEN
    INSERT (tyre_det2item_master, tyre_size, model_no, brand_name, serial_no)
    VALUES (Source.item_id, Source.TyreSize, Source.Model, Source.BrandName, Source.SerialNo);


    END

    DROP TABLE #TempJsonData;

    SELECT @status AS status, @Return_Msg AS Return_Msg;
END
GO