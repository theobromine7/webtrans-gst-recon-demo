IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_stock_Import_Operation') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_stock_Import_Operation;
END
GO
    
CREATE PROCEDURE lgt_stock_Import_Operation
    @jsonData NVARCHAR(MAX),
    @sCondition NVARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    
    -- INSERT CONDITION
    
    IF @sCondition = 'INSERT'
    BEGIN
        DECLARE @InsertTemp TABLE (
            Warehouse NVARCHAR(100),
            Site_Id NVARCHAR(100),
            STN_No NVARCHAR(100),
            Source_Address NVARCHAR(MAX),
            Bank NVARCHAR(100),
            Client NVARCHAR(100),
            Item NVARCHAR(100),
            Make NVARCHAR(100),
            Model NVARCHAR(100),
            Serial_No NVARCHAR(100),
            QTY INT,
            Remark NVARCHAR(MAX),
            ItemMaster_ID BIGINT NULL,
            Warehouse_ID BIGINT NULL,
            Client_ID BIGINT NULL,
            Reason NVARCHAR(MAX)
        );

        -- Load JSON into temp table
        INSERT INTO @InsertTemp (
            Warehouse, Site_Id, STN_No, Source_Address, Bank,
            Client, Item, Make, Model, Serial_No, QTY, Remark
        )
        SELECT
            Warehouse, Site_Id, STN_No, Source_Address, Bank,
            Client, Item, Make, Model, Serial_No, QTY, Remark
        FROM OPENJSON(@jsonData)
        WITH (
            Warehouse NVARCHAR(100) '$.Warehouse',
            Site_Id NVARCHAR(100) '$."Site Id"',
            STN_No NVARCHAR(100) '$."STN No"',
            Source_Address NVARCHAR(MAX) '$."Source Address"',
            Bank NVARCHAR(100) '$.Bank',
            Client NVARCHAR(100) '$.Client',
            Item NVARCHAR(100) '$.Item',
            Make NVARCHAR(100) '$.Make',
            Model NVARCHAR(100) '$.Model',
            Serial_No NVARCHAR(100) '$."Serial No"',
            QTY INT '$.QTY',
            Remark NVARCHAR(MAX) '$.Remark'
        );

        -- Validate and set IDs
        UPDATE temp
        SET
            temp.ItemMaster_ID = item.row_id,
            temp.Warehouse_ID = b.row_id,
            temp.Client_ID = bc.row_id
        FROM @InsertTemp temp
        LEFT JOIN TBL_item_master item ON 
            temp.Item = item.itemname
            AND (
                (temp.Make IS NOT NULL AND temp.Model IS NOT NULL AND temp.Make = item.brand_name AND temp.Model = item.model_no)
                OR
                (temp.Make IS NULL AND temp.Model IS NULL)
            )
        LEFT JOIN TBL_BRANCH b ON temp.Warehouse = b.branch_name
        LEFT JOIN TBL_BUS_CUST bc ON temp.Client = bc.cust_name;

        -- Set validation reasons
        UPDATE temp
        SET 
            temp.Reason = 'Item  ( ' + temp.Item + ISNULL(' with Make : ' + temp.Make + ' and Model : ' + temp.Model, '') + ' )  not Exists'
        FROM @InsertTemp temp
        WHERE temp.ItemMaster_ID IS NULL;

        UPDATE temp
        SET
            temp.Reason = ISNULL(temp.Reason + ', ', '') + 'Warehouse  ( ' + temp.Warehouse + ' )  not found.'
        FROM @InsertTemp temp
        WHERE temp.Warehouse_ID IS NULL;

        UPDATE temp
        SET
            temp.Reason = ISNULL(temp.Reason + ', ', '') + 'Client  ( ' + temp.Client + ' )  not found.'
        FROM @InsertTemp temp
        WHERE temp.Client_ID IS NULL;

        -- Separate valid and invalid records
        SELECT Reason, STN_NO, Client, Item, Make, Model FROM @InsertTemp WHERE Reason IS NOT NULL;

        -- Insert only the valid records
        INSERT INTO TBL_warehousestock (
            WarehouseId2Branch,Item2ItemMaster, SiteId2Site, stn, source_address,
            bank, warehouse2bus_cust, warehouse2item_master,
            Serial_number, Quantity, remarks, create_date
        )
        SELECT
            Warehouse_ID, ItemMaster_ID, Site_Id, STN_No, Source_Address,
            Bank, Client_ID, ItemMaster_ID,
            Serial_No, QTY, Remark, GETDATE()
        FROM @InsertTemp
        WHERE Reason IS NULL;
    END

    -- UPDATE CONDITION
    
    ELSE IF @sCondition = 'UPDATE'
    BEGIN
        DECLARE @UpdateTemp TABLE (
            row_id BIGINT,
            Out_date DATETIME NULL
        );

        INSERT INTO @UpdateTemp (row_id, Out_date)
        SELECT row_id, Out_date
        FROM OPENJSON(@jsonData)
        WITH (
            row_id NVARCHAR(50) '$.row_id',
            Out_date DATETIME '$.Out_date'
        );
    
        UPDATE ws
        SET
            status_id2app_elm = (
                SELECT row_id
                FROM TBL_APP_LIST_ELM
                WHERE elm_ref = 'STOCK-OUT'
                  AND list_elm2app_list = 268435560
            ),
            Out_date = ISNULL(temp.Out_date, GETDATE())
        FROM TBL_warehousestock ws
        INNER JOIN @UpdateTemp temp ON ws.row_id = temp.row_id;

        -- Return success rows
      
		 SELECT 'Records Successfully Updated' AS Message;

    END
END;
GO