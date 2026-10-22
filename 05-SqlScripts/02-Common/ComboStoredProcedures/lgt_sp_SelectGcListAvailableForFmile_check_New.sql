 --  exec lgt_sp_SelectGcListAvailableForFmile_check_New 200,'%','','','268436333',''  

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectGcListAvailableForFmile_check_New') and type = 'P')
begin
   drop procedure lgt_sp_SelectGcListAvailableForFmile_check_New;
end

go 
CREATE OR ALTER PROCEDURE [dbo].[lgt_sp_SelectGcListAvailableForFmile_check_New]
(
    @nTopRows INT = 200,
    @sUserSearchText VARCHAR(30) = '%',
    @sUmbrellaSearchText VARCHAR(30) = '',
    @sExcludeRowIds VARCHAR(2000) = '',
    @sLoginBranchRowId VARCHAR(15),
    @sCustRowId VARCHAR(15) = ''
)
AS
BEGIN
    SET NOCOUNT ON;

    -- If empty string is passed 
    IF (ISNULL(@sUserSearchText,'') = '')
        SET @sUserSearchText = '%';


    --DECLARE @CANCELLED_Row_ID INT = (
    --    SELECT b.row_id
    --    FROM tbl_app_list_elm b
    --    JOIN tbl_app_list a ON b.list_elm2app_list = a.row_id
    --    WHERE a.list_ref = 'LR_OPS_STATUS'
    --      AND b.elm_ref = 'CANCELLED'
    --);
	 DECLARE @CANCELLED_Row_ID int  = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','CANCELLED');  
	DECLARE @DELIVERED_Row_ID int  = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED');	
	DECLARE @DELIVERY_PLANNED_Row_ID int  = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERY_PLANNED');
	DECLARE  @GODOWNDELIVERY INT= dbo.rwf_fn_getAppListElmRowId('COLLECTION_TYPE','GODOWN_DELIVERY');
	DECLARE @LOCAL_COL_Row_ID int  = dbo.rwf_fn_getAppListElmRowId('COLLECTION_TYPE','LOCAL_COLLECTION');
	print @LOCAL_COL_Row_ID

	
    DECLARE @fromdate DATE = GETDATE()--'2018-04-01';

    DECLARE @lrrowid TABLE (lrrowid INT);

    INSERT INTO @lrrowid
    SELECT TOP 200 lr.row_id
    FROM tbl_lr_head lr WITH (NOLOCK)
    WHERE 1 = 1
        AND lr.lr_id LIKE @sUserSearchText
       
         AND lr.lr_ops_status2app_elm NOT IN (@DELIVERED_Row_ID, @CANCELLED_Row_ID, @DELIVERY_PLANNED_Row_ID)
		 AND lr.lr_coll_typ2coll_typ = @LOCAL_COL_Row_ID
         AND CONVERT(DATE, lr.creation_dt) <= @fromdate

        -- AND lr.lr_to2branch = lr.lr_current_br2site
         AND lr.lr_created_at2branch = @sLoginBranchRowId
		and not exists (select 1 from TBL_FIRSTMILE_DET where fm_det2lr_head=lr.row_id)

    ORDER BY lr.creation_dt DESC;

	
    SELECT 
        a.row_id AS Code,
        a.lr_id AS Text,
        CONVERT(VARCHAR(10), a.creation_dt, 120) AS LrCreatedDate,
        f.cust_name AS LrConsignee,
        a.grand_total AS GCamount,
		a.lr_colled_at2area as CollectionArea_Code,                                
		(select  name from tbl_area with(nolock) where row_id = a.lr_colled_at2area)  as CollectionArea_Text 

		--a.lr_frm2branch AS FromBranch,
		--b.branch_name as FromBranch

    FROM tbl_lr_head a WITH (NOLOCK)
    JOIN tbl_bus_cust f WITH (NOLOCK) ON a.lr_con2bc_cust = f.row_id
	--JOIN TBL_BRANCH b WITH (NOLOCK) ON b.row_id = a.lr_frm2branch
    JOIN @lrrowid lr ON lr.lrrowid = a.row_id;

END
GO
