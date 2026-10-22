
IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_TRIP_CATEGORY'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE dbo.TBL_TRIP_CATEGORY (
        [row_id] INT NOT NULL,
        category VARCHAR(MAX) NULL,
        prefix VARCHAR(MAX) NULL,
        create_date DATETIME,
        modify_date DATETIME,
        create_user INT,
        modify_user INT,
        createdIP VARCHAR(50),
        UpdatedIP VARCHAR(50),
        created_branch INT,
        updated_branch INT
    );

    PRINT 'Table TBL_TRIP_CATEGORY created successfully.';
END
ELSE
BEGIN
    PRINT 'Table TBL_TRIP_CATEGORY already exists.';
END

IF NOT EXISTS (
    SELECT 1 
    FROM sys.indexes 
    WHERE name = 'UX_TBL_TRIP_CATEGORY_row_id'
      AND object_id = OBJECT_ID('dbo.TBL_TRIP_CATEGORY')
)
BEGIN
    CREATE UNIQUE INDEX UX_TBL_TRIP_CATEGORY_row_id
    ON dbo.TBL_TRIP_CATEGORY (row_id);

    PRINT 'Unique index UX_TBL_TRIP_CATEGORY_row_id created successfully.';
END
ELSE
BEGIN
    PRINT 'Index UX_TBL_TRIP_CATEGORY_row_id already exists.';
END
