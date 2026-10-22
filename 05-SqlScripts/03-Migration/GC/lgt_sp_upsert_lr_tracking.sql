if exists (select 1 from sys.procedures where name ='lgt_sp_upsert_lr_tracking') begin
	drop proc lgt_sp_upsert_lr_tracking
end
go
-- lgt_sp_upsert_lr_tracking 813713410,268435473,813713409,'LR',268436239,268435865, 1
CREATE PROCEDURE lgt_sp_upsert_lr_tracking
    @nLrRowId INT,
    @nStatusRowId INT,
	@nDocRowId INT,
    @sDocType VARCHAR(100),
    @nLoginBranch int,
    @UserId varchar(50),
	@nDelete int=0
AS
BEGIN
    SET NOCOUNT ON;
	declare @status VARCHAR(50),  @_f_obj_id INT=0;
	set @_f_obj_id = case when @sDocType='LR' then 20 when @sDocType='GDM' then 42 
						  when @sDocType='LHS' then 46 when @sDocType='LAR' then 119 
						  when @sDocType='DRS' then 269 when @sDocType='SETTLEMENT' then 1003  when @sDocType='CS' then 1001
						  when @sDocType='ST' then 208

						  end
	select @status=name from TBL_APP_LIST_ELM where row_id = @nStatusRowId

	if @nDelete > 0 begin
		Delete FROM tbl_lr_tracking WHERE _f_row_id = @nDocRowId AND _f_obj_id = @_f_obj_id and lr_id2lr_head=@nLrRowId
		return;
	end
    IF EXISTS ( SELECT 1 FROM tbl_lr_tracking WHERE _f_row_id = @nDocRowId AND _f_obj_id = @_f_obj_id and lr_id2lr_head=@nLrRowId  )
    BEGIN
        -- Update existing record
        UPDATE tbl_lr_tracking
        SET
            lr_id2lr_head = @nLrRowId,
            status2app_elm = @nStatusRowId,
            status = @status,
            doc_type = @sDocType,
            branch2branch = @nLoginBranch,
            updateDate = GETDATE(),
            updateBy = @UserId
        WHERE
            _f_row_id = @nDocRowId AND _f_obj_id = @_f_obj_id and lr_id2lr_head=@nLrRowId;
    END
    ELSE
    BEGIN
        -- Insert new record
        INSERT INTO tbl_lr_tracking (
            lr_id2lr_head,
            status2app_elm,
            status,
            _f_row_id,
            _f_obj_id,
            doc_type,
            branch2branch,
            createDate,
            createBy
        )
        VALUES (
            @nLrRowId,
            @nStatusRowId,
            @status,
            @nDocRowId,
            @_f_obj_id,
            @sDocType,
            @nLoginBranch,
            GETDATE(),
            @UserId
        );
    END
END;


/*
20	lr_head
42	gdm_head
46	lhs_head
119	lar_head
269	temposheet_head
1003	Settlement_Head
1001	CHALLEN_HEAD_SALES

declare @nBooking int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','BOOKING');select @nBooking
declare @nLinkToGdm int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','LINK_TO_GDM');
declare @nDispatched int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DISPATCHED');
declare @nUnloaded int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','UNLOADED');

declare @nCrossing int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CROSSING'); 
declare @nDeliveryPlanned int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERY_PLANNED');
declare @nReturned int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','RETURNED');
declare @nDelivered int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED');
declare @nCancelled int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CANCELLED');
select lr_id, lr_ops_status2app_elm from tbl_lr_head where row_id = 813711507
select * from tbl_lr_tracking where lr_id2lr_head=813711507 
*/


