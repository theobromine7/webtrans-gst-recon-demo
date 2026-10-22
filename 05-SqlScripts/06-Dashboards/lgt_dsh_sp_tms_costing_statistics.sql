/* 
   Date          : 06-04-2026
   SP Name       : lgt_dsh_sp_tms_billing_statistics
   Description   : This SP will TMS base statistics as count of custom status of GCs over selected period for logged in branch
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_dsh_sp_tms_costing_statistics' and type = 'P')
begin
   drop procedure lgt_dsh_sp_tms_costing_statistics;
end

go

create procedure lgt_dsh_sp_tms_costing_statistics(
	@nLoggedInBranchRowId int, 
	@nLoggedInUserRowId int,
	@sDateRange varchar(50)
)   
as
begin 
	declare @oFromDate datetime2 = dbo.rwf_fn_getStartDateByMonths(cast(@sDateRange as int)), @oToDate datetime2 = getdate();
	
	declare @aTmsBaseStatistics table (
		id varchar(80) primary key,
		title varchar(500) not null,
		value decimal default 0	
	);	

	declare @costkg decimal(18,2) ,@costqty decimal(18,2),@branch int,@cust int

	SELECT 
   
    @costkg =CASE 
        WHEN SUM(l.lr_total_weight) = 0 THEN 0
        ELSE SUM(cost.amount) / SUM(l.lr_total_weight)
    END ,

   @costqty= CASE 
        WHEN SUM(l.lr_total_qty) = 0 THEN 0
        ELSE SUM(cost.amount) / SUM(l.lr_total_qty)
    END 

FROM tbl_lr_head l 

INNER JOIN tbl_lr_costing cost 
    ON cost.lr_cost2lr_head = l.row_id

SELECT 
    @branch = COUNT(*)
FROM
(
    SELECT cost.lr_cost_owner2branch
    FROM tbl_lr_head l 

    INNER JOIN tbl_lr_costing cost 
        ON cost.lr_cost2lr_head = l.row_id

    GROUP BY cost.lr_cost_owner2branch

    HAVING SUM(cost.amount) - SUM(l.grand_total) > 0

) x


	SELECT @cust=
    COUNT(*) 
FROM
(
    SELECT cust.row_id
    FROM tbl_lr_head l 

    INNER JOIN tbl_lr_costing cost 
        ON cost.lr_cost2lr_head = l.row_id

    INNER JOIN tbl_bus_cust cust 
        ON cust.row_id = l.lr_billingparty2bc_cust

    GROUP BY cust.row_id

    HAVING SUM(cost.amount) - SUM(l.grand_total) > 0

) x
	
	insert into @aTmsBaseStatistics (id, title, value)
	values (1,'Cost KG',round(@costkg,2))
	insert into @aTmsBaseStatistics (id, title, value)
	values (2,'Cost Article',round(@costqty,2))
	insert into @aTmsBaseStatistics (id, title, value)
	values (3,'Top Loss Making Customers',@cust)
	insert into @aTmsBaseStatistics (id, title, value)
	values (4,'Top Loss Making Branches',@branch)
	select * from @aTmsBaseStatistics;
	
	print concat(cast(getdate() as varchar), ' Debug 02 delivery flow data build completed');	
final_exit:
	
end;

go

/*
	exec lgt_dsh_sp_tms_base_statistics 	
		@nLoggedInBranchRowId = 268436349,  @nLoggedInUserRowId = 0, @sDateRange = '6';
*/	
