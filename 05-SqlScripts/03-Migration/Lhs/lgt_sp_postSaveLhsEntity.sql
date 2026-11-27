 if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_postSaveLhsEntity' and type = 'P')
begin
   drop procedure lgt_sp_postSaveLhsEntity;
end

go

create procedure [dbo].[lgt_sp_postSaveLhsEntity](
   @nLhsHeadRowId int,
   @lIsNewLhsEntry bit,   
   @nLoginBranchRowId int,  
   @sFinancialYear varchar(4),   
   @sAddedGdmRowIds varchar(3000),  
   @sDeletedGdmRowIds varchar(3000),
   @sLhsJsonEntity varchar(max)
)   
as
begin 
   declare @sCustomErrMsg varchar(500) = '', @sLhsSaveFailedMsg varchar(500) = '';
   declare @sNewLhsNo varchar(20) = '',
   @nLhsHeadExists int = (select count(*) from tbl_lhs_head where row_id = @nLhsHeadRowId and @nLhsHeadRowId >0);  
   declare @nGdmCounts int = 0, @nGdmIndex int = 0, @nGdmBeingProcessRowId int = 0;    
   			declare @nLhsTypeRowIdRegular int = dbo.rwf_fn_getAppListElmRowId('LHS_TYPE','REGULAR_LHS') --
			select @nLhsTypeRowIdRegular
			select * from TBL_APP_LIST_ELM where name like '%regular%'
   /* For unit testing from SQL window */  
   declare @nAddedGdmUpdated int = 0, @nDeletedGdmUpdated int = 0;  


   /*  update vehicle no of gdm  from tbl_lhs head   */ 
   UPDATE gdm
	SET gdm.gdm_vehicle2vehicle = lhs.veh_no2vehicle_master,
	gdm.gdm_veh2bus_cust=lhs.lhs_veh_vendor2bus_cust
	,gdm.gdm_vehicletype2vehicle_type=lhs.lhs_veh_type2vehicle_type
	FROM tbl_gdm_head gdm
	INNER JOIN tbl_lhs_det det ON det.lhs_gdm2gdm_head = gdm.row_id
	INNER JOIN tbl_lhs_head lhs ON det.lhs_det2lhs_head = lhs.row_id
	WHERE lhs.row_id = @nLhsHeadRowId;
  
   /* Get all valid status for GDM to reset and validate before moving to linked to lhs */  
  declare @nGdmLinktoLhsRowId int = dbo.rwf_fn_getAppListElmRowId('GDM_OPS_STATUS','LINK_TO_LHS');
  declare @nLoadingRowId int = dbo.rwf_fn_getAppListElmRowId('GDM_OPS_STATUS','LOADING');
  declare @nDispatchRowId int = dbo.rwf_fn_getAppListElmRowId('GDM_OPS_STATUS','DISPATCH');
  
   declare @aGdmRowIds table (  
      gdm_row_id int primary key,  
      gdm_index int  
   );  
   --lock added.... after payment entry against this lhs no  will not editable 
--   IF EXISTS
--(
--    SELECT 1
--    FROM tbl_lhs_head lhs
--    INNER JOIN [TBL_REFERENCE ] rf
--        ON rf.referenceid = lhs.lhs_no
--    INNER JOIN tbl_bill_challans_det bd
--        ON bd.bill_chal2challan = rf.row_id
--    WHERE lhs.row_id = @nLhsHeadRowId
--      AND rf.Ref_FromDocument = 'LHS'
--      AND rf.ref_type2app_elm = 268435682
--      AND rf.amt_type2app_elm = 268435634
--)
--BEGIN
--    SET @sCustomErrMsg =  'Existing LHS Payment Done From Payment Entry Please Refresh';

--    GOTO Custom_Error_Exit;
--END
   
   if (@nLhsHeadExists < 1) begin
      set @sCustomErrMsg = replace('Lhs entity with row id ''{0}'' does not exists post save process aborted','{0}',cast(@nLhsHeadRowId as varchar));
      goto Custom_Error_Exit;
   end;   
   
   /* Process added Gdm Ids for status update to link to LHS */
   insert into @aGdmRowIds (gdm_index, gdm_row_id)
   select row_number() over(order by val asc) as row_num, val 
   from dbo.fn_String_To_Table(@sAddedGdmRowIds,',',1);
   
   set @nGdmCounts = @@rowcount;
   set @nGdmIndex = 1;
   
   while (@nGdmIndex <= @nGdmCounts) begin   
      select @sLhsSaveFailedMsg = (
         select concat('Lhs save failed, GDM ''', a.gdm_id, ''' with date ''', format(a.create_date,'dd-MM-yyyy'), ''' status ''',b.name, ''' cannot be added to Lhs')  
         from tbl_gdm_head a with (updlock), tbl_app_list_elm b
         where a.gdm_status2app_elm = b.row_id
         and   a.gdm_status2app_elm not in (@nLoadingRowId, @nDispatchRowId)
         and   a.row_id = (select gdm_row_id from @aGdmRowIds where gdm_index = @nGdmIndex)
      );
      set @sLhsSaveFailedMsg  = isnull(@sLhsSaveFailedMsg ,'');
      if (len(@sLhsSaveFailedMsg ) > 0) break; 
   
      update tbl_gdm_head
      set gdm_status2app_elm = @nGdmLinktoLhsRowId
      where row_id = (select gdm_row_id from @aGdmRowIds where gdm_index = @nGdmIndex);      

      set @nGdmIndex = @nGdmIndex + 1;
   end;

   /* If Via multi tab user add same GC added to other GDM or two differ user already added GC to other GDM */
   if (len(@sLhsSaveFailedMsg) > 0) begin
      set @sCustomErrMsg = @sLhsSaveFailedMsg;
      goto Custom_Error_Exit;
   end;
   
   /* Process deleted Gdm Ids for status update to loading */
   delete from @aGdmRowIds;
   
   insert into @aGdmRowIds (gdm_index, gdm_row_id)
   select row_number() over(order by val asc) as row_num, val 
   from dbo.fn_String_To_Table(@sDeletedGdmRowIds,',',1);
   
   set @nGdmCounts = @@rowcount;
   set @nGdmIndex = 1;
   
   while (@nGdmIndex <= @nGdmCounts) begin   
      select @sLhsSaveFailedMsg = (
         select concat('Lhs save failed, GDM ''', a.gdm_id, ''' with date ''', format(a.create_date,'dd-MM-yyyy'), ''' status ''',b.name, ''' cannot be removed from Lhs')  
         from tbl_gdm_head a with (updlock), tbl_app_list_elm b
         where a.gdm_status2app_elm = b.row_id
         and   a.gdm_status2app_elm <> @nGdmLinktoLhsRowId  
         and   a.row_id = (select gdm_row_id from @aGdmRowIds where gdm_index = @nGdmIndex)
      );
      set @sLhsSaveFailedMsg  = isnull(@sLhsSaveFailedMsg ,'');
      if (len(@sLhsSaveFailedMsg ) > 0) break; 
   
      update tbl_gdm_head
      set gdm_status2app_elm = @nLoadingRowId
      where row_id = (select gdm_row_id from @aGdmRowIds where gdm_index = @nGdmIndex);      

      set @nGdmIndex = @nGdmIndex + 1;
   end;

   /* Ig Via multi tab user GDM status modified some way so GDM is not in Linked to LHS (rare case) */
   if (len(@sLhsSaveFailedMsg) > 0) begin
      set @sCustomErrMsg = @sLhsSaveFailedMsg;
      goto Custom_Error_Exit;
   end;   

   exec lgt_sp_account_posting_lhs_purchase 
      @nLhsHeadRowId = @nLhsHeadRowId,
      @lIsNewLhsEntry = @lIsNewLhsEntry ,   
      @nLoginBranchRowId = @nLoginBranchRowId,  
      @sFinancialYear = @sFinancialYear,   
      @sLhsJsonEntity = @sLhsJsonEntity;
   
   --Condition Added for changing vehicle
declare @nVehicleStatusRowId int = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS','VEH_IN_TRANSIT_DSBOARD');
declare @nVehicleReadyToload int = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS','ReadyForLoading');

  declare @nCurrentBranchRowId int = 0, @dTransitionDate datetime2 = null, @sTransitionStatus varchar(50) ='';  
   declare @nVehicleRowId int = 0;
     select 
         @nCurrentBranchRowId = lhs_curr_br2branch, @dTransitionDate = create_dt,
         @sTransitionStatus = (select name from tbl_app_list_elm where row_id = @nVehicleStatusRowId),
         @nVehicleRowId = veh_no2vehicle_master
      from tbl_lhs_head 
      where row_id = @nLhsHeadRowId; 
	  update tbl_vehicle_master 
      set row_id2lhs_head = @nLhsHeadRowId
	  ,veh_status2app_list_elm=@nVehicleReadyToload
	   where row_id = @nVehicleRowId;  
	   --revert first added vehicle status
	    update tbl_vehicle_master 
      set row_id2lhs_head = null
	  ,veh_status2app_list_elm=@nVehicleReadyToload
	   where row_id in( select row_id from TBL_VEHICLE_MASTER vm  where 
	   row_id2lhs_head= @nLhsHeadRowId  and vm.row_id <>@nVehicleRowId);  
	  ---
	  /*------------------------------------------------------------
  ASSIGN LHS ? TRIP (ONLY FOR OWN VEHICLE)
------------------------------------------------------------*/

    DECLARE @nVehicleTypeOwn INT =
    dbo.rwf_fn_getAppListElmRowId('VEHICLE_OWNER_TYPE', 'OWNED');

	

	UPDATE lhs
    SET lhs.lhs_head2trip = NULL
    FROM tbl_lhs_head lhs
    JOIN tbl_vehicle_master vm
    ON vm.row_id = lhs.veh_no2vehicle_master
    WHERE lhs.row_id = @nLhsHeadRowId
    AND vm.vehicle_ownership2app_elm <> @nVehicleTypeOwn;
	
    --UPDATE lhs
    --SET lhs.lhs_head2trip = t.row_id
    --FROM tbl_lhs_head lhs
    --JOIN tbl_vehicle_master vm
    --ON vm.row_id = lhs.veh_no2vehicle_master
    --JOIN tbl_trip t
    --ON t.vehicle_no = vm.row_id
    --AND t.is_final_close = 0              -- ? or active status condition
    --WHERE lhs.row_id = @nLhsHeadRowId
    --AND vm.vehicle_ownership2app_elm = @nVehicleTypeOwn;

	UPDATE lh
SET lh.lhs_head2trip = vm.row_id2trip
FROM dbo.tbl_lhs_head lh
INNER JOIN dbo.TBL_VEHICLE_MASTER vm
    ON vm.row_id = lh.veh_no2vehicle_master
INNER JOIN dbo.tbl_trip t
    ON t.row_id = vm.row_id2trip
WHERE lh.row_id = @nLhsHeadRowId
  AND vm.vehicle_ownership2app_elm =
      dbo.rwf_fn_getAppListElmRowId(
          'VEHICLE_OWNER_TYPE',
          'OWNED'
      )
  AND ISNULL(lh.lhs_head2trip, 0) = 0
  AND vm.row_id2trip IS NOT NULL
  AND ISNULL(t.is_final_close, 0) = 0
  AND ISNULL(t.is_terminated, 0) = 0;
      
   if (@lIsNewLhsEntry > 0) begin
      exec lgt_sp_getNewLhsNo 
         @nLoginBranchRowId = @nLoginBranchRowId, @sFinancialYear = @sFinancialYear,
         @sNewLhsNo = @sNewLhsNo output;         
      update tbl_lhs_head set lhs_no = @sNewLhsNo, 
	  lhs_chrg_tmp2charg_tmpl =1 where row_id = @nLhsHeadRowId;
	      update tbl_lhs_head set 
	  lhs_type2app_list_elm=@nLhsTypeRowIdRegular
	  where row_id = @nLhsHeadRowId and ISNULL(lhs_type2app_list_elm,-1) in (-1);

      update TBL_CHALLEN_DOCUMENTS set document_id  = @sNewLhsNo,document_fld  = 268435647   
      where _f_obj_id = 46 and _f_row_id = @nLhsHeadRowId;

   
     declare @vchrrowid_purchase  as int ,@vchrrowid_pay as int   
	  set @vchrrowid_purchase = (select row_id from tbl_vmaster where _f_row_id = @nLhsHeadRowId and _f_obj_id = 46   
		 and vmaster2vouchertype=268435461)  
	  --set @vchrrowid_pay = (select row_id from tbl_vmaster where _f_row_id = @nLhsHeadRowId and _f_obj_id = 46   
	  --  and vmaster2vouchertype=268435457)  
  
	  update tbl_vmaster  set doc_num= @sNewLhsNo , vch_Remarks =substring(vch_Remarks,1,10) + ' ' + @sNewLhsNo       
    + ' ' + substring (vch_Remarks,23,len(vch_Remarks)) where row_id = @vchrrowid_purchase    
    
    update tbl_vmaster  set doc_num= @sNewLhsNo , vch_Remarks =substring(vch_Remarks,1,10) + ' ' + @sNewLhsNo +      
    substring (vch_Remarks,23,len(vch_Remarks)) where row_id in     
    (select row_id from tbl_vmaster where _f_row_id = @nLhsHeadRowId and _f_obj_id = 46     
    and vmaster2vouchertype=268435457)


	  update [TBL_REFERENCE ] set referenceid = @sNewLhsNo where ref_vch_no2voucherdetail in   
	  (select row_id from TBL_VOUCHER_DETAIL vd where voucherdetail2vmaster   
	  in     
    (select row_id from tbl_vmaster where _f_row_id = @nLhsHeadRowId and _f_obj_id = 46     
    and vmaster2vouchertype=268435457))  

	  update [TBL_REFERENCE ] set referenceid = @sNewLhsNo where ref_vch_no2voucherdetail in   
	  (select row_id from TBL_VOUCHER_DETAIL vd where voucherdetail2vmaster   
	  in (   select row_id from tbl_vmaster where _f_row_id = @nLhsHeadRowId and _f_obj_id = 46   
		 and vmaster2vouchertype=268435461))   

	  exec lgt_sp_updateVehicleStatus @sContext = 'LHS', @nGdmRowId = -1, @nLhsRowId = @nLhsHeadRowId;	
	 
	  --exec uSP_LR_Status_fromLHS @nLhsHeadRowId  
	  -- Update lr current branch of lr to gdm to branch if to branch is franchise
		
		declare @FranchiseType int = dbo.rwf_fn_getAppListElmRowId('BRANCH_TYPES','THIRD_PARTY_FRIANCHISE');
		declare @UpdateFranchisebranch int;
		select @UpdateFranchisebranch=ISNULL(def_value,0) from TBL_APP_CONFIG_VAR where var_name='LGT_IS_UPDATE_FRAIANCHISE_BRANCH';
		IF(@UpdateFranchisebranch=1)
		BEGIN
		update e set  e.lr_current_br2site =c.gdm_to_br2branch
		from TBL_LHS_HEAD a 
		join TBL_LHS_DET  b on  b.lhs_det2lhs_head = a.row_id
		join TBL_GDM_HEAD  c on c.row_id  = b.lhs_gdm2gdm_head
		join TBL_GDM_DETAILS  d on d.gdm_det2gdm_head  = c.row_id
		join TBL_LR_HEAD e on e.row_id = d.lr_dispatched2lr_head
		join TBL_BRANCH f on f.row_id = c.gdm_to_br2branch
		where a.row_id =@nLhsHeadRowId and f.branch_type2app_elm = @FranchiseType
		-- If GDM Deleted then revert lr current branch to login branch
		update e set  e.lr_current_br2site = @nLoginBranchRowId
		from 
		 TBL_GDM_HEAD  c 
		join TBL_GDM_DETAILS  d on d.gdm_det2gdm_head  = c.row_id
		join TBL_LR_HEAD e on e.row_id = d.lr_dispatched2lr_head
		join TBL_BRANCH f on f.row_id = c.gdm_to_br2branch
		where  f.branch_type2app_elm = @FranchiseType
		and c.row_id in ( select gdm_row_id from @aGdmRowIds)
		END
   end;      
   
   goto Normal_Exit;

Custom_Error_Exit:
   throw 50001, @sCustomErrMsg, 0;

Normal_Exit:

end;

go