IF OBJECT_ID(N'dbo.Tbl_ICICICCallbackRequest_Log', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Tbl_ICICICCallbackRequest_Log
    (
        RowId BIGINT IDENTITY(1, 1) NOT NULL
            CONSTRAINT PK_Tbl_ICICICCallbackRequest_Log PRIMARY KEY,
        JsonEntity NVARCHAR(MAX) NOT NULL,
        CreatedOn DATETIME2(3) NOT NULL
    );
END;
