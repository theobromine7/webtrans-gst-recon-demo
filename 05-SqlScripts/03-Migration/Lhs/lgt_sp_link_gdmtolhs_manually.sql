
 if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_link_gdmtolhs_manually') and type = 'P')
	drop procedure lgt_sp_link_gdmtolhs_manually;
go
-- EXEC lgt_sp_link_gdmtolhs_manually @GdmID='',@LinkLhsNo=''
CREATE PROCEDURE lgt_sp_link_gdmtolhs_manually
(
    @GdmID VARCHAR(MAX),
    @LinkLhsNo VARCHAR(MAX)
 -- ,  @LoginUser INT
)
AS
BEGIN

    DECLARE @LinksToLhs INT = dbo.rwf_fn_getAppListElmRowId('GDM_OPS_STATUS','LINK_TO_LHS');

    DECLARE 
        @lhsrowid INT,
        @gdmrowid INT,
        @IsReadyToinsert INT = 0,
        @lhsveh INT,
        @gdmveh INT,
        @lhsbr INT,
        @gdmbr INT
		,@isstatusavailable int
		,@createduser int;

    
    SELECT 
        @lhsrowid = row_id,
        @lhsveh = veh_no2vehicle_master,
        @lhsbr = lhs_final_br2branch
		,@isstatusavailable=lhs_status2app_elm
    FROM tbl_lhs_head 
    WHERE lhs_no = @LinkLhsNo;

    
    SELECT 
        @gdmrowid = row_id,
        @gdmveh = gdm_vehicle2vehicle,
        @gdmbr = gdm_to_br2branch
		,@createduser=gdm_create2user
    FROM TBL_GDM_HEAD 
    WHERE gdm_id = @GdmID;

 
    IF (@gdmveh = @lhsveh and (@isstatusavailable <>268435500))
    BEGIN
	
        SET @IsReadyToinsert = 1;
    END
    ELSE
    BEGIN
        SET @IsReadyToinsert = 0;
    END

    
    IF (@IsReadyToinsert = 1)
    BEGIN
        DECLARE @detrowid INT;
        SELECT @detrowid = NEXT VALUE FOR seq_lhs_det;

        IF NOT EXISTS (
            SELECT 1 
            FROM TBL_LHS_DET 
            WHERE lhs_gdm2gdm_head = @gdmrowid
        )
        BEGIN
            INSERT INTO TBL_LHS_DET
            
            VALUES
            (
                @detrowid,
                GETDATE(),
                @lhsrowid,
                NULL,
                @createduser,
                @gdmrowid,
                NULL,
                null,null
            );

           
            UPDATE TBL_GDM_HEAD 
            SET gdm_status2app_elm = @LinksToLhs 
            WHERE row_id = @gdmrowid;
        END
    END

END