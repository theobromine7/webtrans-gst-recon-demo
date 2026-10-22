CREATE TABLE Tbl_Static_ShipmentTrend
(
    row_id INT IDENTITY(1,1) PRIMARY KEY,
    Month NVARCHAR(50),
    Value NVARCHAR(100),
    Count INT
);