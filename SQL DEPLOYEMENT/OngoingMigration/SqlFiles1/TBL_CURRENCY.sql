
IF NOT EXISTS (
    SELECT 1
    FROM sys.tables t
    INNER JOIN sys.schemas s ON t.schema_id = s.schema_id
    WHERE t.name = 'TBL_CURRENCY'
     
)
CREATE TABLE TBL_CURRENCY
(
    row_id            BIGINT  PRIMARY KEY,

    currency_code     NVARCHAR(10)  NOT NULL,     
    currency_name     NVARCHAR(50)  NOT NULL,
    currency_symbol   NVARCHAR(10)  NULL,

    curr2country      BIGINT        NOT NULL,     

    is_active         BIT           NOT NULL DEFAULT 1,

    created_by        NVARCHAR(100) NULL,
    created_date      DATETIME      NOT NULL DEFAULT GETDATE(),
    created_ip        NVARCHAR(50)  NULL,

    modified_by       NVARCHAR(100) NULL,
    modified_date     DATETIME      NULL,
    modified_ip       NVARCHAR(50)  NULL,

    
);