-- updated_by2user
IF NOT EXISTS (
    SELECT 1 FROM sys.columns a, sys.objects b
    WHERE a.object_id = b.object_id
    AND LOWER(b.name) = LOWER('TBL_CHALLEN_HEAD_SALES')
    AND LOWER(a.name) = LOWER('updated_by2user')
)
BEGIN
    ALTER TABLE TBL_CHALLEN_HEAD_SALES 
    ADD updated_by2user INT;

    PRINT 'Column updated_by2user added in TBL_CHALLEN_HEAD_SALES';
END
ELSE
    PRINT 'Column updated_by2user already exists in TBL_CHALLEN_HEAD_SALES';
GO

-- updated_date
IF NOT EXISTS (
    SELECT 1 FROM sys.columns a, sys.objects b
    WHERE a.object_id = b.object_id
    AND LOWER(b.name) = LOWER('TBL_CHALLEN_HEAD_SALES')
    AND LOWER(a.name) = LOWER('updated_date')
)
BEGIN
    ALTER TABLE TBL_CHALLEN_HEAD_SALES 
    ADD updated_date DATETIME;

    PRINT 'Column updated_date added in TBL_CHALLEN_HEAD_SALES';
END
ELSE
    PRINT 'Column updated_date already exists in TBL_CHALLEN_HEAD_SALES';
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns a, sys.objects b
    WHERE a.object_id = b.object_id
    AND LOWER(b.name) = LOWER('TBL_CHALLEN_HEAD_SALES')
    AND LOWER(a.name) = LOWER('gst2gst_tax_dtls')
)
BEGIN
    ALTER TABLE TBL_CHALLEN_HEAD_SALES 
    ADD gst2gst_tax_dtls int;

    PRINT 'Column gst2gst_tax_dtls added in TBL_CHALLEN_HEAD_SALES';
END
ELSE
    PRINT 'Column gst2gst_tax_dtls already exists in TBL_CHALLEN_HEAD_SALES';
GO

-- cha_det2chrg_hd
IF COL_LENGTH('TBL_CHALLEN_DETAILS_SALES', 'cha_det2chrg_hd') IS NULL
BEGIN
    ALTER TABLE TBL_CHALLEN_DETAILS_SALES 
    ADD cha_det2chrg_hd int;

    PRINT 'Column cha_det2chrg_hd added';
END
ELSE
    PRINT 'Column cha_det2chrg_hd already exists';
-- Lr_id
IF COL_LENGTH('TBL_CHALLEN_DETAILS_SALES', 'Lr_Id') IS NULL
BEGIN
    ALTER TABLE TBL_CHALLEN_DETAILS_SALES 
    ADD Lr_Id NVARCHAR(50);

    PRINT 'Column Lr_Id added';
END
ELSE
    PRINT 'Column Lr_Id already exists';
-- Unit
IF NOT EXISTS (
    SELECT 1 FROM sys.columns a, sys.objects b
    WHERE a.object_id = b.object_id
    AND LOWER(b.name) = LOWER('TBL_CHALLEN_DETAILS_SALES')
    AND LOWER(a.name) = LOWER('Unit')
)
BEGIN
    ALTER TABLE TBL_CHALLEN_DETAILS_SALES ADD Unit NVARCHAR(50);
    PRINT 'Column Unit added';
END
ELSE
    PRINT 'Column Unit already exists';
GO
IF COL_LENGTH('TBL_CHALLEN_DETAILS_SALES', 'cha_det2chrg_hd') IS NULL
BEGIN
    ALTER TABLE TBL_CHALLEN_DETAILS_SALES 
    ADD cha_det2chrg_hd INT;

    PRINT 'Column cha_det2chrg_hd added';
END
ELSE
    PRINT 'Column cha_det2chrg_hd already exists';
-- Unit
IF NOT EXISTS (
    SELECT 1 FROM sys.columns a, sys.objects b
    WHERE a.object_id = b.object_id
    AND LOWER(b.name) = LOWER('TBL_CHALLEN_DETAILS_SALES')
    AND LOWER(a.name) = LOWER('Unit')
)
BEGIN
    ALTER TABLE TBL_CHALLEN_DETAILS_SALES ADD Unit NVARCHAR(50);
    PRINT 'Column Unit added';
END
ELSE
    PRINT 'Column Unit already exists';
GO

-- Rate
IF NOT EXISTS (
    SELECT 1 FROM sys.columns a, sys.objects b
    WHERE a.object_id = b.object_id
    AND LOWER(b.name) = LOWER('TBL_CHALLEN_DETAILS_SALES')
    AND LOWER(a.name) = LOWER('Rate')
)
BEGIN
    ALTER TABLE TBL_CHALLEN_DETAILS_SALES ADD Rate FLOAT;
    PRINT 'Column Rate added';
END
ELSE
    PRINT 'Column Rate already exists';
GO

-- Qty
IF NOT EXISTS (
    SELECT 1 FROM sys.columns a, sys.objects b
    WHERE a.object_id = b.object_id
    AND LOWER(b.name) = LOWER('TBL_CHALLEN_DETAILS_SALES')
    AND LOWER(a.name) = LOWER('Quantity')
)
BEGIN
    ALTER TABLE TBL_CHALLEN_DETAILS_SALES ADD Quantity FLOAT;
    PRINT 'Column Quantity added';
END
ELSE
    PRINT 'ColumnQuantity already exists';
GO
-- Description
IF NOT EXISTS (
    SELECT 1 FROM sys.columns a, sys.objects b
    WHERE a.object_id = b.object_id
    AND LOWER(b.name) = LOWER('TBL_CHALLEN_DETAILS_SALES')
    AND LOWER(a.name) = LOWER('Description')
)
BEGIN
    ALTER TABLE TBL_CHALLEN_DETAILS_SALES ADD Description NVARCHAR(255);
    PRINT 'Column Description added';
END
ELSE
    PRINT 'Column Description already exists';
GO

-- IsGstApplicable
IF NOT EXISTS (
    SELECT 1 FROM sys.columns a, sys.objects b
    WHERE a.object_id = b.object_id
    AND LOWER(b.name) = LOWER('TBL_CHALLEN_DETAILS_SALES')
    AND LOWER(a.name) = LOWER('IsGstApplicable')
)
BEGIN
    ALTER TABLE TBL_CHALLEN_DETAILS_SALES ADD IsGstApplicable BIT;
    PRINT 'Column IsGstApplicable added';
END
ELSE
    PRINT 'Column IsGstApplicable already exists';
GO

-- ReportingDate
IF NOT EXISTS (
    SELECT 1 FROM sys.columns a, sys.objects b
    WHERE a.object_id = b.object_id
    AND LOWER(b.name) = LOWER('TBL_CHALLEN_DETAILS_SALES')
    AND LOWER(a.name) = LOWER('ReportingDate')
)
BEGIN
    ALTER TABLE TBL_CHALLEN_DETAILS_SALES ADD ReportingDate DATETIME;
    PRINT 'Column ReportingDate added';
END
ELSE
    PRINT 'Column ReportingDate already exists';
GO

-- UnloadDate
IF NOT EXISTS (
    SELECT 1 FROM sys.columns a, sys.objects b
    WHERE a.object_id = b.object_id
    AND LOWER(b.name) = LOWER('TBL_CHALLEN_DETAILS_SALES')
    AND LOWER(a.name) = LOWER('UnloadDate')
)
BEGIN
    ALTER TABLE TBL_CHALLEN_DETAILS_SALES ADD UnloadDate DATETIME;
    PRINT 'Column UnloadDate added';
END
ELSE
    PRINT 'Column UnloadDate already exists';
GO

-- TruckNo
IF NOT EXISTS (
    SELECT 1 FROM sys.columns a, sys.objects b
    WHERE a.object_id = b.object_id
    AND LOWER(b.name) = LOWER('TBL_CHALLEN_DETAILS_SALES')
    AND LOWER(a.name) = LOWER('TruckNo')
)
BEGIN
    ALTER TABLE TBL_CHALLEN_DETAILS_SALES ADD TruckNo NVARCHAR(50);
    PRINT 'Column TruckNo added';
END
ELSE
    PRINT 'Column TruckNo already exists';
GO

-- Days
IF NOT EXISTS (
    SELECT 1 FROM sys.columns a, sys.objects b
    WHERE a.object_id = b.object_id
    AND LOWER(b.name) = LOWER('TBL_CHALLEN_DETAILS_SALES')
    AND LOWER(a.name) = LOWER('Days')
)
BEGIN
    ALTER TABLE TBL_CHALLEN_DETAILS_SALES ADD Days INT;
    PRINT 'Column Days added';
END
ELSE
    PRINT 'Column Days already exists';
GO
-- For Details Table
IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = 'UGST' 
    AND Object_ID = Object_ID('TBL_CHALLEN_DETAILS_SALES')
)
BEGIN
    ALTER TABLE TBL_CHALLEN_DETAILS_SALES 
    ADD UGST FLOAT;
END

-- For Head Table
IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = 'UgstPEr' 
    AND Object_ID = Object_ID('TBL_CHALLEN_HEAD_SALES')
)
BEGIN
    ALTER TABLE TBL_CHALLEN_HEAD_SALES
    ADD UgstPEr FLOAT;
END


IF NOT EXISTS (
    SELECT 1 
    FROM TBL_APP_LIST_ELM 
    WHERE name = 'AB' 
      AND elm_ref = 'AUXILIARYBILL'
)
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, IsNOnGSTItem)
    SELECT 
        ISNULL(MAX(elm.row_id),0)+1,
        'AB',
        ISNULL(
            (
                SELECT MAX(pos) 
                FROM TBL_APP_LIST_ELM 
                WHERE list_elm2app_list = (
                    SELECT TOP 1 row_id 
                    FROM TBL_APP_LIST 
                    WHERE list_ref = 'CHALLEN_TYPE' 
                    
                )
            ), 0
        ) + 1,
        'AUXILIARYBILL',
        0,
        1,
        (SELECT TOP 1 row_id 
         FROM TBL_APP_LIST 
         WHERE list_ref = 'CHALLEN_TYPE' 
         ORDER BY row_id),
        GETDATE(),
        0
    FROM TBL_APP_LIST_ELM elm;
END
ELSE
    PRINT 'APP_LIST_ELM AUXILIARYBILL already exists';
GO