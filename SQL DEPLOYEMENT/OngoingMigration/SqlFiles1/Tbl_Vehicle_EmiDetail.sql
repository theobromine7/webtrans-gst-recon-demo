IF OBJECT_ID('dbo.Tbl_Vehicle_EmiDetail', 'U') IS NULL
BEGIN
CREATE TABLE Tbl_Vehicle_EmiDetail
(
    row_id INT  PRIMARY KEY,
    Amount VARCHAR(200)  NULL,
    Status INT  NULL,
	rowid2vehicleemi INT NULL,
	Issue_Date DATE NULL,
	[Year] INT NULL,
	[Month] INT NULL
);
End
Go


