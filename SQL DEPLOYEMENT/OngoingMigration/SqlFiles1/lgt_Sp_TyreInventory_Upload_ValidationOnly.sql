IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_Sp_TyreInventory_Upload_ValidationOnly') AND type = 'P')
BEGIN
    DROP PROCEDURE dbo.lgt_Sp_TyreInventory_Upload_ValidationOnly;
END
GO

CREATE PROCEDURE [dbo].[lgt_Sp_TyreInventory_Upload_ValidationOnly]
(
    @Json_TyreInventory NVARCHAR(MAX),
    @LoginId INT
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        DECLARE @TyreInventory TABLE
        (
            TyreDetailsItem NVARCHAR(200),
            TyreSize NVARCHAR(50),
            Model NVARCHAR(50),
            BrandName NVARCHAR(100),
            SerialNo NVARCHAR(100),
            TyreNo NVARCHAR(100)
        );

        INSERT INTO @TyreInventory (TyreDetailsItem, TyreSize, Model, BrandName, SerialNo, TyreNo)
        SELECT 
            TyreDetailsItem,
            TyreSize,
            Model,
            BrandName,
            SerialNo,
            TyreNo 
        FROM OPENJSON(@Json_TyreInventory)
        WITH (
            TyreDetailsItem NVARCHAR(200) '$.TyreDetailsItem',
            TyreSize NVARCHAR(50) '$.TyreSize',
            Model NVARCHAR(50) '$.Model',
            BrandName NVARCHAR(100) '$.BrandName',
            SerialNo NVARCHAR(100) '$.SerialNo',
            TyreNo NVARCHAR(100) '$.TyreNo'
        );

        IF NOT EXISTS (SELECT 1 FROM @TyreInventory)
        BEGIN
            SELECT -1 AS status, 'No valid rows found in uploaded file.' AS Return_Msg;
            RETURN;
        END;

        ;WITH CTE_Duplicates AS
        (
            SELECT 
                TyreDetailsItem, TyreSize, Model, BrandName, SerialNo, TyreNo,
                COUNT(*) AS DuplicateCount
            FROM @TyreInventory
            GROUP BY TyreDetailsItem, TyreSize, Model, BrandName, SerialNo, TyreNo
            HAVING COUNT(*) > 1
        )
        SELECT * INTO #Duplicates FROM CTE_Duplicates;

        IF EXISTS (SELECT 1 FROM #Duplicates)
        BEGIN
            SELECT -1 AS status, 'Duplicate tyre entries found in uploaded file.' AS Return_Msg;
            SELECT * FROM #Duplicates;
            DROP TABLE #Duplicates;
            RETURN;
        END;
        DROP TABLE #Duplicates;

        -- MAIN VALIDATION
        SELECT 
            ISNULL(M.row_id, -1) AS TyreDetailsItem_Code,   
            T.TyreDetailsItem AS TyreDetailsItem_Text,       
            T.TyreSize,
            T.Model,
            T.BrandName,
            T.SerialNo,
            T.TyreNo
        INTO #FinalResult
        FROM @TyreInventory T
        LEFT JOIN TBL_ITEM_MASTER M
            ON ISNULL(M.model_no, '') = ISNULL(T.Model, '')
            AND ISNULL(M.brand_name, '') = ISNULL(T.BrandName, '')
            AND ISNULL(M.itemname, '') LIKE '%' + ISNULL(T.TyreDetailsItem, '') + '%'
            AND ISNULL(M.shortname, '') = ISNULL(T.TyreNo, '');

        -- ?? Build missing tyre names list dynamically
        

  IF EXISTS (SELECT 1 FROM #FinalResult WHERE TyreDetailsItem_Code = -1)
		BEGIN
			 DECLARE @MissingItems NVARCHAR(MAX);

			SELECT @MissingItems = STUFF((
			SELECT ', ' + TyreDetailsItem_Text
			FROM #FinalResult
			WHERE TyreDetailsItem_Code = -1
			FOR XML PATH(''), TYPE
		).value('.', 'NVARCHAR(MAX)'), 1, 2, '');

		SELECT 0 AS status, 
           'Some tyres not found in Item Master.First Enter Item in Master Table. Missing Items: ' + ISNULL(@MissingItems, '') AS Return_Msg;
		END
        ELSE
        BEGIN
            SELECT 
                1 AS status, 
                'All tyres matched successfully with Item Master.' AS Return_Msg;
        END

        -- FINAL OUTPUT
        SELECT 
            TyreDetailsItem_Code,
            TyreDetailsItem_Text,
            TyreSize tyre_size,
            Model model_no,
            BrandName brand_name,
            SerialNo serial_no,
            TyreNo tyre_no
        FROM #FinalResult;

        DROP TABLE #FinalResult;
    END TRY
    BEGIN CATCH
        SELECT -1 AS status, ERROR_MESSAGE() AS Return_Msg;
    END CATCH;
END;
GO
