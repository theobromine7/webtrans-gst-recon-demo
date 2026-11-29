/* [A3-PROD] lgt_sp_CRUD_OPERATION_CANCEL_DELETE - CN cancel/delete SP, scripted from A3 UAT 2026-11-26.
   Package gap fix: on UAT but not in 05. Run after 05. Idempotent. sqlcmd -I. */
set quoted_identifier on;
set ansi_nulls on;
go
if object_id('dbo.lgt_sp_CRUD_OPERATION_CANCEL_DELETE') is not null drop procedure dbo.[lgt_sp_CRUD_OPERATION_CANCEL_DELETE];
go
CREATE   PROCEDURE lgt_sp_CRUD_OPERATION_CANCEL_DELETE
 @sOpr varchar(100),
 @sDoc int = null,
 @sLoginUser int= null  ,
 @sRemark varchar(max)= null
AS
BEGIN

 SET NOCOUNT ON;
 SET DATEFORMAT dmy;
BEGIN TRANSACTION
BEGIN TRY

 IF(@sOpr in ('CANCEL_LHS','CANCEL_LHS_FREE_LR','DELETE_LAR_ENTRY'))
 BEGIN
   select 0 status, 'This operation is not available for this database (legacy LHS/LAR model)' ReturnMSg;
 END

   IF(@sOpr='INITIATE_LHS')
   BEGIN
     update t
            set   t.lhs_status2app_elm= (select row_id from TBL_APP_LIST_ELM where list_elm2app_list=268435466 and elm_ref='INITIATED')
          FROM TBL_LHS_HEAD  T   where t.row_id = @sDoc
      SELECT 'LHS Initiated successfully...' ReturnMSg;
   END

   if(@sOpr='CANCELINDENT')
   begin
  -- no indent module on some legacy client DBs (e.g. SWAYAMBHU)
  if object_id('TBL_INDENT_HEAD') is null
    select 0 status, 'Indent is not available for this database' ReturnMSg;
  else
  update Indh set Indh.lr_ops_status2app_elm = (select row_id from TBL_APP_LIST_ELM where elm_ref in ('CANCELLED')) , indh.Cancel_Remark = @sRemark
  from TBL_INDENT_HEAD Indh
  where Indh.row_id = @sDoc;
   end

    if(@sOpr='CANCELCN')
   begin
  -- Only a CN still in BOOKING can be cancelled; the caller gets status 0 + a reason otherwise.
  UPDATE lrh
  SET lrh.lr_ops_status2app_elm = (SELECT row_id FROM TBL_APP_LIST_ELM WHERE list_elm2app_list=268435461 and elm_ref = 'CANCELLED'), lrh.Cancel_Remark = @sRemark
  FROM TBL_LR_HEAD lrh
  WHERE lrh.row_id = @sDoc
  and lrh.lr_ops_status2app_elm = (select row_id from TBL_APP_LIST_ELM where list_elm2app_list=268435461 and elm_ref in ('BOOKING'));

  if @@ROWCOUNT = 1
    select 1 status, 'CN cancelled successfully' ReturnMSg;
  else
    select 0 status, 'Only a CN in Booking status can be cancelled' ReturnMSg;
   end

 END TRY
 BEGIN CATCH
 PRINT ERROR_MESSAGE();
 rollback transaction ;
 DECLARE @ErrorMessage NVARCHAR(4000),@ErrorSeverity INT, @ErrorState INT, @Errornumber1 INT,@ErrorSP varchar(50),@Errorline int,@loguserid nvarchar(120);

 SELECT @ErrorMessage = ERROR_MESSAGE(),@ErrorSeverity = ERROR_SEVERITY(),@ErrorState = ERROR_STATE(),@Errornumber1 =  ERROR_NUMBER() ,@ErrorSP=ERROR_PROCEDURE(),@Errorline=ERROR_LINE(),@loguserid=11;
 INSERT INTO TBL_ErrorMessage  select @Errornumber1,@ErrorSeverity,@ErrorState,@ErrorSP,@ErrorMessage,@Errorline,GETDATE(),@loguserid,'',121,'GDMLHS','GDMLHS';
 SELECT @ErrorMessage ReturnMSg;
END CATCH
IF @@TRANCOUNT > 0
COMMIT TRANSACTION;
END
