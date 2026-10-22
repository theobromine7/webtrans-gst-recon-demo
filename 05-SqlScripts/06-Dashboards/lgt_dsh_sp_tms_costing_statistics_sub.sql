/* 
   Date          : 06-04-2026
   SP Name       : lgt_dsh_sp_tms_costing_statistics_sub
*/

IF EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE LOWER(name) = 'lgt_dsh_sp_tms_costing_statistics_sub'
    AND type = 'P'
)
BEGIN
   DROP PROCEDURE lgt_dsh_sp_tms_costing_statistics_sub;
END
GO

CREATE PROCEDURE lgt_dsh_sp_tms_costing_statistics_sub
(
    @nLoggedInBranchRowId INT,
  
    @sDateRange VARCHAR(50) = '12',
    @sReportFlag VARCHAR(100) = 'customer'
)
AS
BEGIN 

    DECLARE @oFromDate DATETIME2 = dbo.rwf_fn_getStartDateByMonths(CAST(@sDateRange AS INT)),
            @oToDate DATETIME2 = GETDATE();

    DECLARE @aTmsStatistics TABLE
    (
        row_id INT,
       name VARCHAR(500),
        amount DECIMAL(18,2)
    );
	if @sReportFlag='Branch'
	begin
    -- Branch wise loss making data
    INSERT INTO @aTmsStatistics
    (
        row_id,
       name,
        amount
    )
    SELECT 
        cost.lr_cost_owner2branch,
        b.branch_name,
        SUM(cost.amount) - SUM(l.grand_total)
    FROM tbl_lr_head l 
    INNER JOIN tbl_lr_costing cost 
        ON cost.lr_cost2lr_head = l.row_id
    INNER JOIN tbl_branch b 
        ON b.row_id = cost.lr_cost_owner2branch
    WHERE l.entry_date BETWEEN @oFromDate AND @oToDate
    GROUP BY 
        cost.lr_cost_owner2branch,
        b.branch_name
    HAVING SUM(cost.amount) - SUM(l.grand_total) > 0;
	end
	if @sReportFlag='Customer'
	begin
    -- Customer wise loss making data
    INSERT INTO @aTmsStatistics
    (
        row_id,
        name,
        amount
    )
    SELECT 
        cust.row_id,
        cust.cust_name,
        SUM(cost.amount) - SUM(l.grand_total)
    FROM tbl_lr_head l 
    INNER JOIN tbl_lr_costing cost 
        ON cost.lr_cost2lr_head = l.row_id
    INNER JOIN tbl_bus_cust cust 
        ON cust.row_id = l.lr_billingparty2bc_cust
    WHERE l.entry_date BETWEEN @oFromDate AND @oToDate
    GROUP BY 
        cust.row_id,
        cust.cust_name
    HAVING SUM(cost.amount) - SUM(l.grand_total) > 0;
	end
    SELECT * 
    FROM @aTmsStatistics;

    PRINT CONCAT(CAST(GETDATE() AS VARCHAR), ' Debug completed');

END;
GO

/*
 exec    dsh_sp_tms_costing_statistics
    @sReportFlag  = 'customer',
    @nLoggedInBranchRowId =268436378,
    @sDateRange  = ''
 

*/