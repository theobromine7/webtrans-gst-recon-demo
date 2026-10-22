/* 
   Date          : 05-05-2025, 22-09-2025
   SP Name       : lgt_sp_godown_stock_grid
   Description   : This SP will get godown stock data to display on grid on Angular screen
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_godown_stock_summary_grid' and type = 'P')
begin
   drop procedure lgt_sp_godown_stock_summary_grid;
end

go

create procedure lgt_sp_godown_stock_summary_grid(
	
	@sPayType varchar(200),
	@sFromBranches varchar(max), 
	@sToBranches varchar(max),
	@sUseAllData varchar(1),
	@sLevel nvarchar(1)='1',
	@sfilter1   nvarchar(max)='',
	@sfilter2   nvarchar(max)='',
	@sfilter3   nvarchar(max)='',
	@sfilter4   nvarchar(max)=''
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
	declare @nClosedStatusRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CLOSED');
	
	declare @aFromBranches table (branch_row_id int primary key);
	declare @aToBranches table (branch_row_id int primary key);
	declare @aPayTypeRowIds table (app_elm_row_id int primary key);	
	
	
	declare @aSiteCntrBranches table (
			site_row_id int primary key, site_branch_name varchar(100), cntr_row_id int, cntr_branch_name varchar(100)
		);
		if @sUseAllData='1'
		begin

		insert into @aFromBranches (branch_row_id) 
		select a.row_id
		from tbl_branch a
		where a.branch_status2app_elm=@nActiveStatusRowId
	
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
	insert into @aFromBranches (branch_row_id) 
		select a.row_id
		from tbl_branch a
		where exists (
			select cast(val as int) 
			from dbo.fn_String_To_Table(@sFromBranches, ',', 1) 
			where cast(val as int) = a.row_id
		);
	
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
	and   b.elm_ref in (select val from dbo.fn_String_To_Table(@sPayType, ',', 1))
	
	end

create TABLE #godownsotckdata 
(
   
    lr_status          Nvarchar(200),
	lr_status_row_id               int,
	GcNo nvarchar(100),
	from_branch nvarchar(200),
	from_branch_row_id int,
	to_branch nvarchar(200),
	to_branch_row_id int,
	currunt_branch nvarchar(200),
	currunt_branch_row_id int,
	pay_type nvarchar(500),
	pay_type_row_id int,
	total_item_qty int,
	total_actual_wt Decimal(18,2),
	total_lr_amount  Decimal(18,2)
);

  
                                                              
                                          
 INSERT INTO #godownsotckdata (
   lr_status_row_id,GcNo,from_branch_row_id,to_branch_row_id,currunt_branch_row_id,pay_type_row_id,total_item_qty,total_actual_wt,total_lr_amount
)
SELECT 
   lr_ops_status2app_elm,lr_id, lr_frm2branch , lr_to2branch, lr_current_br2site,lr_payment_type2app_elm, lr_total_qty,lr_total_weight,grand_total                                                                     
 from  tbl_LR_head l WITH (NOLOCK)
inner join @aToBranches tobr ON tobr.branch_row_id=l.lr_to2branch 
inner join @aFromBranches fbr ON fbr.branch_row_id=l.lr_current_br2site
inner join @aPayTypeRowIds pay_type on pay_type.app_elm_row_id=l.lr_payment_type2app_elm
 
WHERE 
l.lr_ops_status2app_elm <> @nDeliveredStatusRowId
   AND l.lr_ops_status2app_elm <> @nCancelStatusRowId
   AND l.lr_ops_status2app_elm <> @nReturnStatusRowId
    AND l.lr_ops_status2app_elm <> @nClosedStatusRowId
    and 
	(@sLevel='1' 
	or (@sLevel='2' and  l.lr_ops_status2app_elm = @sfilter1)
	or (@sLevel='3' and  l.lr_current_br2site = @sfilter2 and l.lr_ops_status2app_elm = @sfilter1))
	----     Update all app list elm 
   update gd
   set gd.lr_status = lr_sts.name,
   gd.pay_type=lr_pay_type.name, 
    gd.from_branch = fb.branch_name,
   gd.to_branch = tb.branch_name,
   gd.currunt_branch = cb.branch_name
 
   from #godownsotckdata gd
   left join tbl_app_list_elm lr_sts with(nolock) on lr_sts.row_id=gd.lr_status_row_id
   left join tbl_app_list_elm lr_pay_type with(nolock) on lr_pay_type.row_id=gd.pay_type_row_id 
    left join tbl_branch fb with(nolock) on fb.row_id=gd.from_branch_row_id
   left join tbl_branch cb with(nolock) on cb.row_id=gd.currunt_branch_row_id
   left join tbl_branch tb with(nolock) on tb.row_id=gd.to_branch_row_id
  
   if @slevel='3'
  begin
     
   SELECT 
    lr_status,currunt_branch as branch,from_branch,to_branch,
	GcNo,
    CONVERT(NVARCHAR(MAX),COUNT(1)) AS lr_count,
    currunt_branch_row_id as _id,
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'TBB'   THEN 1 ELSE 0 END)) AS pay_type_tbb,
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'FOC'   THEN 1 ELSE 0 END)) AS pay_type_foc,
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'PAID'  THEN 1 ELSE 0 END)) AS pay_type_paid,
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'TO PAY' THEN 1 ELSE 0 END)) AS pay_type_topay,

   SUM(total_item_qty)    AS total_item_qty,
   SUM(total_actual_wt)    AS total_actual_wt,
   SUM(total_lr_amount)    AS total_lr_amount
FROM #godownsotckdata where currunt_branch_row_id=@sfilter2 and lr_status_row_id=@sfilter1
GROUP BY lr_status,lr_status_row_id,currunt_branch,currunt_branch_row_id,from_branch,to_branch,GcNo
ORDER BY lr_status;
    end

  if @slevel='2'
  begin
     
   SELECT 
    lr_status,currunt_branch as branch,
    CONVERT(NVARCHAR(MAX),COUNT(1)) AS lr_count,
    currunt_branch_row_id as _id,
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'TBB'   THEN 1 ELSE 0 END)) AS pay_type_tbb,
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'FOC'   THEN 1 ELSE 0 END)) AS pay_type_foc,
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'PAID'  THEN 1 ELSE 0 END)) AS pay_type_paid,
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'TO PAY' THEN 1 ELSE 0 END)) AS pay_type_topay,

   SUM(total_item_qty)    AS total_item_qty,
   SUM(total_actual_wt)    AS total_actual_wt,
   SUM(total_lr_amount)    AS total_lr_amount
FROM #godownsotckdata where lr_status_row_id=@sfilter1
GROUP BY lr_status,lr_status_row_id,currunt_branch,currunt_branch_row_id
ORDER BY lr_status;
    end  
	
	 if @slevel='1'
  begin
     
   SELECT 
    lr_status,lr_status_row_id as _id,
    CONVERT(NVARCHAR(MAX),COUNT(1)) AS lr_count,
    
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'TBB'   THEN 1 ELSE 0 END)) AS pay_type_tbb,
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'FOC'   THEN 1 ELSE 0 END)) AS pay_type_foc,
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'PAID'  THEN 1 ELSE 0 END)) AS pay_type_paid,
    CONVERT(NVARCHAR(MAX),SUM(CASE WHEN pay_type = 'TO PAY' THEN 1 ELSE 0 END)) AS pay_type_topay,

   SUM(total_item_qty)    AS total_item_qty,
   SUM(total_actual_wt)    AS total_actual_wt,
   SUM(total_lr_amount)    AS total_lr_amount
FROM #godownsotckdata
GROUP BY lr_status,lr_status_row_id
ORDER BY lr_status;
    end
   
	print concat(cast(getdate() as varchar), ' Debug 04 report execution completed');		
final_exit:
	
end;

go

/*

DECLARE @sFromBranches NVARCHAR(MAX);
DECLARE @sToBranches NVARCHAR(MAX);


SELECT @sFromBranches =
    STUFF((
        SELECT ',' + CAST(row_id AS NVARCHAR(20))
        FROM tbl_branch       
        FOR XML PATH(''), TYPE
    ).value('.', 'NVARCHAR(MAX)'), 1, 1, '');

SELECT @sToBranches =
    STUFF((
        SELECT ',' + CAST(row_id AS NVARCHAR(20))
        FROM tbl_branch        
        FOR XML PATH(''), TYPE
    ).value('.', 'NVARCHAR(MAX)'), 1, 1, '');



EXEC lgt_sp_godown_stock_summary_grid
      @sPayType       = 'TBB,PAID,TO_PAY,FOC',  
      @sFromBranches  = @sFromBranches,
      @sToBranches    = @sToBranches,
      @sUseAllData    = '0',
	  @sLevel ='3',
	  @sfilter1 =  '268435479',
	  @sfilter2  = '268436247'
		
*/	
