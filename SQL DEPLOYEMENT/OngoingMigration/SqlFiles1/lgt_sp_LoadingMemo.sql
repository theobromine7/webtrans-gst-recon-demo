 -- lgt_sp_LoadingMemo  2093936738  
   Alter PROCEDURE lgt_sp_LoadingMemo 
   (
   @nEntityRowId INT
   ) AS 
     BEGIN     
     SELECT       
	 lrh.row_id,    
	 isnull(brnch.branch_name,'') as BranchName,
	 isnull(bacc.name,'') as AccountName,
	 isnull(cust.cell_no,'') as Contact,
     isnull(bacc.gstin,'') as GstNumber,
     isnull(lrh.lr_id,'') as LoadingMemo,
	 isnull(lrh.creation_dt,'') as CreatedDate,
	 isnull(area.name,'') + ' ' + isnull(dst.district_name,'') + ' ' + isnull(stat.state_name,'') + ' ' + isnull(area.pincode,'') as FromLocation,    
     isnull(area1.name,'') + ' ' + isnull(dst.district_name,'') + ' ' + isnull(stat.state_name,'') + ' ' + isnull(area1.pincode,'') as ToLocation,
	 isnull(vty.type_id,'') as VehicleType,
	 isnull(vehmst.rto_no,'') as VehicelNo,
	 isnull(lrh.lr_id,'') as LrNumber,
	 isnull(bacc.gstin,'') as TransporterId,
	 isnull(cust.cust_name,'') as CustomerName,
	 isnull(lrh.driver_name,'') as DriverName,
	 isnull(lrh.driver_contact,'') as DriverNumber    
	 FROM  TBL_LR_HEAD lrh WITH (NOLOCK)   
	 left join tbl_location loc on loc.row_id = lrh.location2location 
	 left join TBL_VEHICLE_TYPE vty On lrh.lr_vehicle_type2app_elm = vty.row_id 
	 left join TBL_VEHICLE_MASTER vehmst on vehmst.row_id = lrh.lr_vehicle2vehicle 
	 left join TBL_VEHICLE_TYPE vehtyp on vehtyp.row_id = vehmst.vehicle2vehicle_type 
	 left join TBL_BUS_CUST cust on cust.row_id = lrh.lr_billingparty2bc_cust 
	 left join TBL_BUS_CUST cust1 On lrh.transporter2bus_cust = cust1.row_id 
	 left join TBL_ADDRESS addr On cust.bc2primary_addr = addr.row_id 
	 left join TBL_STATE stat On addr.address2state = stat.row_id 
	 left join TBL_AREA area On lrh.lr_colled_at2area = area.row_id 
	 left join TBL_AREA area1 On lrh.lr_del_area2area = area1.row_id 
	 left join TBL_DISTRICT dst On area.area_belongs2district = dst.row_id 
	 left join TBL_BRANCH brnch On lrh.lr_frm2branch = brnch.row_id 
	 left join TBL_BUS_ACC bacc On lrh.lr_created_for2account = bacc.row_id    
	 WHERE lrh.row_id = @nEntityRowId; 
	 END