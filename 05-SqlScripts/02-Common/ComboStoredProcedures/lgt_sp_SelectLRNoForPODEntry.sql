IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = 'lgt_sp_SelectLRNoForPODEntry' AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_SelectLRNoForPODEntry;
END
GO  
-- lgt_sp_SelectLRNoForPODEntry 300,'%','%',''
CREATE PROCEDURE [dbo].[lgt_sp_SelectLRNoForPODEntry]    
(    
   @nTopRows Int , 
   @sUserSearchText VARCHAR(30) = '%', 
   @sUmbrellaSearchText VARCHAR(30) = NULL, 
   @sExcludeRowIds VARCHAR(2000) = NULL  
)    
AS    
BEGIN TRY    

    Declare @DispatchedStatus Int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','Dispatched');
    Declare @LinkToGDMStatus Int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','LINK_TO_GDM');
    Declare @Unloadedtatus Int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','Unloaded');
    Declare @DeliveredStatus Int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','Delivered');
	Declare @BookingStatus Int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','Booking');
    Declare @GCTypeFTL Int = dbo.rwf_fn_getAppListElmRowId('LR_TYPES','FTL');

    select top (@nTopRows)   
        lr.row_id As Code,    
        lr.lr_id As Text,
        lr.creation_dt As CreationDate
    From tbl_lr_head lr    
    Where    
        lr.is_pod_created = 0    

        And 
        (
            (lr.lr_type2app_elm = @GCTypeFTL  
			--And lr.lr_ops_status2app_elm In (@BookingStatus,@DispatchedStatus, @LinkToGDMStatus)
			)
            Or
            (lr.lr_type2app_elm <> @GCTypeFTL  And lr.lr_ops_status2app_elm In (@Unloadedtatus, @DeliveredStatus))
        )
		--AND lr.lr_ops_status2app_elm =@DeliveredStatus
        And (  
            @sExcludeRowIds is null    
            Or lr.row_id not in (  
                select try_cast(value As Int)    
                from STRING_SPLIT(@sExcludeRowIds, ',')  
            )  
        )  

        And (lr.lr_id Like @sUserSearchText + '%' or lr.lr_id is null)  

    Order By lr.lr_id desc 

END TRY    

BEGIN CATCH    
    Declare    
        @ErrMsg NVARCHAR(1000),    
        @ErrSeverity SMALLINT,    
        @ErrState SMALLINT;    

    SELECT    
        @ErrMsg = ERROR_MESSAGE(),    
        @ErrSeverity = ERROR_SEVERITY(),    
        @ErrState = ERROR_STATE();    

    RAISERROR (@ErrMsg, @ErrSeverity, @ErrState) WITH NOWAIT;    

END CATCH;

Go