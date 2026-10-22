IF OBJECT_ID('dbo.Tbl_Vehicle_MasterAccessories', 'U') IS NULL
BEGIN
CREATE TABLE Tbl_Vehicle_MasterAccessories
(
    row_id INT  PRIMARY KEY,
    Part_No VARCHAR(100)  NULL,
    Part_Name VARCHAR(200)  NULL,
    Remark VARCHAR(500) NULL,
    Issue_date DATE NULL,
    Status INT  NULL,
	rowid2vehiclemaster INT NULL
);
End
Go