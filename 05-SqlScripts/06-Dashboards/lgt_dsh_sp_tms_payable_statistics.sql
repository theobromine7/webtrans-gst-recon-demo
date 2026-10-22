/* 
   Date          : 06-04-2026
   SP Name       : lgt_dsh_sp_tms_billing_statistics
   Description   : This SP will TMS base statistics as count of custom status of GCs over selected period for logged in branch
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_dsh_sp_tms_payable_statistics' and type = 'P')
begin
   drop procedure lgt_dsh_sp_tms_payable_statistics;
end

go

create procedure lgt_dsh_sp_tms_payable_statistics(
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
		value int default 0	
	);	
	DECLARE @amount DECIMAL(18,2),@count int

SELECT 
    @amount = ABS(SUM(CrAmount - DrAmount))
FROM
(
    SELECT  
        ISNULL(SUM(CASE 
                        WHEN elm.name = 'Credit' 
                        THEN dbo.TBL_REFERENCE.amount 
                        ELSE 0 
                   END),0) AS CrAmount,

        ISNULL(SUM(CASE 
                        WHEN elm.name = 'Debit' 
                        THEN dbo.TBL_REFERENCE.amount 
                        ELSE 0 
                   END),0) AS DrAmount

    FROM dbo.TBL_REFERENCE

    INNER JOIN TBL_APP_LIST_ELM elmref 
        ON elmref.row_id = dbo.TBL_REFERENCE.ref_type2app_elm 

    INNER JOIN TBL_APP_LIST_ELM elm 
        ON elm.row_id = dbo.TBL_REFERENCE.amt_type2app_elm 

    INNER JOIN dbo.TBL_VOUCHER_DETAIL 
        ON dbo.TBL_REFERENCE.ref_vch_no2voucherdetail = dbo.TBL_VOUCHER_DETAIL.row_id

    INNER JOIN dbo.TBL_VMASTER WITH (NOLOCK) 
        ON dbo.TBL_VOUCHER_DETAIL.voucherdetail2vmaster = dbo.TBL_VMASTER.row_id

    INNER JOIN dbo.TBL_LEDGERS 
        ON dbo.TBL_VOUCHER_DETAIL.voucherdetail2ledgers = dbo.TBL_LEDGERS.row_id

    INNER JOIN dbo.TBL_BRANCH 
        ON dbo.TBL_REFERENCE.ref_branch2branch = dbo.TBL_BRANCH.row_id

    INNER JOIN dbo.tbl_bus_cust WITH (NOLOCK) 
        ON dbo.tbl_bus_cust.bus_cust_ledger2ledgers = dbo.TBL_LEDGERS.row_id

    WHERE ref_type2app_elm IN (268435682,268435683,268435684)
      AND dbo.TBL_BRANCH.row_id = @nLoggedInBranchRowId
      AND dbo.TBL_VMASTER._f_obj_id IN (46,208,269,122,364)

    GROUP BY reference_no

    HAVING ABS(
                ROUND(SUM(CASE 
                                WHEN elm.name = 'Credit' 
                                THEN dbo.TBL_REFERENCE.amount 
                                ELSE 0 
                           END),2)
                -
                ROUND(SUM(CASE 
                                WHEN elm.name = 'Debit' 
                                THEN dbo.TBL_REFERENCE.amount 
                                ELSE 0 
                           END),2)
              ) >= 1

) temp 

	
	insert into @aTmsBaseStatistics (id, title, value)
	values (1,'Amount',isnull(@amount,0))

	
	
	select * from @aTmsBaseStatistics;
	delete from @aTmsBaseStatistics

	
   ;WITH cte AS
(
    SELECT  
        reference_no,

        CASE 
            WHEN elm.name = 'Credit' 
            THEN dbo.TBL_REFERENCE.amount 
            ELSE 0 
        END AS CrAmount,

        CASE 
            WHEN elm.name = 'Debit' 
            THEN dbo.TBL_REFERENCE.amount 
            ELSE 0 
        END AS DrAmount,

        ISNULL(tbl_bus_cust.credit_period,0) AS credit_period,

        CASE  
            WHEN dbo.TBL_VMASTER._f_obj_id IN (122,364) 
            THEN
            (
                select top 1 h.[date]
                from dbo.TBL_BILL_SUBMISSION h with (nolock)
                inner join TBL_BILL_SUBM_REMARKS d with (nolock)
                    on h.row_id = d.bill_sum_rem2bill_submission
                inner join tbl_challen_head a with (nolock)
                    on a.row_id = d.bill_sum_rem2challen
                where a.row_id = TBL_VMASTER._f_row_id
            )
        END AS bill_date

    FROM dbo.TBL_REFERENCE

    INNER JOIN TBL_APP_LIST_ELM elmref 
        ON elmref.row_id = dbo.TBL_REFERENCE.ref_type2app_elm 

    INNER JOIN TBL_APP_LIST_ELM elm 
        ON elm.row_id = dbo.TBL_REFERENCE.amt_type2app_elm 

    INNER JOIN dbo.TBL_VOUCHER_DETAIL 
        ON dbo.TBL_REFERENCE.ref_vch_no2voucherdetail = dbo.TBL_VOUCHER_DETAIL.row_id

    INNER JOIN dbo.TBL_VMASTER WITH (NOLOCK) 
        ON dbo.TBL_VOUCHER_DETAIL.voucherdetail2vmaster = dbo.TBL_VMASTER.row_id

    INNER JOIN dbo.TBL_LEDGERS 
        ON dbo.TBL_VOUCHER_DETAIL.voucherdetail2ledgers = dbo.TBL_LEDGERS.row_id

    INNER JOIN dbo.TBL_BRANCH 
        ON dbo.TBL_REFERENCE.ref_branch2branch = dbo.TBL_BRANCH.row_id

    INNER JOIN dbo.tbl_bus_cust WITH (NOLOCK) 
        ON dbo.tbl_bus_cust.bus_cust_ledger2ledgers = dbo.TBL_LEDGERS.row_id

    WHERE ref_type2app_elm IN (268435682,268435683,268435684)
      AND dbo.TBL_BRANCH.row_id = @nLoggedInBranchRowId
      AND dbo.TBL_VMASTER._f_obj_id IN (46,208,269,122,364)
)

SELECT  
    @amount = ABS(SUM(CrAmount - DrAmount)),
    @count  = COUNT(*)
FROM
(
    SELECT
        reference_no,
        SUM(CrAmount) AS CrAmount,
        SUM(DrAmount) AS DrAmount,
        MAX(credit_period) AS credit_period,
        MAX(bill_date) AS bill_date

    FROM cte
    GROUP BY reference_no

    HAVING ABS(ROUND(SUM(CrAmount),2) - ROUND(SUM(DrAmount),2)) >= 1
       AND MAX(credit_period) >
           DATEDIFF(DAY, MAX(bill_date), GETDATE())

) x

	insert into @aTmsBaseStatistics (id, title, value)
	values (1,'Amount',isnull(@amount,0))
	insert into @aTmsBaseStatistics (id, title, value)
	values (2,'Vendor Count',@count)
	
	select * from @aTmsBaseStatistics;
	
	print concat(cast(getdate() as varchar), ' Debug 02 delivery flow data build completed');	
final_exit:
	
end;

go

/*
	exec lgt_dsh_sp_tms_base_statistics 	
		@nLoggedInBranchRowId = 268436349,  @nLoggedInUserRowId = 0, @sDateRange = '6';
*/	
