
-- EXEC lgt_sp_getViewListForRepairReceive  '','',268436333,0,'%',0


if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getViewListForRepairReceive') and type = 'P')
begin
 drop procedure lgt_sp_getViewListForRepairReceive;
end
go

CREATE PROCEDURE lgt_sp_getViewListForRepairReceive 
(
    @FromDate datetime,
	@ToDate datetime,
	@nLoginBranch INT , 
    @nLoginUser INT = 0, 
    @sUmbrellaSearchText VARCHAR(30),
	 @lIsShowOpenGrnList BIT  

)

AS
BEGIN
    SELECT
	   RR.row_id,
	   isnull(ri.repair_issue_no,'') 'Asset Repair No',
	   isnull(RR.reprec_id,'') AS 'Repair Receive No',
	   RR.reprec_date 'Date',                                        
       --RR.repair_rec_head2bus_cust,
	   isnull(bc.cust_name,'') AS 'Party',
	   isnull(s.state_name,'') AS 'State',
       isnull(RR.total_amount,0) 'Total Amount',
	   isnull(RR.total_discount,0)'Total Discount', 
	   isnull(RR.net_amount,0) 'Net Amount',
    --   isnull(RR.cgst,0) 'Total CGST',
	   --isnull(RR.sgst,0) 'Total SGST',
	   --isnull(RR.igst,0) 'Total IGST',         
    --   isnull(RR.ugst,0) 'Total Ugst',
	   --isnull(RR.extra_amount,0) 'extra Amount',  
	   --isnull(RR.total_tds,0) 'Total TDS',
	   --isnull(td.tds_nature,'') AS 'TDS Title',
	   isnull(RR.final_grand_amount,0) 'Final Grand Amount',      
	   isnull(u.login_id,'') AS 'Created By User',
	   isnull(up.login_id,'') AS 'UpdatedByUser'
	   ,CASE 
    WHEN exists (select 1 from [TBL_REFERENCE ] rf  where rf.referenceid=RR.reprec_id and ref_type2app_elm=268435683)
	THEN 'Payment Done'
    ELSE 'Payment Pending'
END AS [Payment Status]
	   --RR.updatedByUser as  'Updated By User',
	   --up.login_id as 'Updated By User'



	                            
	from TBL_REPAIR_RECEIVE_HEAD RR  

	  --left join tbl_tds_detail td on td.row_id=pa.tdsnature2tds_detail 
	   LEFT JOIN TBL_TDS_NATURE td on td.row_id=RR.tdsnature2tds_detail
       LEFT JOIN TBL_BUS_CUST bc on bc.row_id=RR.repair_rec_head2bus_cust  
	    LEFT JOIN TBL_STATE s WITH (NOLOCK) ON s.row_id = RR.reprcv_2state
		left join tbl_user u WITH (NOLOCK) ON u.row_id=RR.createdByUser
		left join tbl_user up WITH (NOLOCK) ON up.row_id=RR.updatedByUser
		left join TBL_REPAIR_ISSUE_HEAD ri WITH (NOLOCK) ON ri.row_id=rr.row_id2repair_issue_head
      
 WHERE 

	 1 = CASE  
            WHEN RR.reprec_id LIKE @sUmbrellaSearchText THEN 1  
            WHEN bc.cust_name LIKE @sUmbrellaSearchText THEN 1  
            ELSE 0  
        END
		and  RR.createdByBranch =@nLoginBranch
		AND (ISNULL(NULLIF(@FromDate, ''), NULL) IS NULL OR RR.reprec_date >= CAST(@FromDate AS DATE))
  AND 
  (ISNULL(NULLIF(@ToDate, ''), NULL) IS NULL OR RR.reprec_date <= CAST(@ToDate AS DATE))
       

	    AND (
            (@lIsShowOpenGrnList = 1 AND RR.IsFinal = 0) OR
            (@lIsShowOpenGrnList = 0 AND RR.IsFinal = 1) OR
            (@lIsShowOpenGrnList IS NULL)
        )
    ORDER BY RR.row_id DESC;
    PRINT('Data fetched')
END

