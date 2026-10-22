CREATE TABLE Tbl_Static_OperationalCount
(
    row_id INT IDENTITY(1,1) PRIMARY KEY,
    Description NVARCHAR(200),
    Value NVARCHAR(100),
    Count INT
);