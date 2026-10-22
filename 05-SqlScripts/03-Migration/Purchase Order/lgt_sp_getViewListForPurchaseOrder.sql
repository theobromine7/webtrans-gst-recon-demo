if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getViewListForPurchaseOrder') and type = 'P') ---lgt_sp_getViewListForPurchaseOrder '','','268436333',0,'%',0
begin
 drop procedure lgt_sp_getViewListForPurchaseOrder;
end
go

CREATE PROCEDURE lgt_sp_getViewListForPurchaseOrder 
(   
    @FromDate datetime,
	@ToDate datetime,
	@nLoginBranch INT , 
    @nLoginUser INT = 0, 
    @sUmbrellaSearchText VARCHAR(30),
	 @lIsShowOpenGrnList BIT  

 --   @sUmbrellaSearchText VARCHAR(30) = '%',
	--@nUserLoginBranch int = null

)

AS
BEGIN
    SELECT
	   pa.row_id,
	   isnull(pa.po_number,'') AS 'PO Number',
	   pa.po_date as 'PO Date',                                        
      -- pa.row_id2supplier,
	   isnull(bc.cust_name,'') AS 'Supplier',
	   isnull(pc.name,'') as 'Contact Person',
	   isnull(pa.ship_from_address,'') 'Ship from address',
	   isnull(pa.ref_quot_no,0) 'Ref Quot No',
	   isnull(pa.req_no,0) 'Req no',  
	   isnull(rh.row_id,0) 'Req_rowid',
       isnull(pa.total_amount,0) 'Total Amount',
	   isnull(pa.total_discount,0) 'Total Discount',                                        
       isnull(pa.total_cgst,0) 'Total cgst',
	   isnull(pa.total_sgst,0)'Total sgst',
	   isnull(pa.total_igst,0)'Total igst',         
       isnull(pa.total_ugst,0)'Total ugst',
	   isnull(pa.grand_amount,0)'Grand Amount',                             
       isnull(pa.total_tds,0) 'Total Tds',
	--isnull(pa.tds_per,0)tds_per,
	--isnull(pa.tds_per_row_id,0) tds_per_row_id,
	--isnull(pa.tdsnature2tds_detail,0) AS 'TDS Nature',------???
    -- isnull(td.TITLE,'') AS TDSTitle,
	  isnull(td.tds_nature,'') AS 'TDS Title',
	  isnull(pa.final_grand_amount,0)'final Grand Amount',        
	--isnull(st.name,'New') po_status,
	   isnull(st.name,'') 'PO Status',
	  -- isnull(po_status2app_List_elm,0)po_status2app_List_elm,
	   isnull(s.state_name,'') AS 'State Name'
	--isnull(supply_type,'Goods')supply_type ,
	--isnull(item_type,'Capital')item_type                                        
  
	from Tbl_Purchase_Order_Head pa  

	  --left join tbl_tds_detail td on td.row_id=pa.tdsnature2tds_detail 
	   LEFT JOIN TBL_TDS_NATURE td on td.row_id=pa.tdsnature2tds_detail
       LEFT JOIN TBL_BUS_CUST bc on bc.row_id=pa.row_id2supplier                       
       LEFT JOIN TBL_APP_LIST_ELM st on st.row_id=pa.po_status2app_List_elm and st.elm_ref in('APPROVED','INITIATED','REJECTED','APPROVAL_PENDING')                                        
       LEFT JOIN PARTY_CONTACT pc WITH (NOLOCK) ON pa.supplier_contact2partyContact = pc.ROW_ID
	   LEFT JOIN TBL_STATE s WITH (NOLOCK) ON s.row_id = pa.state_2state
	   LEFT JOIN Tbl_REQUISITION_HEAD rh on rh.req_no=pa.req_no

 WHERE 

       1 = CASE  
            WHEN pa.po_number LIKE @sUmbrellaSearchText THEN 1  
            WHEN bc.cust_name LIKE @sUmbrellaSearchText THEN 1  
            ELSE 0  
        END
		and  pa.createdby_branch=@nLoginBranch
		AND ( ISNULL(NULLIF(@FromDate, ''), '') = '' OR pa.po_date >= CAST(@FromDate AS DATE))
AND (ISNULL(NULLIF(@ToDate, ''), '') = '' OR pa.po_date < DATEADD(DAY, 1, CAST(@ToDate AS DATE)))

AND (
            (@lIsShowOpenGrnList = 1 AND pa.IsFinal = 0) OR
            (@lIsShowOpenGrnList = 0 AND pa.IsFinal = 1) OR
            (@lIsShowOpenGrnList IS NULL)
        )
       
    ORDER BY pa.row_id DESC;
	
    PRINT('Data fetched')
END

