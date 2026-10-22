CREATE TABLE Tbl_Static_GodownStock
(
    row_id INT IDENTITY(1,1) PRIMARY KEY,
    ItemName NVARCHAR(200),
    Quantity INT,
    Unit NVARCHAR(50),
    LastUpdated DATETIME DEFAULT GETDATE()
);