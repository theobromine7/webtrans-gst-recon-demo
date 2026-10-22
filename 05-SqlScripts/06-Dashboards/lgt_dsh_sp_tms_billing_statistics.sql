/* 
   Date          : 06-04-2026
   SP Name       : lgt_dsh_sp_tms_billing_statistics
   Description   : This SP will TMS base statistics as count of custom status of GCs over selected period for logged in branch
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_dsh_sp_tms_billing_statistics' and type = 'P')
begin
   drop procedure lgt_dsh_sp_tms_billing_statistics;
end

go

create procedure lgt_dsh_sp_tms_billing_statistics(
	@nLoggedInBranchRowId int=0, 
	@nLoggedInUserRowId int=0,
	@sDateRange varchar(50)=''
)   
as
begin 
	declare @oFromDate datetime2 = dbo.rwf_fn_getStartDateByMonths(cast(@sDateRange as int)), @oToDate datetime2 = getdate();
	
	declare @aTmsBaseStatistics table (
		id varchar(80) primary key,
		title varchar(500) not null,
		value int default 0	
	);	
	--   select * from tbl_app_list_elm where row_id=268435780
	declare @tbb decimal(18,2),@topay decimal(18,2),@paid decimal(18,2)
	declare @count int, @amount decimal(18,2)

	---    Revenue

SELECT
    @tbb = SUM(CASE 
                    WHEN lr_payment_type2app_elm = 268435462 
                    THEN grand_total 
                    ELSE 0 
               END),

    @topay = SUM(CASE 
                      WHEN lr_payment_type2app_elm = 268435463 
                      THEN grand_total 
                      ELSE 0 
                 END),

    @paid = SUM(CASE 
                     WHEN lr_payment_type2app_elm = 268435464 
                     THEN grand_total 
                     ELSE 0 
                END)

FROM tbl_lr_head
WHERE lr_frm2branch = @nLoggedInBranchRowId

	
	insert into @aTmsBaseStatistics (id, title, value)
	values (1,'TBB',isnull(@tbb,0))
	insert into @aTmsBaseStatistics (id, title, value)
	values (2,'Paid',isnull(@topay,0))
	insert into @aTmsBaseStatistics (id, title, value)
	values (3,'To Pay',isnull(@paid,0))
	select *  from @aTmsBaseStatistics;
	delete from @aTmsBaseStatistics


	--- todays unbilled
	SELECT 
    @count = COUNT(*),
    @amount = SUM(grand_total)
FROM
(
    SELECT DISTINCT 
        l.row_id,
        l.grand_total
    FROM tbl_lr_head l
    INNER JOIN tbl_lr_charges lc 
        ON lc.lr_chrg_item2lr_head = l.row_id
    WHERE ISNULL(lc.lr_chrg_challan2challen,0) = 0 and l.entry_date >=getdate() and lr_frm2branch = @nLoggedInBranchRowId
) x

		 insert into @aTmsBaseStatistics (id, title, value)
	values (1,'Amount',isnull(@amount,0))
	insert into @aTmsBaseStatistics (id, title, value)
	values (2,'LR Count',isnull(@count,0))
	
	
	select *  from @aTmsBaseStatistics;
	delete from @aTmsBaseStatistics

		--- total  unbilled
	SELECT 
    @count = COUNT(*),
    @amount = SUM(grand_total)
FROM
(
    SELECT DISTINCT 
        l.row_id,
        l.grand_total
    FROM tbl_lr_head l
    INNER JOIN tbl_lr_charges lc 
        ON lc.lr_chrg_item2lr_head = l.row_id
    WHERE ISNULL(lc.lr_chrg_challan2challen,0) = 0  and lr_frm2branch = @nLoggedInBranchRowId
) x

		 insert into @aTmsBaseStatistics (id, title, value)
	values (1,'Amount',isnull(@amount,0))
	insert into @aTmsBaseStatistics (id, title, value)
	values (2,'LR Count',isnull(@count,0))
	select *  from @aTmsBaseStatistics;

	
	delete from @aTmsBaseStatistics

		--- pending for bill submission
	

 SELECT 
    @count = COUNT(*),
    @amount = SUM(grand_total)
FROM
(
    SELECT DISTINCT 
        l.row_id,
        l.grand_total
    FROM tbl_lr_head l
    INNER JOIN tbl_lr_charges lc 
        ON lc.lr_chrg_item2lr_head = l.row_id
		inner join tbl_challen_head_sales ch on ch.row_id=lc.lr_chrg_challan2challen
		left outer join TBL_BILL_SUBM_REMARKS b on b.bill_sum_rem2challen=ch.row_id
    WHERE ch.chal_type2app_elm=268435780  and b.row_id is null and lr_frm2branch = @nLoggedInBranchRowId
) x
		insert into @aTmsBaseStatistics (id, title, value)
	values (1,'Amount',isnull(@amount,0))
	insert into @aTmsBaseStatistics (id, title, value)
	values (2,'LR Count',isnull(@count,0))

	select *  from @aTmsBaseStatistics;
	delete from @aTmsBaseStatistics

	--- pending for POD
	SELECT 
    @count = COUNT(*),
    @amount = SUM(grand_total)
FROM
(
    SELECT DISTINCT 
        l.row_id,
        l.grand_total
    FROM tbl_lr_head l
    
    WHERE isnull(l.is_pod_upload,0) =0 and lr_frm2branch = @nLoggedInBranchRowId
 )x

 insert into @aTmsBaseStatistics (id, title, value)
	values (1,'Amount',isnull(@amount,0))
	insert into @aTmsBaseStatistics (id, title, value)
	values (2,'LR Count',isnull(@count,0))
	select *  from @aTmsBaseStatistics;

	print concat(cast(getdate() as varchar), ' Debug 02 delivery flow data build completed');	
final_exit:
	
end;

go

/*
	exec lgt_dsh_sp_tms_base_statistics 	
		@nLoggedInBranchRowId = 268436349,  @nLoggedInUserRowId = 0, @sDateRange = '6';
*/	
