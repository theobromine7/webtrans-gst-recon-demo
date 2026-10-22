-- lgt_Usp_Stock_Summary '2024-08-23','2025-09-08','-1',0
IF EXISTS (SELECT 1 FROM sys.objects 
           WHERE LOWER(name) = LOWER('lgt_Usp_Stock_Summary') 
             AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_Usp_Stock_Summary;
END;
GO
CREATE PROCEDURE lgt_Usp_Stock_Summary
    @dFromDate DATE,
    @dToDate DATE,
	@BranchId varchar (Max),
	@nCustomerRowId int=-1
AS
BEGIN
    SET NOCOUNT ON;

	select * from (
    SELECT 
		 
        isnull(b.branch_name, '') AS Warehouse,
        MIN(@dFromDate) AS FromDate,   
        MAX(@dToDate) AS ToDate,
		isnull(im.itemname, '') AS ItemName,
		sum( case when ws.create_date<@dFromDate then ws.Quantity else 0 end) as Opening,
		sum( case when ws.create_date>=@dFromDate and ws.create_date<=@dToDate then ws.Quantity else 0 end) as 'In',
		sum( case when ws.Out_date>=@dFromDate and ws.Out_date<=@dToDate then ws.Quantity else 0 end) as 'Out',
		(sum( case when ws.create_date<@dFromDate then ws.Quantity else 0 end) 
		+ sum( case when ws.create_date>=@dFromDate and ws.create_date<=@dToDate then ws.Quantity else 0 end)
		-sum( case when ws.Out_date>=@dFromDate and ws.Out_date<=@dToDate then ws.Quantity else 0 end))  as 'Closing'
		,0 as IsSummary
    FROM tbl_warehouseStock ws
    left JOIN tbl_branch b  with(nolock)ON ws.WarehouseId2Branch = b.row_id
	left JOIN TBL_ITEM_MASTER im with(nolock)ON ws.Item2ItemMaster = im.row_id
	LEFT JOIN TBL_BUS_CUST bc with(nolock) ON ws.warehouse2bus_cust = bc.row_id --Customer
    WHERE   
	   ws.warehouse2bus_cust = @nCustomerRowId

	  AND 1 = (
		  CASE 
				WHEN @BranchId = '' OR @BranchId = '-1' OR @BranchId = '0' THEN 1
				WHEN EXISTS (SELECT 1 FROM dbo.Split(@BranchId, ',') WHERE items = CAST(b.row_id AS VARCHAR)) THEN 1
				ELSE 0
			END
		)
	GROUP BY b.branch_name,im.itemname
   
	Union All
--------------- Branch Summary ---------------
	SELECT 
		
        isnull(b.branch_name, '') AS Warehouse,
        MIN(@dFromDate) AS FromDate,   
        MAX(@dToDate) AS ToDate,
		'Total Summary' AS ItemName,
		sum( case when ws.create_date<@dFromDate then ws.Quantity else 0 end) as Opening,
		sum( case when ws.create_date>=@dFromDate and ws.create_date<=@dToDate then ws.Quantity else 0 end) as 'In',
		sum( case when ws.Out_date>=@dFromDate and ws.Out_date<=@dToDate then ws.Quantity else 0 end) as 'Out',
		(sum( case when ws.create_date<@dFromDate then ws.Quantity else 0 end) 
		+ sum( case when ws.create_date>=@dFromDate and ws.create_date<=@dToDate then ws.Quantity else 0 end)
		-sum( case when ws.Out_date>=@dFromDate and ws.Out_date<=@dToDate then ws.Quantity else 0 end))  as 'Closing'
		,1 as IsSummary
    FROM tbl_warehouseStock ws
    left JOIN tbl_branch b  with(nolock)ON ws.WarehouseId2Branch = b.row_id
	left JOIN TBL_ITEM_MASTER im with(nolock)ON ws.Item2ItemMaster = im.row_id
	LEFT JOIN TBL_BUS_CUST bc with(nolock) ON ws.warehouse2bus_cust = bc.row_id --Customer
    WHERE   
	   ws.warehouse2bus_cust = @nCustomerRowId

	  AND 1 = (
		  CASE 
				WHEN @BranchId = '' OR @BranchId = '-1' OR @BranchId = '0' THEN 1
				WHEN EXISTS (SELECT 1 FROM dbo.Split(@BranchId, ',') WHERE items = CAST(b.row_id AS VARCHAR)) THEN 1
				ELSE 0
			END
		)
	GROUP BY b.branch_name

    ) as AA ORDER BY Warehouse, IsSummary;
END;
GO
