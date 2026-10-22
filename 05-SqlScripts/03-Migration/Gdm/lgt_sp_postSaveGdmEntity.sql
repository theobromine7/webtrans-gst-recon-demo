/* 
   Date          : 20-10-2023, 31-10-2023, 28-11-2023
   SP Name       : lgt_sp_postSaveGdmEntity
   Description   : This SP will change LR status for added and deleted GC nos from GDM.  Commit is part of GDM save commit.
   Special Note  : As this SP gets called from another core GDM try and catch .. DB transaction no begin..commit ..try catch
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_postSaveGdmEntity' and type = 'P')
begin
   drop procedure lgt_sp_postSaveGdmEntity;
end

go

create procedure lgt_sp_postSaveGdmEntity(
   @nGdmHeadRowId int,
   @lIsNewGdmEntry bit,   
   @nLoginBranchRowId int,  
	@sFinancialYear varchar(4),   
   @sAddedGcRowIds varchar(max),  
   @sDeletedGcRowIds varchar(max),  
   @nLhsHeadRowId int,
	@lIsAdminUser bit,
	@nLoginUser int=0
)   
as
begin 
   declare @sCustomErrMsg varchar(500) = '', @sGdmSaveFailedMsg varchar(500) = '';
   declare @nGdmHeadExists int = (select count(*) from tbl_gdm_head where row_id = @nGdmHeadRowId);  
   declare @nGcCounts int = 0, @nGcIndex int = 0, @nDeletedGcStatusRowId int = 0, @nGcBeingProcessRowId int = 0;  
   declare @nGcCurrentBranchRowId int = 0, @nGcCreatedBranchRowId int = 0, @sNewGdmId varchar(20) = '';
   declare @nNewLhsDetRowId int = 0;
   
   /* Multi tab sceanrio 6 GDM and be edited even if link to lhs or any later stages */
	declare @nGdmStatusRowId int = (select gdm_status2app_elm from tbl_gdm_head where row_id = @nGdmHeadRowId);
	
	/* Get all possible statuses for LR and GDM to be changed/used for add and delete from GDM */  
	declare @nGdmLoadingRowId int = dbo.rwf_fn_getAppListElmRowId('GDM_OPS_STATUS','LOADING');	
	declare @nLinkToGdmRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','LINK_TO_GDM');
	declare @nBookingRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','BOOKING');
   declare @nCrossingRowId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CROSSING');
   
   declare @nGdmLinktoLhsRowId int = dbo.rwf_fn_getAppListElmRowId('GDM_OPS_STATUS','LINK_TO_LHS');

      declare @nGdmRegularRowId int = dbo.rwf_fn_getAppListElmRowId('GDM_TYPE','REGULAR_GDM');
	  declare @gdmStatus int=0 ;
	  select @gdmStatus= ISNULL(gdm_status2app_elm,0) from TBL_GDM_HEAD where row_id=@nGdmHeadRowId
	  if(@gdmStatus=@nGdmLinktoLhsRowId)
	  begin
	   THROW 50001,
        'GDM Entry already LINK TO LHS. Please Refresh.',
    1;
	  end
   -- update tbl_loadingsheet head from gdm start
   DECLARE @IsClosedLSH INT = 0;

SELECT 
    @IsClosedLSH = ISNULL(def_value, 0)
FROM TBL_APP_CONFIG_VAR 
WHERE var_name = 'LGT_IS_LS_ENABLE';

IF (@IsClosedLSH = 1)
BEGIN
 --   UPDATE LSH
 --   SET LSH.is_gdm_create = 1
 --   FROM TBL_LOADINGSHEET_HEAD LSH
 --   INNER JOIN TBL_LOADINGSHEET_DETAILS LSD
 --       ON LSD.ls_detail2_ls_head = LSH.row_id
 --   INNER JOIN TBL_GDM_DETAILS GDM
 --       ON GDM.lr_dispatched2lr_head = LSD.ls_detail2lr_head
 --   WHERE GDM.gdm_det2gdm_head = @nGdmHeadRowId
	--and LSD.is_exclude=1 ;
	UPDATE LSH
SET is_gdm_create = 1,row_id2gdm_head=@nGdmHeadRowId
FROM TBL_LOADINGSHEET_HEAD LSH
WHERE EXISTS
(
    SELECT 1
    FROM TBL_LOADINGSHEET_DETAILS LSD
    INNER JOIN TBL_GDM_DETAILS GDM
        ON GDM.lr_dispatched2lr_head = LSD.ls_detail2lr_head
    WHERE LSD.ls_detail2_ls_head = LSH.row_id
      AND LSD.is_exclude = 1
      AND GDM.gdm_det2gdm_head = @nGdmHeadRowId
);
--select * from TBL_GDM_HEAD
DECLARE @LoadingSheetLrCount INT,
        @GdmLrCount INT;

SELECT @LoadingSheetLrCount = COUNT(*)
FROM TBL_LOADINGSHEET_DETAILS LSD
INNER JOIN TBL_LOADINGSHEET_HEAD LSH
    ON LSH.row_id = LSD.ls_detail2_ls_head
	--inner join TBL_GDM_DETAILS gd on gd.lr_dispatched2lr_head=LSD.ls_detail2lr_head and gd.gdm_det2gdm_head=@nGdmHeadRowId
WHERE LSH.row_id2gdm_head = @nGdmHeadRowId
  AND LSD.is_exclude = 1;

SELECT @GdmLrCount = COUNT(*)
FROM TBL_GDM_DETAILS
WHERE gdm_det2gdm_head = @nGdmHeadRowId;

IF (@LoadingSheetLrCount <> @GdmLrCount)
BEGIN
    THROW 50001,
          'Loading Sheet entries were modified by another user. Please refresh and try again.',
          1;
END;
END

   -- update tbl_loadingsheet head from gdm end

   /* For unit testing from SQL window */  
   declare @nAddedGcUpdated int = 0, @nDeletedGcUpdated int = 0;   
   set @nGdmStatusRowId = isnull(@nGdmStatusRowId,-2);
   
   declare @aGcRowIds table (  
      gc_row_id int primary key,  
      gc_index int  
   );      
   
   if (@nGdmHeadExists < 1) begin
      set @sCustomErrMsg = replace('Gdm entity with row id ''{0}'' does not exists','{0}',cast(@nGdmHeadRowId as varchar));
      goto Custom_Error_Exit;
   end;   

   --if (@nGdmStatusRowId <> @nGdmLoadingRowId) begin
   --   set @sCustomErrMsg = 'Inconsistent Gdm status, entry cannot be edited/saved as it is not in Loading status';
   --   goto Custom_Error_Exit;
   --end;  
   

  
 ------------------------------- ADDED GC START----------------------------------------------------------------------  
  
   /* Process added GC nos for status update to link to gdm */
   insert into @aGcRowIds (gc_index,gc_row_id)
   select row_number() over(order by val asc) as row_num, val 
   from dbo.fn_String_To_Table(@sAddedGcRowIds,',',1);
   
   set @nGcCounts = @@rowcount;
   set @nGcIndex = 1;
   declare @nLr_row_id int;
   while (@nGcIndex <= @nGcCounts) begin
		select @nLr_row_id=gc_row_id from @aGcRowIds where gc_index = @nGcIndex

		if (@lIsAdminUser > 0)                -- Pradeep 14-04-2025 tactical solution fix for 
			set @sGdmSaveFailedMsg = '';       -- re-dispatch GC via different GDM from Same branch
		else 
			select @sGdmSaveFailedMsg = 
				concat('Gdm save failed, cannot add GC entry ''', coreqry.lr_id, ''' also getting dispatched via Gdm Id ''', coreqry.gdm_id, ''' created by logged in branch')   	  
			from (
			select distinct top 1 
				a.lr_id, c.gdm_id
			from tbl_lr_head a, tbl_gdm_details b, tbl_gdm_head c
			where b.lr_dispatched2lr_head = a.row_id
			and   b.gdm_det2gdm_head = c.row_id
			and   b.lr_dispatched2lr_head = a.row_id 	   
			and   c.gdm_from_br2branch = @nLoginBranchRowId
			and   c.row_id <> @nGdmHeadRowId
			and   a.row_id = @nLr_row_id
			) coreqry;
		
		set @sGdmSaveFailedMsg = isnull(@sGdmSaveFailedMsg,'');
		if (len(@sGdmSaveFailedMsg) > 0) break; 
		
      update tbl_lr_head   set lr_ops_status2app_elm = @nLinkToGdmRowId, OPS_STATUS = @nLinkToGdmRowId where row_id = @nLr_row_id  and lr_ops_status2app_elm <> @nLinkToGdmRowId;

	  print  'LR Row Id' + cast( @nLr_row_id as varchar)
	
	exec lgt_sp_upsert_lr_tracking @nLr_row_id,@nLinkToGdmRowId,@nGdmHeadRowId,'GDM',@nLoginBranchRowId,@nLoginUser
      
      
      set @nAddedGcUpdated = @nAddedGcUpdated + @@rowcount;      
      set @nGcIndex = @nGcIndex + 1;
   end;
   
   /* Ig Via multi tab user add same GC added to other GDM or two differ user already added GC to other GDM */
	if (len(@sGdmSaveFailedMsg) > 0) begin
		set @sCustomErrMsg = @sGdmSaveFailedMsg;
		goto Custom_Error_Exit;
	end;

 ------------------------------- ADDED GC END----------------------------------------------------------------------  

 ------------------------------- DELETED GC START----------------------------------------------------------------------  
   /* empty temp table for getting deleted row ids */
   delete from @aGcRowIds;
   
   /* Process deleted GC nos for status reset to booking or crossing */
   insert into @aGcRowIds (gc_index,gc_row_id)
   select row_number() over(order by val asc) as row_num, val 
   from dbo.fn_String_To_Table(@sDeletedGcRowIds,',',1);
   
   set @nGcCounts = @@rowcount;
   set @nGcIndex = 1;

   
   while (@nGcIndex <= @nGcCounts) begin
      set @nGcBeingProcessRowId = (select gc_row_id from @aGcRowIds where gc_index = @nGcIndex);
      select @nGcCurrentBranchRowId = lr_current_br2site, @nGcCreatedBranchRowId = lr_created_at2branch from tbl_lr_head where row_id = @nGcBeingProcessRowId;
      
      set @nDeletedGcStatusRowId = (
         select case 
            when (@nGcCurrentBranchRowId = @nGcCreatedBranchRowId) then @nBookingRowId
            else @nCrossingRowId
         end);
         
      update tbl_lr_head   set lr_ops_status2app_elm = @nDeletedGcStatusRowId  where row_id = @nGcBeingProcessRowId;

	 exec lgt_sp_upsert_lr_tracking @nGcBeingProcessRowId,@nDeletedGcStatusRowId,@nGdmHeadRowId,'GDM',@nLoginBranchRowId,@nLoginUser, 1

      set @nDeletedGcUpdated = @nDeletedGcUpdated + @@rowcount;
      set @nGcIndex = @nGcIndex + 1;
   end;
 ---------------------------------DELETED GC END--------------------------------------------------------------------  
 ---------------------------------LHS Linked START-------------------------------------------------------------------  
declare @nDispatched int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DISPATCHED');
   if ( (@nLhsHeadRowId > 0) --and (@lIsNewGdmEntry > 0)
   ) 
   begin
		if not exists (select 1 from tbl_lhs_head where row_id = @nLhsHeadRowId) begin
			set @sCustomErrMsg = replace('Lhs entity with row id ''{0}'' does not exists','{0}',cast(@nLhsHeadRowId as varchar));	
			goto Custom_Error_Exit;   
		end;   
		
		set @nNewLhsDetRowId = next value for seq_lhs_det;				
		insert into tbl_lhs_det
			(row_id, linked_dt, lhs_det2lhs_head, lhs_linking_br2branch, lhs_linked_usr2user, lhs_gdm2gdm_head, gdm_eta)
		select 
			@nNewLhsDetRowId, getdate(), @nLhsHeadRowId, @nLoginBranchRowId, gdm_create2user, @nGdmHeadRowId, reporting_date
		from tbl_gdm_head  where row_id = @nGdmHeadRowId;
		
		update tbl_lhs_head 
		set lhs_weight = (
			select sum(gdm_head.gdm_weight)
			from tbl_lhs_det lhs_det, tbl_gdm_head gdm_head
			where lhs_det.lhs_gdm2gdm_head = gdm_head.row_id
			and   lhs_det.lhs_det2lhs_head = @nLhsHeadRowId
			group by lhs_det.lhs_det2lhs_head
		)
		where row_id = @nLhsHeadRowId;
		
		update tbl_gdm_head set gdm_status2app_elm = @nGdmLinktoLhsRowId where row_id = @nGdmHeadRowId;

		

	end;
 ---------------------------------LHS Linked START-------------------------------------------------------------------  
	
	if (@lIsNewGdmEntry > 0) begin
		exec lgt_sp_getNewGdmId @nLoginBranchRowId = @nLoginBranchRowId, @sFinancialYear = @sFinancialYear, @sNewGdmId = @sNewGdmId output;
		update tbl_gdm_head set gdm_id = @sNewGdmId where row_id = @nGdmHeadRowId;
		exec lgt_sp_updateVehicleStatus @sContext = 'GDM', @nGdmRowId = @nGdmHeadRowId, @nLhsRowId = -1;
		declare  @gdmtype int=0;
		select @gdmtype=ISNULL(load_type2app_list_elm,0) from TBL_GDM_HEAD where row_id=@nGdmHeadRowId
		if(@gdmtype=0)
		begin
		update TBL_GDM_HEAD set load_type2app_list_elm=@nGdmRegularRowId where row_id=@nGdmHeadRowId
		end
	end;		
   
   goto Normal_Exit;

   --print 'Updated GC counts - Added, Updated = ' + cast(@nAddedGcUpdated as varchar) + ' , ' + cast(@nDeletedGcUpdated as varchar);

Custom_Error_Exit:
   throw 50001, @sCustomErrMsg, 0;

Normal_Exit:

end;

go

--exec lgt_sp_postSaveGdmEntity @nGdmHeadRowId=90,@nLoginBranchRowId=90,@sAddedGcRowIds='268435462,268435463,268435465',@sDeletedGcRowIds='268435468,268435469,268435470';
--go

