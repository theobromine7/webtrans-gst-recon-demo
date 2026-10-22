IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'tbl_area'
      AND schema_id = SCHEMA_ID('dbo')
)
Begin
CREATE TABLE tbl_area (
    row_id INT Not Null,
    name VARCHAR(50) NOT NULL,
    pincode VARCHAR(6) NULL,
    note TEXT NULL,
    reserv1 VARCHAR(50) NULL,
    reserv2 TEXT NULL,
    area_belongs2district INT NULL,
    area_belongs2city INT NULL,
    createdate DATETIME2(7) DEFAULT SYSDATETIME(),
    updatedate DATETIME2(7) DEFAULT SYSDATETIME(),
    category VARCHAR(100) NULL,
    is_crossing BIT DEFAULT 0
);
End