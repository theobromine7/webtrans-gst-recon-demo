IF EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE name = 'lgt_sp_drs_register_detail_grid'
      AND type = 'P'
)
DROP PROCEDURE lgt_sp_drs_register_detail_grid;
GO

CREATE PROCEDURE lgt_sp_drs_register_detail_grid  
(  
    @sFromDate     DATE,
    @sToDate       DATE, 
    @sFromBranches VARCHAR(MAX)='',  
    @sUseAllData   VARCHAR(1) = '0'  
)  
AS  
BEGIN
    SET NOCOUNT ON;


    CREATE TABLE #branch (
        branch_row_id INT PRIMARY KEY
    );

    INSERT INTO #branch
    SELECT CAST([val] AS INT)
    FROM dbo.fn_String_To_Table(@sFromBranches, ',', 1);

  
    CREATE TABLE #ts_ids (
        ts_head_id INT PRIMARY KEY
    );

    INSERT INTO #ts_ids (ts_head_id)
    SELECT DISTINCT td.row_id
    FROM dbo.TBL_TEMPOSHEET_HEAD th
	INNER JOIN dbo.TBL_TEMPOSHEET_DET td
        ON th.row_id = td.ts_det2ts_head


    WHERE th.tdate >= @sFromDate
      AND th.tdate < DATEADD(DAY,1,@sToDate)
     
	 and (exists (select 1 from #branch b where b.branch_row_id=th.ts_from2branch) or @sFromBranches=''  or @sFromBranches='-1')
  
    CREATE TABLE #final (
        ts_head_id INT PRIMARY KEY,
        ts_no VARCHAR(50),
        ts_date DATE,
        branch VARCHAR(100),
		driver_name VARCHAR(100) , 
		user_name VARCHAR(100) ,      
        vehicle_no VARCHAR(50) ,
        vehicle_vendor VARCHAR(200) ,
		vehicle_type VARCHAR(200) ,
		vehicle_capacity DECIMAL(18,2) default 0,      

        gc_no VARCHAR(100) ,
		gc_date Date,
		consignor VARCHAR(500) ,
		consignee VARCHAR(500) ,
		from_branch VARCHAR(500) ,
		to_branch VARCHAR(500) ,
        gc_total DECIMAL(18,3) default 0,
		total_wt DECIMAL(18,3) default 0,
		total_qty int default 0,
		pay_type VARCHAR(500) ,
        
    );

   
    INSERT INTO #final (
        ts_head_id, ts_no, ts_date, branch,
        user_name,driver_name,vehicle_type,vehicle_capacity ,
        vehicle_no, vehicle_vendor
    )
    SELECT distinct
        td.row_id,
        th.temposheet_no,
        th.tdate,
        br.branch_name,
        u.login_id,
        th.drivername,
		vt.type_id,
		vt.carry_capacity,
        vm.rto_no,
        ven.cust_name
    FROM #ts_ids ids
    
    INNER JOIN dbo.TBL_TEMPOSHEET_DET td
        ON td.row_id = ids.ts_head_id
		INNER JOIN dbo.TBL_TEMPOSHEET_HEAD th
        ON th.row_id = td.ts_det2ts_head
    LEFT JOIN dbo.TBL_BRANCH br
        ON br.row_id = th.ts_from2branch
    LEFT JOIN dbo.TBL_USER u
        ON u.row_id = th.ts_create2user
		
    LEFT JOIN dbo.TBL_VEHICLE_MASTER vm
        ON vm.row_id = th.ts_vehicle2vehicle
LEFT JOIN dbo.TBL_VEHICLE_TYPE vt
        ON vm.vehicle2vehicle_type = vt.row_id
		
    LEFT JOIN dbo.TBL_BUS_CUST ven
        ON ven.row_id = vm.veh_vendor2account
    ;

    CREATE NONCLUSTERED INDEX IX_final_ts_head
        ON #final (ts_head_id);

  
    UPDATE f
    SET
        f.gc_no = lr.lr_id,
        f.gc_date = lr.creation_dt,
	   f.gc_total=ISNULL(TRY_CONVERT(DECIMAL(18,2), lr.grand_total), 0),
		f.total_qty=lr.lr_total_qty,
		f.total_wt=lr.lr_total_weight,
		f.pay_type=pay.name,
		f.consignor=cor.cust_name,
		f.consignee=con.cust_name,
		f.from_branch=fbr.branch_name,
		f.to_branch=tbr.branch_name

		
    FROM #final f
    INNER JOIN  dbo.TBL_TEMPOSHEET_DET td on  td.row_id = f.ts_head_id
        INNER JOIN #ts_ids ids
            ON ids.ts_head_id = td.row_id
        LEFT JOIN dbo.TBL_LR_HEAD lr
            ON lr.row_id = td.ts_det2lr_head
			left join tbl_app_list_elm pay on pay.row_id=lr.lr_payment_type2app_elm
			left join tbl_bus_cust con on con.row_id=lr.lr_con2bc_cust
			left join tbl_bus_cust cor on cor.row_id=lr.lr_cor2bc_cust
			left join tbl_branch fbr on fbr.row_id=lr.lr_frm2branch
			left join tbl_branch tbr on tbr.row_id=lr.lr_to2branch

        
 
    

     declare @sRwfDateFormat varchar(10) = 'dd/MM/yyyy';  
 if exists(select 1 from tbl_app_config_var where upper(var_name) = 'RWF_REPORT_DATE_FORMAT')   
 set @sRwfDateFormat = (select def_value from tbl_app_config_var where var_name = 'RWF_REPORT_DATE_FORMAT'); 
    SELECT 
	 
        ts_no ,
      format(ts_date,@sRwfDateFormat)  as  ts_date ,
        branch,
		isnull(driver_name ,'') as driver_name , 
		isnull(user_name,'') as user_name  ,      
        vehicle_no  ,
        vehicle_vendor  ,
		vehicle_type  ,
		vehicle_capacity ,      

        gc_no  ,
		format(gc_date,@sRwfDateFormat)  as  gc_date ,
		consignor  ,
		consignee  ,
		from_branch  ,
		to_branch  ,
        gc_total ,
		total_wt ,
		total_qty ,
		pay_type
    FROM #final
    ORDER BY ts_no

END
GO

GO

/*
DECLARE @sFromBranches NVARCHAR(MAX);



SELECT @sFromBranches =
    STUFF((
        SELECT ',' + CAST(row_id AS NVARCHAR(20))
        FROM tbl_branch where branch_name='CHINCHWAD'      
        FOR XML PATH(''), TYPE
    ).value('.', 'NVARCHAR(MAX)'), 1, 1, '');





EXEC lgt_sp_drs_register_detail_grid
      @sFromDate       = '01-23-2026',  
	   @sToDate       = '01-23-2026',  
      @sFromBranches  = @sFromBranches,      
      @sUseAllData    = '0';
	  */
