if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveLAREntity') and type = 'P')
begin
   drop procedure lgt_sp_postSaveLAREntity;
end

go

          
      
CREATE proc [dbo].[lgt_sp_postSaveLAREntity]                                    
( @LARHeadID int,@LoginBranchID int,@LoginAccountID int,@LoginUserID int,@LoginDeptID int,@isNew int)                                  
            
as                                      
Begin               
 declare @lar_numer varchar(250)          
          DECLARE @Isroute INT;

SELECT @Isroute = def_value 
FROM TBL_APP_CONFIG_VAR 
WHERE var_name = 'IsRouteComp';  
declare @GDMDELIVERY int = dbo.rwf_fn_getAppListElmRowId('DELIVERY_TYPE','DIRECT_DELIVERY');
declare @nUnloaded int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','UNLOADED');
declare @nCrossing int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CROSSING'); 
declare @nDelivered int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED');


declare @nGdmUnloading int = dbo.rwf_fn_getAppListElmRowId('GDM_OPS_STATUS','UNLOADING');
declare @nGdmClosed int = dbo.rwf_fn_getAppListElmRowId('GDM_OPS_STATUS','GDM_STATUS_CLOSED');

declare @nLhsDispatched int = dbo.rwf_fn_getAppListElmRowId('LHS_STATUS','LHS_DISPATCHED');
declare @nLhsClosed int = dbo.rwf_fn_getAppListElmRowId('LHS_STATUS','LHS_STATUS_CLOSED');

declare @lar_lhs2lhs_head int,@lar_gdm2gdm int,@is_edit int;          
          
select @lar_lhs2lhs_head=lar_lhs2lhs_head,@lar_gdm2gdm=lar_gdm2gdm,@is_edit=isnull(is_edit,0) from tbl_lar_head where row_id=@LARHeadID          
     
 declare @lhs_final_br2branch int,  @veh_no2vehicle_master int, @iSFinal   int;      
 select top 1 @lhs_final_br2branch=lhs_final_br2branch,@veh_no2vehicle_master=veh_no2vehicle_master from TBL_LHS_HEAD where row_id=@lar_lhs2lhs_head     
    
update tbl_lar_head set  SaveThrAngularPage =1 where row_id=@LARHeadID            
   
  if @isNew=1          
  begin          
           
		EXEC lgt_sp_GetLARNumber @LoginBranchID,@lar_numer output                    
                    
		update tbl_lar_head set lar_numer=@lar_numer , SaveThrAngularPage =1 where row_id=@LARHeadID            
     
		
		
		
     
   update TBL_GDM_HEAD set gdm_status2app_elm=@nGdmClosed where row_id=@lar_gdm2gdm  
   
   if  not exists (select top 1 a.row_id from TBL_LHS_DET a          
			   inner join TBL_GDM_HEAD b on a.lhs_gdm2gdm_head=b.row_id          
			   inner join TBL_APP_LIST_ELM c on c.row_id=b.gdm_status2app_elm          
			   where a.lhs_det2lhs_head=@lar_lhs2lhs_head and b.gdm_to_br2branch=@LoginBranchID
			   and c.row_id not in (@nGdmClosed,@nGdmUnloading))          
   begin          
		update TBL_LHS_HEAD set lhs_status2app_elm=@nLhsDispatched where row_id=@lar_lhs2lhs_head  and @Isroute not in ( 1,2);

		if exists (select  top 1 row_id from tbl_LHS_route_seq where lhs_route2lhs_head=@lar_lhs2lhs_head and lhs_via_br_2branches=@LoginBranchID)     
			begin
				if exists (select  top 1 row_id from tbl_LHS_route_seq where lhs_route2lhs_head=@lar_lhs2lhs_head and lhs_via_br_2branches=@LoginBranchID and dispatched_datetime is null)  
					begin
						update tbl_LHS_route_seq set dispatched_datetime=GETDATE() where lhs_route2lhs_head=@lar_lhs2lhs_head and lhs_via_br_2branches=@LoginBranchID 

						declare   @veh_no2vehicle_masterdisp int          
						select top 1 @veh_no2vehicle_masterdisp=veh_no2vehicle_master from TBL_LHS_HEAD where row_id=@lar_lhs2lhs_head

						Declare @VehicleStatusVEH_IN_TRANSIT_DSBOARD int, @VehicleStatusVEH_IN_TRANSIT_DSBOARDtxt varchar(50);    
     
						select top 1 @VehicleStatusVEH_IN_TRANSIT_DSBOARD=e.row_id,@VehicleStatusVEH_IN_TRANSIT_DSBOARDtxt=e.name 
								from TBL_APP_LIST_ELM e with(nolock)                                 
								inner join TBL_APP_LIST a with(nolock) on  a.row_id=e.list_elm2app_list                                
						where list_ref='VEHICLE_STATUS' and e.elm_ref='VEH_IN_TRANSIT_DSBOARD';     
    
						 update TBL_VEHICLE_MASTER set     
							 TransitStatus=@VehicleStatusVEH_IN_TRANSIT_DSBOARDtxt,                            
							 veh_status2app_list_elm=@VehicleStatusVEH_IN_TRANSIT_DSBOARD 
						 where ROW_ID = @veh_no2vehicle_masterdisp   and @Isroute not in ( 1,2)
					end
			end  
	end        
        
     
   if  not exists (select top 1 a.row_id from TBL_LHS_DET a          
			   inner join TBL_GDM_HEAD b on a.lhs_gdm2gdm_head=b.row_id          
			   inner join TBL_APP_LIST_ELM c on c.row_id=b.gdm_status2app_elm          
			   where a.lhs_det2lhs_head=@lar_lhs2lhs_head  and c.row_id not in (@nGdmClosed,@nGdmUnloading))          
   begin     
		Declare @lhs_status2app_elm int;       
		select top 1  @lhs_status2app_elm=lhs_status2app_elm from  TBL_LHS_HEAD  where row_id=@lar_lhs2lhs_head     
		
		if @lhs_status2app_elm <> @nLhsClosed    
			begin    
				update TBL_LHS_HEAD set lhs_status2app_elm=@nLhsClosed where row_id=@lar_lhs2lhs_head     
				Declare @VehicleStatusReadyForLoading int, @VehicleStatusReadyForLoadingtxt varchar(50);    
    
				select top 1 @VehicleStatusReadyForLoading=e.row_id,@VehicleStatusReadyForLoadingtxt=e.name 
					from TBL_APP_LIST_ELM e with(nolock)                                 
					 inner join TBL_APP_LIST a with(nolock) on   a.row_id=e.list_elm2app_list                                
				where list_ref='VEHICLE_STATUS' and e.elm_ref='ReadyForLoading';     
    declare @nReadyForLoading int = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS','ReadyForLoading');
	  
	  update TBL_VEHICLE_MASTER set     
				 VecicleBranch2lhs_Head=null,                                
				 vehicledriver2contact=null,                                
				 row_id2lhs_Head= null,                                
				 TransitStatusDate=null,                                
				 TransitStatus=@VehicleStatusReadyForLoadingtxt,                            
				 veh_status2app_list_elm=@nReadyForLoading ,
				  vehicle2branch=null
				 where ROW_ID = @veh_no2vehicle_master      
		  end      
   end    
    
 end         
 
  ---------------- LR STATUS --------------------------------------------------------------
 -- if (@is_edit>0)
 -- BEGIN
	--	declare @nReturned int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','RETURNED');
	--	declare @nRTO int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','RTO');          
	--	declare @nDeliveryPlanned int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERY_PLANNED');

	--	declare @LRTable table(Id int primary key, Gdm_det_rowId int, lr_del_type2app_elm int, lr_row_id int )                                
	--	declare @nnnLRCounts int = 0, @nnnLRIndex int = 0      
		                            
	--	set @nnnLRIndex = 1;            
 --       declare @lr_head int, @Gdm_det_rowId int, @lr_del_type2app_elm int, @lr_to2branch int, @lr_row_id int;

	--	insert into @LRTable (Id,Gdm_det_rowId,lr_del_type2app_elm, lr_row_id)                              
	--					select ROW_NUMBER() over( order by lar_details2lar_head asc) AS Id,lar_details2gdm_details ,lar_details_del_type2app_elm, b.lr_dispatched2lr_head                             
	--					from TBL_LAR_DETAILS a join TBL_GDM_DETAILS b on a.lar_details2gdm_details=b.row_id where lar_details2lar_head=@LARHeadID          
 
	-- set @nnnLRCounts=@@rowcount;   

	--while (@nnnLRIndex <= @nnnLRCounts)                                           
	--   begin           
	--	   select @Gdm_det_rowId=Gdm_det_rowId,@lr_del_type2app_elm=lr_del_type2app_elm, @lr_row_id=lr_row_id, @lr_head=lr_row_id from @LRTable where Id=@nnnLRIndex      
       
	--	   select top 1 @lr_to2branch=lr_to2branch from TBL_LR_HEAD where row_id=@lr_head 
   
	--	   if(@GDMDELIVERY=@lr_del_type2app_elm)          
	--	   begin          
	--		   update TBL_LR_HEAD set lr_ops_status2app_elm=@nDelivered ,	lr_current_br2site = @LoginBranchID
	--   									,ops_status=@nDelivered, current_branch=@LoginBranchID  where row_id=@lr_head 
										
	--		  exec	lgt_sp_upsert_lr_tracking @lr_head,@nDelivered,@LARHeadID,'LAR',@LoginBranchID,@LoginUserID
		          
	--	   end          
	--	   else if(@lr_to2branch=@LoginBranchID)          
	--	   begin          
	--			update TBL_LR_HEAD set lr_ops_status2app_elm=@nUnloaded, lr_current_br2site = @LoginBranchID 
	--								,ops_status=@nUnloaded, current_branch=@LoginBranchID where row_id=@lr_head and lr_ops_status2app_elm not in (@nDelivered, @nDeliveryPlanned, @nRTO, @nReturned)
									
	--		 exec	lgt_sp_upsert_lr_tracking @lr_head,@nUnloaded,@LARHeadID,'LAR',@LoginBranchID,@LoginUserID

	--	   end          
	--	   else          
	--	   begin          
	--			update TBL_LR_HEAD set lr_ops_status2app_elm=@nCrossing, lr_current_br2site = @LoginBranchID 
	--								,ops_status=@nCrossing, current_branch=@LoginBranchID where row_id=@lr_head  and lr_ops_status2app_elm not in (@nDelivered, @nDeliveryPlanned, @nRTO, @nReturned)

	--		 exec	lgt_sp_upsert_lr_tracking @lr_head,@nCrossing,@LARHeadID,'LAR',@LoginBranchID,@LoginUserID
									
	--	   end   
          
	--	   set @nnnLRIndex=@nnnLRIndex+1;             
	--   end        
 --END
 if @isNew=1   
 BEGIN
	declare @nReturned int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','RETURNED');
	declare @nRTO int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','RTO');          
	declare @nDeliveryPlanned int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERY_PLANNED');

	declare @LRTable table(Id int primary key, Gdm_det_rowId int, lr_del_type2app_elm int, lr_row_id int )                                
	declare @nnnLRCounts int = 0, @nnnLRIndex int = 0      
	                            
	set @nnnLRIndex = 1;            
    declare @lr_head int, @Gdm_det_rowId int, @lr_del_type2app_elm int, @lr_to2branch int, @lr_row_id int;
    declare @oldStatus int, @nLast_f_row_id int, @sLastDocType varchar(20);   -- FIX: to store current LR status

	insert into @LRTable (Id,Gdm_det_rowId,lr_del_type2app_elm, lr_row_id)                              
		select ROW_NUMBER() over( order by lar_details2lar_head asc) AS Id,
		       lar_details2gdm_details,
		       lar_details_del_type2app_elm,
		       b.lr_dispatched2lr_head                             
		from TBL_LAR_DETAILS a 
		join TBL_GDM_DETAILS b on a.lar_details2gdm_details=b.row_id 
		where lar_details2lar_head=@LARHeadID          
  
	set @nnnLRCounts=@@rowcount;   

	while (@nnnLRIndex <= @nnnLRCounts)                                           
	begin           
		select @Gdm_det_rowId=Gdm_det_rowId,
		       @lr_del_type2app_elm=lr_del_type2app_elm, 
		       @lr_row_id=lr_row_id, 
		       @lr_head=lr_row_id 
		from @LRTable 
		where Id=@nnnLRIndex      
       
		select top 1 
		       @lr_to2branch=lr_to2branch,
		       @oldStatus=lr_ops_status2app_elm   -- FIX: capture existing LR status
		from TBL_LR_HEAD where row_id=@lr_head 
		
		select top 1 @nLast_f_row_id = _f_row_id, @sLastDocType=doc_type 
			From tbl_lr_tracking  where lr_id2lr_head=@lr_head order by row_id desc

		-- FIX: if previously Delivered but type changed from GDM to something else
		if (@oldStatus = @nDelivered AND @lr_del_type2app_elm <> @GDMDELIVERY)
		begin

		
			update TBL_LR_HEAD 
			set lr_ops_status2app_elm=@nUnloaded,
				lr_current_br2site = @LoginBranchID,
				ops_status=@nUnloaded,
				current_branch=@LoginBranchID  
			where row_id=@lr_head -- and  @isNew=1 
			  and lr_ops_status2app_elm not in (@nDeliveryPlanned, @nRTO, @nReturned)
			  and (@nLast_f_row_id=@LARHeadID and @sLastDocType='LAR') ;
			  
			 if @@ROWCOUNT>0
				exec lgt_sp_upsert_lr_tracking @lr_head,@nUnloaded,@LARHeadID,'LAR',@LoginBranchID,@LoginUserID;
		end
		else if(@GDMDELIVERY=@lr_del_type2app_elm)          
		begin          
			update TBL_LR_HEAD 
			set lr_ops_status2app_elm=@nDelivered,      --@nUnloaded
				lr_current_br2site = @LoginBranchID,
				ops_status=  @nDelivered ,   -- @nDelivered,
				current_branch=@LoginBranchID  
			where row_id=@lr_head  -- and  @isNew=1 ;
				  and lr_ops_status2app_elm not in (@nDelivered, @nDeliveryPlanned, @nRTO, @nReturned);
						
			exec lgt_sp_upsert_lr_tracking @lr_head,@nDelivered,@LARHeadID,'LAR',@LoginBranchID,@LoginUserID;		          
		end          
		else if(@lr_to2branch=@LoginBranchID)          
		begin          
			update TBL_LR_HEAD 
			set lr_ops_status2app_elm=@nUnloaded, 
				lr_current_br2site = @LoginBranchID,
				ops_status=@nUnloaded, 
				current_branch=@LoginBranchID 
			where row_id=@lr_head  -- and  @isNew=1 
			  and lr_ops_status2app_elm not in (@nDelivered, @nDeliveryPlanned, @nRTO, @nReturned);
									
			exec lgt_sp_upsert_lr_tracking @lr_head,@nUnloaded,@LARHeadID,'LAR',@LoginBranchID,@LoginUserID;
		end          
		else          
		begin          
			update TBL_LR_HEAD 
			set lr_ops_status2app_elm=@nCrossing, 
				lr_current_br2site = @LoginBranchID,
				isincludeinls=0,
				ops_status=@nCrossing, 
				current_branch=@LoginBranchID 
			where row_id=@lr_head -- and  @isNew=1 
			  and lr_ops_status2app_elm not in (@nDelivered, @nDeliveryPlanned, @nRTO, @nReturned);

			exec lgt_sp_upsert_lr_tracking @lr_head,@nCrossing,@LARHeadID,'LAR',@LoginBranchID,@LoginUserID;									
		end   
          
		set @nnnLRIndex=@nnnLRIndex+1;             
	end        
END

   -------------------------------------------------------------------------------------------  
 ---------------------------------------------------------------------------------------

	 declare @LRPODTable table(                              
		Id int primary key,                              
		Gdm_det_rowId int,          
		lr_del_type2app_elm int          
	)            
	declare @nnnPODLRCounts int = 0, @nnnPODLRIndex int = 0           
	insert into @LRPODTable (Id,Gdm_det_rowId,lr_del_type2app_elm)                              
	select ROW_NUMBER() over( order by lar_details2lar_head asc) AS Id,lar_details2gdm_details ,lar_details_del_type2app_elm                             
	from TBL_LAR_DETAILS where lar_details2lar_head=@LARHeadID and IsPodUpload=1        
       
	set @nnnPODLRCounts=@@rowcount;                              
	set @nnnPODLRIndex = 1;            
          
	 while (@nnnPODLRIndex <= @nnnPODLRCounts)                                           
	   begin           
	   declare @PODlr_head int;    
		declare @PODGdm_det_rowId int;    
	   declare @PODlr_del_type2app_elm int;          
              
	   select @PODGdm_det_rowId=Gdm_det_rowId,@PODlr_del_type2app_elm=lr_del_type2app_elm from @LRPODTable where Id=@nnnPODLRIndex      
       
	   select @PODlr_head= lr_dispatched2lr_head from TBL_GDM_DETAILS where row_id=@PODGdm_det_rowId  
   
	   if exists (select top 1 row_id from TBL_LR_HEAD where ISNULL(is_pod_upload,0)=0 and row_id=@PODlr_head)
	   begin
		update TBL_LR_HEAD set is_pod_upload=1 ,pod_upload_dt=GETDATE() where  row_id=@PODlr_head
		Declare @POD_Details_Status int
		select @POD_Details_Status=a.row_id from tbl_app_list_elm a with(nolock)
		join tbl_app_list b with(nolock) on a.list_elm2app_list=b.row_id
		where elm_ref ='RECEIVED' and	list_ref=	'POD_STATUS'

		declare @ds_numer varchar(250)
		EXEC lgt_sp_GetDSNumber @LoginBranchID,@ds_numer output  
	
		declare @Ds_head_RowId int                          
		SELECT @Ds_head_RowId=NEXT VALUE FOR seq_ds_head; 
		declare @POD_DETAILS_RowId int                          
		SELECT @POD_DETAILS_RowId=NEXT VALUE FOR seq_pod_details; 

		insert into TBL_DS_HEAD (row_id,ds_date,ds_id,ds_head2branch,ds_head2bus_acc,ds_head2bus_dept)
		values(@Ds_head_RowId,GETDATE(),@ds_numer,@LoginBranchID ,@LoginAccountID,@LoginDeptID)

		insert into TBL_POD_DETAILS (row_id,pod_lr2lr_head,pod_status2app_elm,pod_details2ds_head,pod_date,is_settled)
		values(@POD_DETAILS_RowId,@PODlr_head,@POD_Details_Status,@Ds_head_RowId ,GETDATE(),1)

	

	   end
           
   

          
	   set @nnnPODLRIndex=@nnnPODLRIndex+1;             
	   end 
    
	update TBL_LAR_DETAILS  set lar_details2gdm_head = (select  gdm_det2gdm_head from TBL_GDM_DETAILS where row_id = lar_details2gdm_details)  
   where  lar_details2lar_head =@LARHeadID --- as lar_details2gdm_head not updating from framework . for now updating from save sp.  
  
      
   DECLARE @pendingGdmCount INT;

SELECT 
    @pendingGdmCount = COUNT(*)
FROM TBL_LHS_DET a
INNER JOIN TBL_GDM_HEAD b 
    ON a.lhs_gdm2gdm_head = b.row_id
INNER JOIN TBL_APP_LIST_ELM c 
    ON c.row_id = b.gdm_status2app_elm
WHERE 
    a.lhs_det2lhs_head = @lar_lhs2lhs_head
    AND ISNULL(c.row_id, 0) NOT IN (@nGdmClosed, @nGdmUnloading);


IF (@pendingGdmCount = 0)
BEGIN
    
    UPDATE TBL_LHS_HEAD
    SET lhs_status2app_elm = @nLhsClosed
    WHERE row_id = @lar_lhs2lhs_head;

    
    DECLARE @VehicleStatusReadyForLoadingveh INT,
            @VehicleStatusReadyForLoadingtxtveh VARCHAR(50);

    SELECT TOP 1 
        @VehicleStatusReadyForLoadingveh = e.row_id,
        @VehicleStatusReadyForLoadingtxtveh = e.name
    FROM TBL_APP_LIST_ELM e WITH (NOLOCK)
    INNER JOIN TBL_APP_LIST a WITH (NOLOCK)
        ON a.row_id = e.list_elm2app_list
    WHERE 
        a.list_ref = 'VEHICLE_STATUS'
        AND e.elm_ref = 'ReadyForLoading';

  
    DECLARE @nReadyForLoadingVeh INT;
    SET @nReadyForLoadingVeh = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS', 'ReadyForLoading');

    UPDATE TBL_VEHICLE_MASTER
    SET
        VecicleBranch2lhs_Head = NULL,
        vehicledriver2contact = NULL,
        row_id2lhs_Head = NULL,
        TransitStatusDate = NULL,
        TransitStatus = @VehicleStatusReadyForLoadingtxtveh,
        veh_status2app_list_elm = @nReadyForLoadingVeh,
        vehicle2branch = NULL
    WHERE ROW_ID = @veh_no2vehicle_master;
END    
          
	 if @is_edit=1          
	 begin          
		update TBL_GDM_HEAD set gdm_status2app_elm=@nGdmUnloading where row_id=@lar_gdm2gdm          
	 end    
	 --Generate Case for short qty
	 exec lgt_sp_generateCase @LARHeadID, 'LAR', 'SHORT'
       
End 

