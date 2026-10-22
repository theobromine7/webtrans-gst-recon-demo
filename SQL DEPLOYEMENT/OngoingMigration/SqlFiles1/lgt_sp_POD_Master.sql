IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_POD_Master') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_POD_Master;
END;
GO 
--  lgt_sp_POD_Master  'LIST','','PENDING','','',268436597
--  lgt_sp_POD_Master  'LIST','','RESOLVED','','',268436597
CREATE PROCEDURE lgt_sp_POD_Master  
	 @opr VARCHAR (50),
	 @Doc VARCHAR (50) = NULL,
	 @TAB VARCHAR (50),
	 @Frm VARCHAR(10) = NULL,
	 @To VARCHAR(10) = NULL,
	 @LoginUser int 
AS
BEGIN
 
 if (@opr = 'list')
 begin
	SELECT 
	isnull(lrh.lr_id, '') as [CN ID],
	isnull(Corcust.cust_name, '') AS [Consignor],
	isnull(Concust.cust_name, '') AS [Consignee],
	isnull(dpt.name, '') as Department,CASE WHEN lrh.is_pod_created = 1 THEN 'TRUE' ELSE 'FALSE' END AS [Is POD Uploaded]

	FROM TBL_LR_HEAD lrh 
	LEFT join TBL_BUS_DEPT dpt WITH (NOLOCK) ON dpt.row_id = lrh.lr_created2bus_dept
	LEFT join TBL_BUS_CUST Concust WITH (NOLOCK) ON Concust.row_id = lrh.lr_con2bc_cust
	LEFT join TBL_BUS_CUST Corcust WITH (NOLOCK) ON Corcust.row_id = lrh.lr_cor2bc_cust
	WHERE ((@TAB = 'PENDING' and (is_pod_created = 0 )) OR (@TAB = 'RESOLVED' and (is_pod_created = 1))) 
	and lrh.lr_ops_status2app_elm = 268435477
	--and lrh.lr_created2bus_dept in (select usr_dept2bus_dept from tbl_user_dept where dept2user = @LoginUser)  
	--and (lrh.location2location is null or  lrh.location2location in (select m.loation2location from tbl_user_location m WITH (NOLOCK)  where m.user2user = @LoginUser ))
 end
 else if(@opr= 'POD_UPLOAD')                            
 begin                            
	update lrh set lrh.is_pod_created= 1, pod_upload_dt = GETDATE() from tbl_lr_head lrh where lr_id = @Doc                        
	select 'Record updated' message                     
 end                 
 else  if(@opr= 'DELETE')                            
 begin                            
	update lrh set lrh.is_pod_created= 0, pod_upload_dt = '' from tbl_lr_head lrh where lr_id = @Doc                        
	select 'Record updated' message                     
 end  
END
GO

 