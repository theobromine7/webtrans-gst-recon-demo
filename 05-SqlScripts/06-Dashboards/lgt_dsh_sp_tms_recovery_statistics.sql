  
alter procedure lgt_dsh_sp_tms_recovery_statistics(  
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
  declare @count int, @tbb_count int, @topay_count int, @paid_count int ,@amount decimal(18,2),@tbb decimal(18,2),@topay decimal(18,2),@paid decimal(18,2)
  --- Total  revenue
	SELECT 
    @count = COUNT(*),
    @amount = SUM(grand_total)
FROM
(
    SELECT 
        row_id,
        grand_total,
        referenceid,
        SUM(CrAmount) AS CrAmount,
        SUM(DrAmount) AS DrAmount
    FROM
    (
        SELECT DISTINCT 
            l.row_id,
            l.grand_total,
            r.referenceid,

            CASE 
                WHEN elm.name = 'Credit' 
                THEN r.amount 
                ELSE 0 
            END AS CrAmount,

            CASE 
                WHEN elm.name = 'Debit' 
                THEN r.amount 
                ELSE 0 
            END AS DrAmount

        FROM tbl_lr_head l

        INNER JOIN tbl_lr_charges lc 
            ON lc.lr_chrg_item2lr_head = l.row_id

        INNER JOIN tbl_challen_head_sales ch 
            ON ch.row_id = lc.lr_chrg_challan2challen

       

        INNER JOIN dbo.TBL_REFERENCE r
            ON r.referenceid = ch.challen_id 

        INNER JOIN TBL_APP_LIST_ELM elm
            ON elm.row_id = r.amt_type2app_elm

        WHERE l.lr_frm2branch = @nLoggedInBranchRowId
         

    ) d

    GROUP BY 
        row_id,
        grand_total,
        referenceid

    HAVING SUM(DrAmount) - SUM(CrAmount) > 0

) x

    insert into @aTmsBaseStatistics (id, title, value)  
 values (1,'Total Outstanding',isnull(@amount,0))  
 
   
 select * from @aTmsBaseStatistics;
   delete from @aTmsBaseStatistics

   --- py type wise revenue
	
SELECT
    @tbb_count = COUNT(CASE 
                            WHEN lr_payment_type2app_elm = 268435462 
                                 AND type = 'CR'
                            THEN 1 
                       END),

    @tbb = SUM(CASE 
                    WHEN lr_payment_type2app_elm = 268435462 
                         AND type = 'CR'
                    THEN grand_total 
                    ELSE 0 
               END),

    @topay_count = COUNT(CASE 
                              WHEN lr_payment_type2app_elm = 268435463 
                                   AND type = 'CS'
                              THEN 1 
                         END),

    @topay = SUM(CASE 
                      WHEN lr_payment_type2app_elm = 268435463 
                           AND type = 'CS'
                      THEN grand_total 
                      ELSE 0 
                 END),

    @paid_count = COUNT(CASE 
                             WHEN lr_payment_type2app_elm = 268435464 
                                  AND type = 'CS'
                             THEN 1 
                        END),

    @paid = SUM(CASE 
                     WHEN lr_payment_type2app_elm = 268435464 
                          AND type = 'CS'
                     THEN grand_total 
                     ELSE 0 
                END)

FROM
(
    SELECT 
        row_id,
        grand_total,
        referenceid,
        lr_payment_type2app_elm,
        type,
        SUM(CrAmount) AS CrAmount,
        SUM(DrAmount) AS DrAmount

    FROM
    (
        SELECT DISTINCT 
            l.row_id,
            l.grand_total,
            l.lr_payment_type2app_elm,
            ch.chal_sale_sub_type AS type,
            r.referenceid,

            CASE 
                WHEN elm.name = 'Credit' 
                THEN r.amount 
                ELSE 0 
            END AS CrAmount,

            CASE 
                WHEN elm.name = 'Debit' 
                THEN r.amount 
                ELSE 0 
            END AS DrAmount

        FROM tbl_lr_head l

        INNER JOIN tbl_lr_charges lc 
            ON lc.lr_chrg_item2lr_head = l.row_id

        INNER JOIN tbl_challen_head_sales ch 
            ON ch.row_id = lc.lr_chrg_challan2challen

        INNER JOIN dbo.TBL_REFERENCE r
            ON r.referenceid = ch.challen_id 

        INNER JOIN TBL_APP_LIST_ELM elm
            ON elm.row_id = r.amt_type2app_elm

        WHERE l.lr_frm2branch = @nLoggedInBranchRowId

    ) d

    GROUP BY 
        row_id,
        grand_total,
        referenceid,
        lr_payment_type2app_elm,
        type

    HAVING SUM(DrAmount) - SUM(CrAmount) > 0

) x
    
 insert into @aTmsBaseStatistics (id, title, value)  
 values (1,'Amount',isnull(@tbb,0))  
 insert into @aTmsBaseStatistics (id, title, value)  
 values (2,'LR Count',@tbb_count) 
 select * from @aTmsBaseStatistics; 
 delete from @aTmsBaseStatistics


 insert into @aTmsBaseStatistics (id, title, value)  
 values (1,'Amount',isnull(@topay,0))  
 insert into @aTmsBaseStatistics (id, title, value)  
 values (2,'LR Count',@topay_count) 
 select * from @aTmsBaseStatistics; 
 delete from @aTmsBaseStatistics


 insert into @aTmsBaseStatistics (id, title, value)  
 values (1,'Amount',isnull(@paid,0))  
 insert into @aTmsBaseStatistics (id, title, value)  
 values (2,'Count',@paid_count) 
 select * from @aTmsBaseStatistics; 
 delete from @aTmsBaseStatistics

 ---    top over due customers
 SELECT 
    @count = COUNT(*),
    @amount = SUM(total_amount)
FROM
(
    SELECT 
        cust_id,
      
        COUNT(*) AS total_count,
        SUM(grand_total) AS total_amount
    FROM
    (
        SELECT 
            row_id,
            grand_total,
            referenceid,
            cust_id,

            SUM(CrAmount) AS CrAmount,
            SUM(DrAmount) AS DrAmount
        FROM
        (
            SELECT DISTINCT 
                l.row_id,
                l.grand_total,
                r.referenceid,

                cust.row_id AS cust_id,

                CASE 
                    WHEN elm.name = 'Credit' 
                    THEN r.amount 
                    ELSE 0 
                END AS CrAmount,

                CASE 
                    WHEN elm.name = 'Debit' 
                    THEN r.amount 
                    ELSE 0 
                END AS DrAmount

            FROM tbl_lr_head l

            INNER JOIN tbl_lr_charges lc 
                ON lc.lr_chrg_item2lr_head = l.row_id

            INNER JOIN tbl_challen_head_sales ch 
                ON ch.row_id = lc.lr_chrg_challan2challen

            INNER JOIN tbl_bus_cust cust 
                ON cust.row_id = ch.chal_for2bus_cust

            INNER JOIN dbo.TBL_REFERENCE r
                ON r.referenceid = ch.challen_id 

            INNER JOIN TBL_APP_LIST_ELM elm
                ON elm.row_id = r.amt_type2app_elm

            WHERE l.lr_frm2branch = @nLoggedInBranchRowId
              AND DATEDIFF(DAY, ch.create_dt, GETDATE()) > ISNULL(cust.credit_period,0)

        ) d

        GROUP BY 
            row_id,
            grand_total,
            referenceid,
            cust_id

        HAVING SUM(DrAmount) - SUM(CrAmount) > 0

    ) x

    GROUP BY cust_id

) finaldata
	

 insert into @aTmsBaseStatistics (id, title, value)  
 values (1,'Amount',isnull(@amount,0))  
 insert into @aTmsBaseStatistics (id, title, value)  
 values (2,'Customer Count',@count) 
 select * from @aTmsBaseStatistics; 

   
 print concat(cast(getdate() as varchar), ' Debug 02 delivery flow data build completed');   
final_exit:  
   
end;  
  