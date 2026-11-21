
--select next value for seq_lhs_det

 if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_postSaveLhsEntityftl' and type = 'P')
begin
   drop procedure lgt_sp_postSaveLhsEntityftl;
end

go

create procedure [dbo].[lgt_sp_postSaveLhsEntityftl](
   @nLhsHeadRowId int,
   @lIsNewLhsEntry bit,
   @nLoginBranchRowId int,
   @sFinancialYear varchar(4),
   @sAddedGdmRowIds varchar(3000),
   @sDeletedGdmRowIds varchar(3000),
   @sLhsJsonEntity varchar(max)
  ,@sAddedLrRowIds varchar(3000),
   @sDeletedLrRowIds varchar(3000)
)
as
begin
   declare @sCustomErrMsg varchar(500) = '', @sLhsSaveFailedMsg varchar(500) = '';
   declare @sNewLhsNo varchar(20) = '',@sNewGdmId varchar(20)='',@nGdmHeadRowId int=0,
   @nLhsHeadExists int = (select count(*) from tbl_lhs_head where row_id = @nLhsHeadRowId and @nLhsHeadRowId >0);
   declare @nGdmCounts int = 0, @nGdmIndex int = 0, @nGdmBeingProcessRowId int = 0 ,@LhsFinalBranch int =0;
   declare @nLhsTypeRowId int = dbo.rwf_fn_getAppListElmRowId('LHS_TYPE','FTL_LHS')
   declare @Lrhead int,@lrdetail int;
   SELECT @Lrhead= lr_dispatched2lr_head
               FROM TBL_GDM_DETAILS
               WHERE gdm_det2gdm_head = @nGdmHeadRowId
			    SELECT @lrdetail row_id from TBL_LR_DETAILS where lr_details2lr_head=@Lrhead;
   /* For unit testing from SQL window */
   declare @nAddedGdmUpdated int = 0, @nDeletedGdmUpdated int = 0;
   declare @FTlBranchRowId int
   select @FTlBranchRowId=row_id from tbl_branch where branch_name='FTL BRANCH'
  select @nGdmHeadRowId =row_id FROM tbl_gdm_head WHERE gdm2lhs_headftl = @nLhsHeadRowId;
   declare @nLinkToGdmRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DISPATCHED');
      declare @nBookingRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','BOOKING');
	  select @LhsFinalBranch =lhs_final_br2branch from tbl_lhs_head where row_id=@nLhsHeadRowId;
  --   update tbl_lr_head   set lr_ops_status2app_elm = @nLinkToGdmRowId, OPS_STATUS = @nLinkToGdmRowId where row_id = (select lr_dispatched2lr_head from TBL_GDM_DETAILS where gdm_det2gdm_head= @nGdmHeadRowId
	 --and lr_ops_status2app_elm <> @nLinkToGdmRowId
	 UPDATE tbl_lr_head SET lr_ops_status2app_elm = @nLinkToGdmRowId,OPS_STATUS = @nLinkToGdmRowId
       WHERE
           row_id IN (
               SELECT lr_dispatched2lr_head
               FROM TBL_GDM_DETAILS
               WHERE gdm_det2gdm_head = @nGdmHeadRowId
           )
           AND lr_ops_status2app_elm <> @nLinkToGdmRowId;

		   --deleted lr status revert


		 UPDATE tbl_lr_head SET lr_ops_status2app_elm = @nBookingRowId,OPS_STATUS = @nBookingRowId
       WHERE
           row_id IN (
               SELECT Val FROM [dbo].[fn_String_To_Table](@sDeletedLrRowIds, ',', 0)
           )
		   --
   /*  update vehicle no of gdm  from tbl_lhs head   */
   UPDATE gdm
	SET gdm.gdm_vehicle2vehicle = lhs.veh_no2vehicle_master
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

   if(@lIsNewLhsEntry>0)begin

	  -- that block only for ftl start
	  INSERT INTO TBL_LHS_DET(
    row_id,
    linked_dt,
    lhs_det2lhs_head,
    lhs_linking_br2branch,
    lhs_linked_usr2user,
    lhs_gdm2gdm_head,
    gdm_eta,
    --driver_amount,
    new_data
)
VALUES (
    NEXT VALUE FOR seq_lhs_det,
        (select create_dt from TBL_LHS_HEAD where row_id=@nLhsHeadRowId),
    @nLhsHeadRowId,
    NULL,
    (select lhs_create2user from TBL_LHS_HEAD where row_id=@nLhsHeadRowId),
    @nGdmHeadRowId,
    NULL,
  --  NULL,
    NULL
);
select @sAddedGdmRowIds=row_id from TBL_LHS_DET where lhs_det2lhs_head=@nLhsHeadRowId;

	  --that block only for ftl end
  end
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

   --exec lgt_sp_extended_postSaveLhsEntity
   --   @nLhsHeadRowId = @nLhsHeadRowId,
   --   @lIsNewLhsEntry = @lIsNewLhsEntry ,
   --   @nLoginBranchRowId = @nLoginBranchRowId,
   --   @sFinancialYear = @sFinancialYear,
   --   @sLhsJsonEntity = @sLhsJsonEntity;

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
        DECLARE @nVehicleTypeOwn INT =
    dbo.rwf_fn_getAppListElmRowId('VEHICLE_OWNER_TYPE', 'OWNED');



	UPDATE lhs
    SET lhs.lhs_head2trip = NULL
    FROM tbl_lhs_head lhs
    JOIN tbl_vehicle_master vm
    ON vm.row_id = lhs.veh_no2vehicle_master
    WHERE lhs.row_id = @nLhsHeadRowId
    AND vm.vehicle_ownership2app_elm <> @nVehicleTypeOwn;

    UPDATE lhs
    SET lhs.lhs_head2trip = t.row_id
    FROM tbl_lhs_head lhs
    JOIN tbl_vehicle_master vm
    ON vm.row_id = lhs.veh_no2vehicle_master
    JOIN tbl_trip t
    ON t.vehicle_no = vm.row_id
    AND t.is_final_close = 0              -- ? or active status condition
    WHERE lhs.row_id = @nLhsHeadRowId
    AND vm.vehicle_ownership2app_elm = @nVehicleTypeOwn;


   if (@lIsNewLhsEntry > 0) begin
      exec lgt_sp_getNewLhsNo
         @nLoginBranchRowId = @nLoginBranchRowId, @sFinancialYear = @sFinancialYear,
         @sNewLhsNo = @sNewLhsNo output;

		 exec lgt_sp_getNewGdmId @nLoginBranchRowId = @nLoginBranchRowId, @sFinancialYear = @sFinancialYear, @sNewGdmId = @sNewGdmId output;
		update tbl_gdm_head set gdm_id = @sNewGdmId ,gdm_to_br2branch=@LhsFinalBranch,gdm_create2branch=@nLoginBranchRowId ,gdm_from_br2branch=@nLoginBranchRowId  where row_id = @nGdmHeadRowId;
      update tbl_lhs_head set lhs_no = @sNewLhsNo,lhs_final_br2branch=isnull(@FTlBranchRowId,@nLoginBranchRowId), lhs_chrg_tmp2charg_tmpl =1 ,lhs_type2app_list_elm=@nLhsTypeRowId where row_id = @nLhsHeadRowId;

--	  -- that block only for ftl start
--	  INSERT INTO TBL_LHS_DET(
--    row_id,
--    linked_dt,
--    lhs_det2lhs_head,
--    lhs_linking_br2branch,
--    lhs_linked_usr2user,
--    lhs_gdm2gdm_head,
--    gdm_eta,
--    driver_amount,
--    new_data
--)
--VALUES (
--    NEXT VALUE FOR seq_lhs_det,
--        (select create_dt from TBL_LHS_HEAD where row_id=@nLhsHeadRowId),
--    @nLhsHeadRowId,
--    NULL,
--    (select lhs_create2user from TBL_LHS_HEAD where row_id=@nLhsHeadRowId),
--    @nGdmHeadRowId,
--    NULL,
--    NULL,
--    NULL
--);

--	  --that block only for ftl end
      update TBL_CHALLEN_DOCUMENTS set document_id  = @sNewLhsNo,document_fld  = 268435647
      where _f_obj_id = 46 and _f_row_id = @nLhsHeadRowId;


     declare @vchrrowid_purchase  as int ,@vchrrowid_pay as int
	  set @vchrrowid_purchase = (select top 1 row_id from tbl_vmaster where _f_row_id = @nLhsHeadRowId and _f_obj_id = 46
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

   end;
      exec lgt_sp_account_posting_lhs_purchase
      @nLhsHeadRowId = @nLhsHeadRowId,
      @lIsNewLhsEntry = @lIsNewLhsEntry ,
      @nLoginBranchRowId = @nLoginBranchRowId,
      @sFinancialYear = @sFinancialYear,
      @sLhsJsonEntity = @sLhsJsonEntity;
   goto Normal_Exit;

Custom_Error_Exit:
   /* Every message that reaches here was written for the person at the screen,
      so mark it: the API shows a [USER] message as-is and turns anything else
      into a reference code.  See ApiResult.cs.
      The marker goes on in a separate statement because THROW takes only a
      literal or a variable - an expression there is a syntax error. */
   set @sCustomErrMsg = concat('[USER]', @sCustomErrMsg);
   throw 50001, @sCustomErrMsg, 0;

Normal_Exit:

end;

go
