/* 
   Date          : 05-05-2025, 22-09-2025
   SP Name       : lgt_sp_to_pay_paid_pending_detail_grid
   Description   : This SP will get godown stock data to display on grid on Angular screen
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_to_pay_paid_pending_detail_grid' and type = 'P')
begin
   drop procedure lgt_sp_to_pay_paid_pending_detail_grid;
end

go

create procedure lgt_sp_to_pay_paid_pending_detail_grid(
	
	@sPayType varchar(200),
	@sToDate varchar(10),
	@sToBranches varchar(max),
	@sUseAllData varchar(1)	
)   
as
begin 
	
    declare @nActiveStatusRowId int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');
	declare @nToPayRowId int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');
	declare @nPaidRowId int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID');
	declare @nTbbRowId int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TBB');
	declare @nBookingBpRowId int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');
	declare @nTempSheetBpRowId int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','TEMPOSHEET');
	declare @nBillingBpRowId int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BILLING_BP');
	declare @nDeliveredStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED');
	declare @nCancelStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CANCELLED');
	declare @nReturnStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','RETURNED');
	declare @nClosedStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','LR_STATUS_CLOSED');
	declare @nDeliveryPlannedStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERY_PLANNED');
	declare @nDispatchedStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DISPATCHED');


	
	
	declare @aToBranches table (branch_row_id int primary key);
	declare @aPayTypeRowIds table (app_elm_row_id int primary key);	
	declare @aBilledRowIds table (row_id int primary key);	
	
	declare @aSiteCntrBranches table (
			site_row_id int primary key, site_branch_name varchar(100), cntr_row_id int, cntr_branch_name varchar(100)
		);
		if @sUseAllData='1'
		begin

	SET @sToDate = CONVERT(VARCHAR(10), GETDATE(), 120);
	insert into @aToBranches (branch_row_id) 
	select a.row_id
	from tbl_branch a
	where a.branch_status2app_elm=@nActiveStatusRowId

	insert into @aPayTypeRowIds (app_elm_row_id) 
	select b.row_id 
	from tbl_app_list a, tbl_app_list_elm b
	where b.list_elm2app_list = a.row_id
	and   a.list_ref = 'LR_PAYMENT_TYPES'
	
	end
	else
	begin
	
	
	insert into @aToBranches (branch_row_id) 
	select a.row_id
	from tbl_branch a
	where exists (
		select cast(val as int) 
		from dbo.fn_String_To_Table(@sToBranches, ',', 1) 
		where cast(val as int) = a.row_id
	);

	insert into @aPayTypeRowIds (app_elm_row_id) 
	select b.row_id 
	from tbl_app_list a, tbl_app_list_elm b
	where b.list_elm2app_list = a.row_id
	and   a.list_ref = 'LR_PAYMENT_TYPES'
	and   b.elm_ref in (select val from dbo.fn_String_To_Table(@sPayType, ',',1))
	
	end

           
           
;WITH CTE_BilledRowIds AS
(
    SELECT L.ROW_ID
    FROM dbo.TBL_LR_HEAD L WITH (NOLOCK)
    INNER JOIN TBL_LR_CHARGES LC WITH (NOLOCK)
        ON LC.lr_chrg_item2lr_head = L.row_id
   INNER JOIN @aPayTypeRowIds pay_type
    ON pay_type.app_elm_row_id = l.lr_payment_type2app_elm
    INNER JOIN TBL_CHALLEN_HEAD C WITH (NOLOCK)
        ON C.row_id = LC.lr_chrg_challan2challen
       AND C.chal_sale_sub_type IN ('CS','CR')
       AND (C.chal_note <> 'Cash Bill Create from Temposheet, return from tempo settlement'
            OR C.chal_note IS NULL)
    INNER JOIN TBL_APP_LIST_ELM AA WITH (NOLOCK)
        ON AA.row_id = LC.lr_chrg_bp2app_elm
       AND AA.elm_ref IN ('TEMPOSHEET','BILLING_BP')

    UNION ALL

    SELECT L.ROW_ID
    FROM dbo.TBL_LR_HEAD L WITH (NOLOCK)
    INNER JOIN TBL_LR_CHARGES LC WITH (NOLOCK)
        ON LC.lr_chrg_item2lr_head = L.row_id
    INNER JOIN @aPayTypeRowIds pay_type
    ON pay_type.app_elm_row_id = l.lr_payment_type2app_elm
    INNER JOIN TBL_CHALLEN_HEAD C WITH (NOLOCK)
        ON C.row_id = LC.lr_chrg_challan2challen
       AND C.chal_sale_sub_type IN ('CS','CR')
       AND (C.chal_note <> 'Cash Bill Create from Temposheet, return from tempo settlement'
            OR C.chal_note IS NULL)
    INNER JOIN TBL_APP_LIST_ELM AA WITH (NOLOCK)
        ON AA.row_id = LC.lr_chrg_bp2app_elm
       AND AA.elm_ref IN ('TEMPOSHEET','BILLING_BP','BOOKING_BP')

    UNION ALL

    SELECT lr.row_id
    FROM tbl_lr_head lr WITH (NOLOCK)
    INNER JOIN TBL_settlement_detail sd WITH (NOLOCK)
        ON sd.lr2lr_head = lr.row_id
    INNER JOIN TBL_APP_LIST_ELM ap WITH (NOLOCK)
        ON ap.row_id = sd.payment_status2app_elm
    WHERE ap.elm_ref IN ('NEFT_BILL','RTGS','CASH','CHEQUE')

    UNION ALL

    SELECT lr.row_id
    FROM tbl_lr_head lr WITH (NOLOCK)
    INNER JOIN TBL_CHALLEN_DETAILS_SALES sd WITH (NOLOCK)
        ON sd.chal_for2challr_head = lr.row_id
    INNER JOIN tbl_challen_head_sales ch WITH (NOLOCK)
        ON ch.row_id = sd.chal_for2chal_head
		INNER JOIN @aPayTypeRowIds pay_type
    ON pay_type.app_elm_row_id = lr.lr_payment_type2app_elm
    WHERE  ISNULL(ch._f_obj_id,0) IN (20,1001,0)
      AND ISNULL(ch.isfinal,0) = 1
)

INSERT INTO @aBilledRowIds (row_id)
SELECT DISTINCT row_id
FROM CTE_BilledRowIds;

        


create TABLE #topaypaidpendingdata 
(
    lr_id nvarchar(500),
	lr_row_id int,
    lr_status          Nvarchar(2000),
	lr_status_row_id               int,
	from_branch nvarchar(200),
	from_branch_row_id int,
	to_branch nvarchar(200),
	to_branch_row_id int,
	currunt_branch nvarchar(200),
	currunt_branch_row_id int,	
	consignee nvarchar(500),
	consignee_row_id int,	
	consignor nvarchar(500),
	consignor_row_id int,	
	billing_party nvarchar(500),
	billing_party_row_id int,
	billing_station nvarchar(500),
	billing_station_row_id int,
	delivery_type nvarchar(500),
	delivery_type_row_id int,
	pay_type nvarchar(500),
	pay_type_row_id int,
	lr_type nvarchar(500),
	lr_type_row_id int,		
	lr_create_date date,
	lar_no nvarchar(500),
	lar_date date,
	cs_no nvarchar(500),
	cs_date date,
	lr_total_amount  nvarchar(1000)
);

  
                                                              
                                          
 INSERT INTO #topaypaidpendingdata (
   lr_status_row_id,from_branch_row_id,to_branch_row_id,currunt_branch_row_id,consignee_row_id,consignor_row_id,billing_party_row_id
   ,pay_type_row_id,lr_type_row_id,billing_station_row_id,delivery_type_row_id,
   lr_id,lr_row_id,lr_create_date,lr_total_amount,lar_no,lar_date
)
SELECT distinct
    l.lr_ops_status2app_elm,
    l.lr_frm2branch,
    l.lr_to2branch,
    l.lr_current_br2site,
    l.lr_con2bc_cust,
    l.lr_cor2bc_cust,
    l.lr_billingparty2bc_cust,
    l.lr_payment_type2app_elm,
    l.lr_type2app_elm,
    l.billing_station2branch,
    l.lr_del_typ2app_elm,
    l.lr_id,
    l.row_id,
    l.creation_dt,
    l.grand_total,
	'' lar_numer,
	'' TUR_Date
FROM tbl_LR_head l

INNER JOIN @aToBranches tobr
    ON tobr.branch_row_id =
       CASE 
           WHEN l.lr_payment_type2app_elm = @nToPayRowId
           THEN l.lr_current_br2site
           ELSE l.lr_frm2branch
       END

INNER JOIN @aPayTypeRowIds pay_type
    ON pay_type.app_elm_row_id = l.lr_payment_type2app_elm

LEFT JOIN @aBilledRowIds vb 
    ON vb.row_id = l.row_id

WHERE vb.row_id IS NULL AND
    l.creation_dt <= @sToDate ;


      
     
     
    
  

  

   ----     Update all app list elm 
   update gd
   set 
   gd.pay_type=lr_pay_type.name,  
   gd.lr_type=lr_type.name,
   gd.from_branch = fb.branch_name,
   gd.to_branch = tb.branch_name,
   gd.currunt_branch = cb.branch_name,
   gd.billing_station = bs.branch_name, 
   gd.consignee = cone.cust_name,  
   gd.consignor=con.cust_name,
   gd.billing_party=bill.cust_name,
   gd.delivery_type=del_type.name,
  gd.lr_status=st.name
   from #topaypaidpendingdata gd
   
   left join tbl_app_list_elm lr_pay_type with(nolock) on lr_pay_type.row_id=gd.pay_type_row_id
   left join tbl_app_list_elm st with(nolock) on st.row_id=gd.lr_status_row_id
   left join tbl_app_list_elm lr_type with(nolock) on lr_type.row_id=gd.lr_type_row_id
    left join tbl_app_list_elm del_type with(nolock) on del_type.row_id=gd.delivery_type_row_id
   left join tbl_branch fb with(nolock) on fb.row_id=gd.from_branch_row_id
   left join tbl_branch cb with(nolock) on cb.row_id=gd.currunt_branch_row_id
   left join tbl_branch tb with(nolock) on tb.row_id=gd.to_branch_row_id
   left join tbl_branch bs with(nolock) on bs.row_id=gd.billing_station_row_id
    left join tbl_bus_cust cone with(nolock) on cone.row_id=gd.consignee_row_id
   left join tbl_bus_cust con with(nolock) on con.row_id=gd.consignor_row_id
    left join tbl_bus_cust bill with(nolock) on bill.row_id=gd.billing_party_row_id
   
   select   
   d.lr_id as GcNo,
   
	CONVERT(VARCHAR(10), lr_create_date, 120) as lr_create_date,
	from_branch ,
	to_branch ,
	currunt_branch ,	
	consignee ,	
	consignor,
	billing_party,
	isnull(d.billing_station,'') as billing_station,
	delivery_type,
	d.lr_type,
	pay_type,
	lr_status,
	 isnull(lar_no,'') as lar_no,
	isnull(CONVERT(VARCHAR(10), lar_date, 120),'') as lar_date,
	
	lr_total_amount 
	
  FROM #topaypaidpendingdata d 


ORDER BY d.lr_status, d.lr_create_date;                                                               
   
	print concat(cast(getdate() as varchar), ' Debug 04 report execution completed');		
final_exit:
	
end;

go

/*

DECLARE @sToBranches NVARCHAR(MAX);


SELECT @sToBranches =
    STUFF((
        SELECT ',' + CAST(row_id AS NVARCHAR(20))
        FROM tbl_branch        
        FOR XML PATH(''), TYPE
    ).value('.', 'NVARCHAR(MAX)'), 1, 1, '');



EXEC lgt_sp_to_pay_paid_pending_detail_grid
      @sPayType       = 'TO_PAY,PAID',  
      @sToDate  = '09-01-2026',
      @sToBranches    = @sToBranches,
      @sUseAllData    = '1';
		
*/	
