

  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveJobCardEntity') and type = 'P') 
begin
 drop procedure lgt_sp_postSaveJobCardEntity ;
end
go

CREATE  PROCEDURE [dbo].[lgt_sp_postSaveJobCardEntity]
    @nRowId                BIGINT=null,
    @lIsNewEntry           BIT =null,
    @nLoginBranchRowId     BIGINT =null,
    @sFinancialYear        NVARCHAR(50)=null,
    @sAddedRowIds          NVARCHAR(MAX) = '',
    @sDeletedRowIds        NVARCHAR(MAX) = '',
    @sJsonEntity           NVARCHAR(MAX)='',
    @lIsNewEntryAdvance    BIT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
     BEGIN TRAN;
		declare @sNewJobCardId VARCHAR(20) ,@sNewRequisitionId VARCHAR(20),@reqstatus int,@vehicle2vehicle int;
    COMMIT TRAN;
	IF @lIsNewEntry = 1
        BEGIN
	-- exec lgt_sp_getNewJobCardId @nLoginBranchRowId = @nLoginBranchRowId, @sFinancialYear = @sFinancialYear, @sNewJobCardId=@sNewJobCardId output;				
	   
DECLARE @GeneratedSeriesNumber VARCHAR(30);
-- Call series number generator
EXEC lgt_sp_generate_doc_SeriesNumber
    -- @nBusDept, 
	@nLoginBranchRowId,
	@ComponentName = 'JOBCARD',
     @GeneratedSeriesNumber=@sNewJobCardId OUTPUT;

PRINT 'Generated Number: ' + ISNULL(@sNewJobCardId, 'NULL');

-- Assign series number to LR id

	   update TBL_JOBCARD_HEAD set job_no=@sNewJobCardId where row_id=@nRowId

	IF EXISTS
(
    SELECT 1
    FROM TBL_REQUISITION_DETAILS rd
    INNER JOIN TBL_REQUISITION_HEAD rh
        ON rh.row_id = rd.req_det2req_head
    WHERE rh.jobcard2head = @nRowId
)
BEGIN
		-- Call series number generator
EXEC lgt_sp_generate_doc_SeriesNumber
    -- @nBusDept, 
	@nLoginBranchRowId,
	@ComponentName = 'REQUISITION',
     @GeneratedSeriesNumber=@sNewRequisitionId OUTPUT;

PRINT 'Generated Number: ' + ISNULL(@sNewRequisitionId, 'NULL');
		--exec lgt_sp_getNewRequisitionId @nLoginBranchRowId = @nLoginBranchRowId, @sFinancialYear = @sFinancialYear, @sNewRequisitionId=@sNewRequisitionId output;				
	   -- SET @sNewRequisitionId = @GeneratedSeriesNumber;

	   select top 1 @vehicle2vehicle=vehicle2vehicle from TBL_JOBCARD_HEAD where row_id=@nRowId
		select top 1 @reqstatus=row_id from TBL_APP_LIST_ELM where name='Requested' and elm_ref='REQUESTED' and list_elm2app_list=(SELECT top 1  row_id FROM TBL_APP_LIST WHERE list_ref = 'REQUISION_STATUS')
		update TBL_REQUISITION_HEAD set req_no=@sNewRequisitionId,req_status2app_list_elm=@reqstatus,requisition_date=GETDATE(),vehicle2vehicle=@vehicle2vehicle where jobcard2head=@nRowId
		
		UPDATE rd SET rd.req_det2jobcard_head = @nRowId
       FROM tbl_requisition_details rd
       INNER JOIN TBL_REQUISITION_HEAD rh ON rd.req_det2req_head = rh.row_id
       WHERE rh.jobcard2head = @nRowId;
		
	END	
	
     --   SELECT @nRowId AS Result, 'JobCard saved successfully.' AS StatusMsg;
		END

    -- Edit Mode Requisition Number Generation
IF @lIsNewEntry = 0
BEGIN

    IF EXISTS
    (SELECT 1
        FROM TBL_REQUISITION_HEAD rh
        INNER JOIN TBL_REQUISITION_DETAILS rd
            ON rh.row_id = rd.req_det2req_head
        WHERE rh.jobcard2head = @nRowId
          AND ISNULL(rh.req_no,'') = ''
    )
    BEGIN

        EXEC lgt_sp_generate_doc_SeriesNumber
             @nLoginBranchRowId,
             @ComponentName = 'REQUISITION',
             @GeneratedSeriesNumber = @sNewRequisitionId OUTPUT;

      select top 1 @reqstatus=row_id from TBL_APP_LIST_ELM where name='Requested' and elm_ref='REQUESTED' and list_elm2app_list=(SELECT top 1  row_id FROM TBL_APP_LIST WHERE list_ref = 'REQUISION_STATUS')
        UPDATE TBL_REQUISITION_HEAD
        SET req_no = @sNewRequisitionId, req_status2app_list_elm = @reqstatus
        WHERE jobcard2head = @nRowId
          AND ISNULL(req_no,'')='';

    END
END

		 -- 🔥 VEHICLE STATUS UPDATE (FOR BOTH INSERT & UPDATE)

    DECLARE @jc_status INT = dbo.rwf_fn_getAppListElmRowId('JOBCARD_OPSSTATUS','COMPLETE');
    DECLARE @vehicle_status INT = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS','UNDER_MAINTENANCE');
    DECLARE @ReadyForLoadingvehicle_status INT = dbo.rwf_fn_getAppListElmRowId('VEHICLE_STATUS','ReadyForLoading');

    UPDATE vm
    SET veh_status2app_list_elm =
        CASE 
            WHEN jc.ops_status2app_elm = @jc_status 
                THEN @ReadyForLoadingvehicle_status
            ELSE @vehicle_status
        END
    FROM TBL_VEHICLE_MASTER vm
    INNER JOIN TBL_JOBCARD_HEAD jc 
        ON jc.vehicle2vehicle = vm.row_id
    WHERE jc.row_id = @nRowId;

	SELECT @nRowId AS Result, 'JobCard saved successfully.' AS StatusMsg;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;

        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        SELECT -1 AS Result, @ErrMsg AS ErrorMsg;
    END CATCH
END;
GO