	if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_Get_Customer_DashboardData_Cust') and type = 'P')
	begin
	   drop procedure lgt_sp_Get_Customer_DashboardData_Cust;
	end

	go
	-- [lgt_sp_Get_Customer_DashboardData_Cust] 'LHS',0,0,'2025-12-10','2026-12-19','','26PNT00266'         
	--[lgt_sp_Get_Customer_DashboardData_Cust] 'LHS',0,0,'',''       
	--[lgt_sp_Get_Customer_DashboardData_Cust] 'LR',268496886,0,'2022-12-05','2026-12-19','',''       
	-- [lgt_sp_Get_Customer_DashboardData_Cust] 'getlrstatutscount',0,0,'2026-01-29','2026-02-05','',268438885       
	--[lgt_sp_Get_Customer_DashboardData_Cust] 'getlrstatutscount',0,0,'',268438885       
	-- [lgt_sp_Get_Customer_DashboardData_Cust] 'GPS',268496886,0,'2022-05-05','2026-12-21','',268438884       
	--[lgt_sp_Get_Customer_DashboardData_Cust] 'GPS',268678670,0,''      
	--   [lgt_sp_Get_Customer_DashboardData_Cust] 'LRGPS',268678670,2093936795,'2025-05-05','2026-12-21','',268438884    
	Create procedure [dbo].[lgt_sp_Get_Customer_DashboardData_Cust]                   
	@opr varchar(50),                    
	@lhsrowid int,                    
	@lr_row_id int,                    
	@createdt date,                    
	@createdtto date,                    
	@refno varchar(100),        
	@sUmbrellaSearchText VARCHAR(max) = ''        
	as                    
	Begin           
	if @opr='LHS'                    
	begin                 
	select distinct   
	CASE
		WHEN lhs.row_id IS NOT NULL THEN lhs.row_id
		WHEN tsh.row_id IS NOT NULL THEN tsh.row_id
		ELSE vm.row_id
	END AS row_id, 
	CASE     WHEN lhs.row_id IS NOT NULL THEN 'LHS'     WHEN tsh.row_id IS NOT NULL THEN 'DRS'     ELSE 'VEHICLE' END AS TrackingType,  
	CASE  
		WHEN lhs.row_id IS NOT NULL THEN  
			'LHS No -> ' + ISNULL(lhs.lhs_no,'') +  
			' -> ' + ISNULL(fb.Branch_name,'') +  
			' -> ' + ISNULL(tb.Branch_name,'')  
  
		WHEN tsh.row_id IS NOT NULL THEN  
			'DRS No -> ' + ISNULL(tsh.temposheet_no,'') +  
			' -> ' + ISNULL(fb.Branch_name,'') +  
			' -> ' + ISNULL(tb.Branch_name,'')  
  
		ELSE  
			'Vehicle -> ' + ISNULL(vm.rto_no,'')  
	END AS Title,  
	concat(cast(lhs.create_dt as date),  '  ||  ',                 
	case when elm.name ='Dispatched' then '<span class=''badge badge-warning''>'           
	 when elm.elm_ref ='DELIVERED' then '<span class=''label badge badge-success''>'           
	else '<span class=''label badge badge-secondary''>' end          
	,elm.name, '</span>') as lhsInfo ,
	CASE
		WHEN ISNULL(vm.UnderMaintainance,0)=1
			THEN 'Under Maintenance'
		ELSE ISNULL(Vmelm.name,'')
	END AS [status],
	 ISNULL(lhs.driver_name, '') + ' -> ' +  ISNULL(lhs.driver_contact, '')  AS Driver_name,        
	isnull(vm.rto_no, '') as VehicleNo             
	from TBL_VEHICLE_MASTER Vm with(nolock)                          
	left join TBL_LHS_HEAD lhs ON Vm.row_id2lhs_Head = lhs.row_id        
	left join TBL_APP_LIST_ELM elm on elm.row_id = lhs.lhs_status2app_elm             
	left join TBL_APP_LIST_ELM Vmelm on Vmelm.row_id = vm.veh_status2app_list_elm        
	 inner join tbl_app_list_elm VehSt with (nolock) on vehst.row_id = vm.veh_cond_status2app_elm        
	left join TBL_LHS_DET lhsdet with(nolock) on lhsdet.lhs_det2lhs_head=lhs.row_id                    
	LEFT JOIN TBL_GDM_HEAD gdmh WITH (NOLOCK) ON gdmh.row_id = lhsdet.lhs_gdm2gdm_head        
	LEFT JOIN TBL_GDM_DETAILS gdmd WITH (NOLOCK) ON gdmd.gdm_det2gdm_head = gdmh.row_id        
	LEFT JOIN TBL_LR_HEAD lrh WITH (NOLOCK) ON lrh.row_id = gdmd.lr_dispatched2lr_head         
	LEFT JOIN TBL_CITY Dct WITH (NOLOCK) ON Dct.row_id = lhs.lhs_city2city        
	LEFT JOIN TBL_branch Fb WITH (NOLOCK) ON Fb.row_id = lhs.lhs_org_br2branch        
	LEFT JOIN TBL_branch tb WITH (NOLOCK) ON tb.row_id = lhs.lhs_final_br2branch       
	LEFT JOIN TBL_TEMPOSHEET_HEAD tsh ON vm.row_id2drs_Head = tsh.row_id  
	LEFT JOIN TBL_TEMPOSHEET_DET tsd WITH (NOLOCK) ON tsd.ts_det2lr_head = tsh.row_id      
	where  
	 VehSt.elm_ref='ACTIVE'  
	AND (                  ISNULL(vm.UnderMaintainance,0) = 1
	or  lhs.row_id IS NOT NULL    OR tsh.row_id IS NOT NULL    OR (vm.row_id2lhs_Head IS NULL AND vm.row_id2drs_Head IS NULL) ) AND (       lhs.row_id IS NULL    OR lhs.lhs_status2app_elm NOT IN (268435500) )  
 
	  and        
	 1 = case         
		when len(@refno) < 3 then 1          
		when (lrh.reference_no = @refno) then 1           
		when (vm.rto_no = @refno) then 1           
		else 0         
	end          
	AND         
	1 = (        
		CASE        
			WHEN @sUmbrellaSearchText = '' THEN 1        
			WHEN @sUmbrellaSearchText = '0' THEN 1        
			WHEN @sUmbrellaSearchText <> ''     
				 AND (  EXISTS (SELECT items FROM dbo.Split(@sUmbrellaSearchText, ',')        
								WHERE RTRIM(LTRIM(items)) = lhs.lhs_no) 
					 OR EXISTS (SELECT items FROM dbo.Split(@sUmbrellaSearchText, ',')        
								WHERE RTRIM(LTRIM(items)) = vm.rto_no) 
					 OR EXISTS (SELECT items FROM dbo.Split(@sUmbrellaSearchText, ',')        
								WHERE RTRIM(LTRIM(items)) = lrh.lr_id)  
					 OR EXISTS (SELECT items FROM dbo.Split(@sUmbrellaSearchText, ',')        
								WHERE RTRIM(LTRIM(items)) = tsh.temposheet_no)    
			 )        
			THEN 1        
			ELSE 0        
		END        
	)                     
		  ORDER BY 
	row_id  
  
	DESC          
	end                    
	ELSE IF @opr='LR'
	BEGIN
	   DECLARE @LRLHSID INT,
			@LRTSID INT;
		SELECT
			@LRLHSID = row_id2lhs_head,
			@LRTSID  = row_id2drs_head
		FROM TBL_VEHICLE_MASTER
		WHERE row_id = @lhsrowid;
		IF @LRLHSID IS NULL
			SET @LRLHSID = CASE
							WHEN EXISTS(SELECT 1
										FROM TBL_LHS_HEAD
										WHERE row_id=@lhsrowid)
							THEN @lhsrowid
						 END;

		IF @LRTSID IS NULL
			SET @LRTSID = CASE
							WHEN EXISTS(SELECT 1
										FROM TBL_TEMPOSHEET_HEAD
										WHERE row_id=@lhsrowid)
							THEN @lhsrowid
						END;
		IF @LRLHSID IS NOT NULL
		BEGIN

			SELECT DISTINCT
				lrh.row_id,
				lhs.row_id AS lhsrowid,
				lhs.lhs_no,
				CONCAT(lrh.lr_id,' || ',lrh.reference_no) AS Title,
				CONCAT(
					ISNULL(bccor.cust_name,''),
					' || ',
					ISNULL(bccon.cust_name,''),
					'<br>',
					CASE
						WHEN elm.elm_ref='DISPATCHED' THEN '<span class=''badge badge-warning''>'
						WHEN elm.elm_ref='DELIVERED' THEN '<span class=''badge badge-success''>'
						ELSE '<span class=''badge badge-secondary''>'
					END,
					elm.name,
					'</span>'
				) AS LrInfo,
				lrh.lr_id
			FROM TBL_LHS_DET lhsdet
			INNER JOIN TBL_GDM_HEAD gdmh ON gdmh.row_id=lhsdet.lhs_gdm2gdm_head
			INNER JOIN TBL_GDM_DETAILS gdmd ON gdmd.gdm_det2gdm_head=gdmh.row_id
			INNER JOIN TBL_LR_HEAD lrh ON lrh.row_id=gdmd.lr_dispatched2lr_head
			INNER JOIN TBL_LHS_HEAD lhs ON lhs.row_id=lhsdet.lhs_det2lhs_head
			INNER JOIN tbl_bus_cust bccon ON bccon.row_id=lrh.lr_con2bc_cust
			INNER JOIN tbl_bus_cust bccor ON bccor.row_id=lrh.lr_cor2bc_cust
			INNER JOIN tbl_app_list_elm elm ON elm.row_id=lrh.lr_ops_status2app_elm
			WHERE lhs.row_id=@LRLHSID;
		END
		ELSE IF @LRTSID IS NOT NULL
		BEGIN
			SELECT DISTINCT
				lrh.row_id,
				tsh.row_id AS lhsrowid,
				tsh.temposheet_no AS lhs_no,
				CONCAT(lrh.lr_id,' || ',lrh.reference_no) AS Title,
				CONCAT(
					ISNULL(bccor.cust_name,''),
					' || ',
					ISNULL(bccon.cust_name,''),
					'<br>',
					CASE
						WHEN elm.elm_ref='DISPATCHED' THEN '<span class=''badge badge-warning''>'
						WHEN elm.elm_ref='DELIVERED' THEN '<span class=''badge badge-success''>'
						ELSE '<span class=''badge badge-secondary''>'
					END,
					elm.name,
					'</span>'
				) AS LrInfo,
				lrh.lr_id
			FROM TBL_TEMPOSHEET_DET tsd
			INNER JOIN TBL_TEMPOSHEET_HEAD tsh ON tsh.row_id=tsd.ts_det2ts_head
			INNER JOIN TBL_LR_HEAD lrh ON lrh.row_id=tsd.ts_det2lr_head
			INNER JOIN tbl_bus_cust bccon ON bccon.row_id=lrh.lr_con2bc_cust
			INNER JOIN tbl_bus_cust bccor ON bccor.row_id=lrh.lr_cor2bc_cust
			INNER JOIN tbl_app_list_elm elm ON elm.row_id=lrh.lr_ops_status2app_elm
			WHERE tsh.row_id=@LRTSID;
		END
	END
	  ELSE IF @opr = 'getlrstatutscount'        
	BEGIN     
		SELECT        
		SUM(CASE WHEN a.elm_ref = 'ReadyForLoading' THEN 1 ELSE 0 END) AS ReadyForLoading, 
		SUM(CASE WHEN a.elm_ref = 'VEH_IN_TRANSIT_DSBOARD' THEN 1 ELSE 0 END) AS 'Veh In Transit',  
		SUM(CASE WHEN a.elm_ref = 'PARKED' THEN 1 ELSE 0 END) AS PARKED,  
		SUM(CASE WHEN a.elm_ref = 'VEHICLE_DASHBOARD_PARKED' THEN 1 ELSE 0 END) AS 'Unloading Pending',  
		SUM(CASE WHEN a.elm_ref = 'REPAIRE' THEN 1 ELSE 0 END) AS REPAIRE,
		SUM(CASE WHEN ISNULL(vm.UnderMaintainance,0) = 1 THEN 1 ELSE 0 END) AS UnderMaintenance,  
			COUNT(vm.row_id) AS TotalVehicles        
        
		FROM TBL_VEHICLE_MASTER vm WITH (NOLOCK)        
	 inner join tbl_app_list_elm VehSt with (nolock) on vehst.row_id = vm.veh_cond_status2app_elm        
	  LEFT JOIN TBL_LHS_HEAD lhs WITH (NOLOCK)         ON vm.row_id2lhs_head = lhs.row_id        
		LEFT JOIN TBL_APP_LIST_ELM a  ON a.row_id = vm.veh_status2app_list_elm        
		WHERE  VehSt.elm_ref='ACTIVE'     
       
	END        
  
	else if @opr='getlrstatutsList'                    
	begin                    
	--select 1                    
		 if(@refno='Partial Returned')          
	  begin          
	 select  v.rto_no as [Vehicle]           
	, b.reference_no  as Shipment                 
	, b.lr_id  as 'Lr Id'             
	,bc.cust_name as Consignee           
	,partno 'Part No'          
	,item_desc 'Part Description'          
	,item_qty 'Qty'                   
	from tbl_lr_head b with(nolock)  join tbl_bus_cust bc with(nolock) on bc.row_id=b.lr_con2bc_cust            
	 inner join tbl_lr_details lrd with(nolock) on b.row_id = lrd.lr_details2lr_head          
	 inner join tbl_vehicle_master v with(nolock) on v.row_id=b.lr_vehicle2vehicle          
           
	where                
	b.lr_ops_status2app_elm =999539074          
	  order by 1,2,3          
           
	  end          
	 else if(@refno='Full Returned')          
	  begin          
	 select distinct v.rto_no as [Vehicle]           
	, b.reference_no  as Shipment                 
	, b.lr_id  as 'Lr Id'             
	,bc.cust_name as Consignee               
	from tbl_lr_head b with(nolock)  join tbl_bus_cust bc with(nolock) on bc.row_id=b.lr_con2bc_cust            
	 inner join tbl_lr_details lrd with(nolock) on b.row_id = lrd.lr_details2lr_head          
	 inner join tbl_vehicle_master v with(nolock) on v.row_id=b.lr_vehicle2vehicle          
           
	where                  
		b.lr_ops_status2app_elm =268435663            
	  order by 1,2,3          
           
	  end          
	  else          
	  begin               
	select  v.rto_no as 'Vehicle No'           
	, a.reference_no  as Shipment                 
	, b.lr_id  as 'Lr Id'            
	,bc.cust_name as Consignee                      
                    
	from tbl_indent_head a with(nolock)           
	  join tbl_bus_cust bc with(nolock) on bc.row_id=a.lr_con2bc_cust                
	 left join tbl_lr_head b with(nolock) on a.row_id = b.indentid2Indent_Head   and  b.lr_ops_status2app_elm<>268435478          
	 left outer join tbl_vehicle_master v with(nolock) on v.row_id=b.lr_vehicle2vehicle          
	where         
	--convert(date,a.expected_collection_date)>=convert(date,@createdt)                   
	--and convert(date,a.expected_collection_date)<=convert(date,@createdtto)           
	--and a.location2location=10          
	  --and        
	  1= case when @refno='Total Orders' then 1           
	  when @refno='Confirm Orders' and isnull(b.row_id,0)>0 then 1           
	  when @refno='Ready To Dispatch' and b.lr_ops_status2app_elm in (268435473) then 1           
	  when @refno='In-Transit' and b.lr_ops_status2app_elm in (268435474,268435629,898435930) then 1           
	  when @refno='Delivery Planned' and b.lr_ops_status2app_elm in (268435476) then 1           
	  when @refno='Delivered' and b.lr_ops_status2app_elm in (268435477,999539027) then 1           
	  when @refno='Partial Returned' and b.lr_ops_status2app_elm in (999539074) then 1           
	  when @refno='Full Returned' and b.lr_ops_status2app_elm in (268435663) then 1           
	  else 0 end              
	  order by 1            
	  end            
	end           
 
	ELSE IF @opr='GPS'
	BEGIN

		DECLARE
			@VehicleRowId INT,
			@LHSID INT,
			@DRSID INT;
		SELECT
			@VehicleRowId = vm.row_id,
			@LHSID = vm.row_id2lhs_head,
			@DRSID = vm.row_id2drs_head
		FROM TBL_VEHICLE_MASTER vm
		WHERE vm.row_id = @lhsrowid;
		IF @VehicleRowId IS NULL
		BEGIN
			SELECT
				@VehicleRowId = vm.row_id,
				@LHSID = lhs.row_id
			FROM TBL_LHS_HEAD lhs
			INNER JOIN TBL_VEHICLE_MASTER vm ON vm.row_id = lhs.veh_no2vehicle_master
			WHERE lhs.row_id = @lhsrowid;
		END
		IF @VehicleRowId IS NULL
		BEGIN
			SELECT
				@VehicleRowId = vm.row_id,
				@DRSID = tsh.row_id
			FROM TBL_TEMPOSHEET_HEAD tsh
			INNER JOIN TBL_VEHICLE_MASTER vm ON vm.row_id2drs_head = tsh.row_id
			WHERE tsh.row_id = @lhsrowid;
		END
		SELECT
			vm.row_id,
			vm.row_id AS lhsrowid,
			'' AS lhs_no,
			vm.gps_latitude AS lat,
			vm.gps_longitude AS lng,
			vm.rto_no AS remark,
			'VEHICLE' AS location,
			ISNULL(vs.name,'') AS [status]
		FROM TBL_VEHICLE_MASTER vm
		LEFT JOIN TBL_APP_LIST_ELM vs ON vs.row_id = vm.veh_status2app_list_elm
		WHERE vm.row_id = @VehicleRowId
		  AND LEN(ISNULL(vm.gps_latitude,'')) > 3
		  AND LEN(ISNULL(vm.gps_longitude,'')) > 3;
		IF @LHSID IS NULL
			RETURN;
		SELECT TOP 1
			0,
			lhs.row_id,
			lhs.lhs_no,
			bccor.latitude,
			bccor.longitude,
			CONCAT(lhs.lhs_no,' || ',vm.rto_no),
			'PICKUP',
			''
		FROM TBL_LHS_HEAD lhs
		INNER JOIN TBL_VEHICLE_MASTER vm ON vm.row_id = lhs.veh_no2vehicle_master
		INNER JOIN TBL_LHS_DET lhsdet ON lhsdet.lhs_det2lhs_head = lhs.row_id
		LEFT JOIN TBL_GDM_HEAD gdmh ON gdmh.row_id = lhsdet.lhs_gdm2gdm_head
		LEFT JOIN TBL_GDM_DETAILS gdmd ON gdmd.gdm_det2gdm_head = gdmh.row_id
		LEFT JOIN TBL_LR_HEAD lrh ON lrh.row_id = gdmd.lr_dispatched2lr_head
		INNER JOIN tbl_bus_cust bccor ON bccor.row_id = lrh.lr_cor2bc_cust
		WHERE lhs.row_id = @LHSID
		  AND LEN(ISNULL(bccor.latitude,'')) > 3
		  AND LEN(ISNULL(bccor.longitude,'')) > 3;
		SELECT DISTINCT
			lrh.row_id,
			lhs.row_id,
			lhs.lhs_no,
			bccon.latitude,
			bccon.longitude,
			lrh.lr_id + ' ' + bccon.cust_name +
			' [' + ISNULL(lrh.reference_no,'') + ']',
			'DELIVERY',
			e.name
		FROM TBL_LHS_HEAD lhs
		INNER JOIN TBL_LHS_DET lhsdet ON lhsdet.lhs_det2lhs_head = lhs.row_id
		LEFT JOIN TBL_GDM_HEAD gdmh ON gdmh.row_id = lhsdet.lhs_gdm2gdm_head
		LEFT JOIN TBL_GDM_DETAILS gdmd ON gdmd.gdm_det2gdm_head = gdmh.row_id
		LEFT JOIN TBL_LR_HEAD lrh ON lrh.row_id = gdmd.lr_dispatched2lr_head
		INNER JOIN tbl_bus_cust bccon ON bccon.row_id = lrh.lr_con2bc_cust
		INNER JOIN tbl_app_list_elm e ON e.row_id = lrh.lr_ops_status2app_elm
		WHERE lhs.row_id = @LHSID
		  AND LEN(ISNULL(bccon.latitude,'')) > 3
		  AND LEN(ISNULL(bccon.longitude,'')) > 3;

	END
	END