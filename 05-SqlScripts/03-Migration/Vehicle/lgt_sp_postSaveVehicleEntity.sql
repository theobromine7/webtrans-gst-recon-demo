IF EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE LOWER(name) = LOWER('lgt_sp_postSaveVehicleEntity')
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_postSaveVehicleEntity;
END

GO

CREATE PROCEDURE [dbo].[lgt_sp_postSaveVehicleEntity]  
(  
    @nRowId INT,  
    @lIsNewEntry BIT,  
    @nLoginBranchRowId INT,  
    @sFinancialYear VARCHAR(4),  
    @sAddedRowIds VARCHAR(3000),  
    @sDeletedRowIds VARCHAR(3000),  
    @sJsonEntity VARCHAR(MAX),  
    @lIsNewEntryAdvance BIT  
)  
AS  
BEGIN  
  
    DECLARE @TripRowId INT;  
    DECLARE @GeneratedTripNo VARCHAR(30);  
  
    DECLARE @OwnedVehicleType INT;  
    DECLARE @CurrentTripId INT;  
  
    /*============================================================  
      VEHICLE OWNERSHIP TYPE  
    ============================================================*/  
    SELECT TOP 1  
        @OwnedVehicleType = row_id  
    FROM TBL_APP_LIST_ELM  
    WHERE elm_ref = 'OWNED';  
  
  
    /*============================================================  
      EXISTING LOGIC  
    ============================================================*/  
    SELECT  
        rto_no AS veh_id  
    FROM tbl_vehicle_master  
    WHERE row_id = @nRowId;  
  
  
    /*============================================================  
      CREATE TRIP FOR NEW OWNED VEHICLE  
    ============================================================*/  
    IF @lIsNewEntry = 1  
    BEGIN  
  
        SELECT  
            @CurrentTripId = row_id2trip  
        FROM tbl_vehicle_master  
        WHERE row_id = @nRowId;  
  
  
        IF @CurrentTripId IS NULL  
           AND EXISTS  
           (  
               SELECT 1  
               FROM tbl_vehicle_master  
               WHERE row_id = @nRowId  
                 AND vehicle_ownership2app_elm = @OwnedVehicleType  
           )  
        BEGIN  
  
            -- Generate Trip RowId  
            SET @TripRowId = NEXT VALUE FOR dbo.seq_trip;  
  
  
            -- Generate Trip Number  
            EXEC dbo.lgt_sp_generate_doc_SeriesNumber  
                @DepartmentRowId = NULL,  
                @BranchRowId = @nLoginBranchRowId,  
                @State = NULL,  
                @TripCategory = NULL,  
                @ComponentName = 'TRIPCLOSING',  
                @GeneratedSeriesNumber = @GeneratedTripNo OUTPUT;  
  
  
            -- Insert Trip  
            INSERT INTO dbo.tbl_trip  
            (  
                row_id,  
                vehicle_no,  
                trip_id,  
                is_final_close,  
                is_terminated,  
                createDate  
            )  
            VALUES  
            (  
                @TripRowId,  
                CAST(@nRowId AS NVARCHAR(50)),  
                @GeneratedTripNo,  
                0,  
                0,  
                GETDATE()  
            );  
  
  
            -- Update Vehicle  
            UPDATE dbo.tbl_vehicle_master  
            SET row_id2trip = @TripRowId  
            WHERE row_id = @nRowId;  
  
        END  
  
    END  
  
  
    /*============================================================
    CREATE / LINK LEDGER FOR VEHICLE
============================================================*/

DECLARE @groupnamainrowid INT;
DECLARE @ledgerRowid INT;
DECLARE @RtoNo VARCHAR(200);
DECLARE @vehLedger INT;
DECLARE @StatusRowId INT;

-- Get Sundry Creditors Main Group
SELECT TOP 1
    @groupnamainrowid = row_id
FROM TBL_MAINGROUP
WHERE groupname LIKE '%Sundry Creditors%';

-- Get ACTIVE status
SET @StatusRowId =
    dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS', 'ACTIVE');

-- Get vehicle RTO and existing ledger
SELECT
    @RtoNo = rto_no,
    @vehLedger = ISNULL(veh2ledger, 0)
FROM tbl_vehicle_master
WHERE row_id = @nRowId;

-- Create / link ledger only when vehicle does not already have one
IF ISNULL(@vehLedger, 0) = 0
BEGIN

    -- Check whether ledger already exists for the same RTO name
    SELECT TOP 1
        @ledgerRowid = row_id
    FROM TBL_LEDGERS
    WHERE sub_name = @RtoNo;

    -- If ledger does not exist, create a new ledger
    IF ISNULL(@ledgerRowid, 0) = 0
    BEGIN

        SET @ledgerRowid = NEXT VALUE FOR seq_TBL_LEDGERS;

        INSERT INTO TBL_LEDGERS
        (
            row_id,
            sub_name,
            ledgers2maingroup,
            obj_status2app_elm
        )
        VALUES
        (
            @ledgerRowid,
            @RtoNo,
            @groupnamainrowid,
            @StatusRowId
        );

    END

    -- Link existing or newly created ledger with vehicle
    UPDATE tbl_vehicle_master
    SET veh2ledger = @ledgerRowid
    WHERE row_id = @nRowId;

END
  
  DECLARE @OwnedVehicleType1 INT =
    dbo.rwf_fn_getAppListElmRowId(
        'VEHICLE_OWNER_TYPE',
        'OWNED'
    );

-- Restore the active trip pointer if a vehicle edit cleared it.
UPDATE vm
SET vm.row_id2trip = OpenTrip.row_id
FROM dbo.TBL_VEHICLE_MASTER vm
CROSS APPLY
(
    SELECT TOP (1)
        t.row_id
    FROM dbo.tbl_trip t
    WHERE TRY_CONVERT(INT, t.vehicle_no) = vm.row_id
      AND ISNULL(t.is_final_close, 0) = 0
      AND ISNULL(t.is_terminated, 0) = 0
    ORDER BY t.createDate DESC, t.row_id DESC
) OpenTrip
WHERE vm.row_id = @nRowId
  AND vm.vehicle_ownership2app_elm = @OwnedVehicleType1
  AND vm.row_id2trip IS NULL;
    GOTO Normal_Exit;  
  
  
Custom_Error_Exit:  
  
Normal_Exit:  
  
END;
Go