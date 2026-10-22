IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE object_id = OBJECT_ID('TBL_REFERENCE')
    AND name = 'Ref_FromDocument'
)
BEGIN
    ALTER TABLE TBL_REFERENCE 
    ADD Ref_FromDocument VARCHAR(MAX) NULL
END
ELSE
BEGIN
    IF EXISTS (
        SELECT 1
        FROM sys.columns c
        JOIN sys.types t ON c.user_type_id = t.user_type_id
        WHERE c.object_id = OBJECT_ID('TBL_REFERENCE')
        AND c.name = 'Ref_FromDocument'
        AND t.name = 'int'
    )
    BEGIN
        ALTER TABLE TBL_REFERENCE
        ALTER COLUMN Ref_FromDocument VARCHAR(MAX) NULL
    END
END