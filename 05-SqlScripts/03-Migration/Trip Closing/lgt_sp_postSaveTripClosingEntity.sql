
if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_postSaveTripClosingEntity') and type = 'P')
	drop procedure lgt_sp_postSaveTripClosingEntity;	
	
go	




  
  
  
  
create PROCEDURE [dbo].[lgt_sp_postSaveTripClosingEntity]            
(            
    @TripId INT = NULL,            
    @nRowId INT = NULL,            
    @lIsNewEntry BIT = 0,            
    @nLoginBranchRowId INT = NULL,            
     @nLoginAccountRowId INT = NULL,           
  @nLoginUserRowId INT = NULL,           
  @nLoginDeptRowId INT = NULL,            
  @nFinYearRowId INT = NULL,            
    @sFinancialYear VARCHAR(20) = NULL,            
    @sAddedRowIds VARCHAR(3000) = NULL,            
    @sDeletedRowIds VARCHAR(3000) = NULL,            
    @sJsonEntity VARCHAR(MAX) = NULL,            
    @lIsFinalClose BIT = 0,            
  @nLoginBranch int=null,          
  @nLoginAccount int=null,          
  @nLoginUser int =null,          
  @LoginDeptID int =null,          
  @finYearID int =null,          
    @ExcLhsHead NVARCHAR(MAX) = NULL,            
    @ExcDrsHead NVARCHAR(MAX) = NULL,            
    @ExcToll NVARCHAR(MAX) = NULL,            
    @ExcFuel NVARCHAR(MAX) = NULL,            
    @ExcAdvance NVARCHAR(MAX) = NULL,            
    @ExcEmptyRun NVARCHAR(MAX) = NULL,            
    @ExcTripExpense NVARCHAR(MAX) = NULL            
)            
AS            
BEGIN            
    SET NOCOUNT ON;            
            
    BEGIN TRY            
        BEGIN TRAN;            
            
        SET @TripId = ISNULL(@TripId, @nRowId);            
            
        IF @TripId IS NULL            
            THROW 51000, 'Trip row id is required for Trip Closing post-save.', 1;            
            
        DECLARE @VehicleId INT;            
        DECLARE @NewTripId INT = NULL;            
        DECLARE @GeneratedTripNo VARCHAR(30) = '';            
        DECLARE @GeneratedNewTripNo VARCHAR(30) = '';            
            
        SELECT @VehicleId = vehicle_no            
        FROM tbl_trip            
        WHERE row_id = @TripId;            
            
        IF @VehicleId IS NULL            
            THROW 51001, 'Trip vehicle is required for Trip Closing post-save.', 1;            
            
         DECLARE @ParentTripId INT;         DECLARE @StartKm DECIMAL(18,2);         DECLARE @ParentCloseKm DECIMAL(18,2);   DECLARE @openkm decimal(18,2), @ckm decimal(18,2);  SELECT @openkm = start_km,        @ckm    = close_km FROM   dbo.tbl_trip WHERE 
 row_id = @TripId;    IF ISNULL(@openkm, 0) < 0 OR ISNULL(@ckm, 0) < 0 BEGIN     THROW 50001, 'Km cannot be negative.', 1; END;         SELECT @ParentTripId = parenttrip,                @StartKm = start_km         FROM dbo.tbl_trip         WHERE row_id = 
@TripId;          SELECT @ParentCloseKm = close_km         FROM dbo.tbl_trip         WHERE row_id = @ParentTripId;          IF @ParentTripId IS NOT NULL            AND @StartKm IS NOT NULL            AND @ParentCloseKm IS NOT NULL            AND @StartKm 
< @ParentCloseKm             THROW 51016, 'Start KM cannot be less than the parent trip Close KM.', 1;          /*============================================================            
          0. GENERATE TRIP ID            
          New trips get their number after ORM insert. Existing broken            
          rows with blank trip_id are also repaired on next save.            
        ============================================================*/            
  print '1'            
        IF EXISTS            
        (            
            SELECT 1            
            FROM tbl_trip            
            WHERE row_id = @TripId            
              AND NULLIF(LTRIM(RTRIM(ISNULL(trip_id, ''))), '') IS NULL            
        )            
        BEGIN            
   print '2'            
            EXEC dbo.lgt_sp_getNextUniqueTripId            
                @DepartmentRowId = NULL,            
                @BranchRowId = @nLoginBranchRowId,            
                @State = NULL,            
                @TripCategory = NULL,            
                @ComponentName = 'TRIP',            
                @GeneratedSeriesNumber = @GeneratedTripNo OUTPUT;            
            
            UPDATE tbl_trip            
            SET trip_id = @GeneratedTripNo            
            WHERE row_id = @TripId            
              AND NULLIF(LTRIM(RTRIM(ISNULL(trip_id, ''))), '') IS NULL;            
        END            
            
        IF ISNULL(@lIsFinalClose, 0) = 0            
        BEGIN            
            COMMIT;            
            RETURN;            
        END            
   print '3'            
        /*============================================================            
          1. BUILD TEMP TABLES            
        ============================================================*/            
        CREATE TABLE #ExcLhsHead (RowId INT PRIMARY KEY);            
        CREATE TABLE #ExcDrsHead (RowId INT PRIMARY KEY);            
        CREATE TABLE #ExcToll (RowId INT PRIMARY KEY);            
        CREATE TABLE #ExcFuel (RowId INT PRIMARY KEY);            
        CREATE TABLE #ExcAdvance (RowId INT PRIMARY KEY);            
        CREATE TABLE #ExcEmptyRun (RowId INT PRIMARY KEY);            
        CREATE TABLE #ExcTripExpense (RowId INT PRIMARY KEY);            
            
        INSERT INTO #ExcLhsHead            
        SELECT TRY_CAST(value AS INT)            
        FROM STRING_SPLIT(ISNULL(@ExcLhsHead, ''), ',')            
        WHERE value <> '' AND TRY_CAST(value AS INT) IS NOT NULL;            
            
        INSERT INTO #ExcDrsHead            
        SELECT TRY_CAST(value AS INT)            
        FROM STRING_SPLIT(ISNULL(@ExcDrsHead, ''), ',')            
        WHERE value <> '' AND TRY_CAST(value AS INT) IS NOT NULL;            
            
        INSERT INTO #ExcToll            
        SELECT TRY_CAST(value AS INT)            
        FROM STRING_SPLIT(ISNULL(@ExcToll, ''), ',')            
        WHERE value <> '' AND TRY_CAST(value AS INT) IS NOT NULL;            
            
        INSERT INTO #ExcFuel            
        SELECT TRY_CAST(value AS INT)            
        FROM STRING_SPLIT(ISNULL(@ExcFuel, ''), ',')            
        WHERE value <> '' AND TRY_CAST(value AS INT) IS NOT NULL;            
            
        INSERT INTO #ExcAdvance            
        SELECT TRY_CAST(value AS INT)            
        FROM STRING_SPLIT(ISNULL(@ExcAdvance, ''), ',')            
        WHERE value <> '' AND TRY_CAST(value AS INT) IS NOT NULL;            
            
        INSERT INTO #ExcEmptyRun            
        SELECT TRY_CAST(value AS INT)            
        FROM STRING_SPLIT(ISNULL(@ExcEmptyRun, ''), ',')            
        WHERE value <> '' AND TRY_CAST(value AS INT) IS NOT NULL;            
            
        INSERT INTO #ExcTripExpense            
        SELECT TRY_CAST(value AS INT)            
        FROM STRING_SPLIT(ISNULL(@ExcTripExpense, ''), ',')            
        WHERE value <> '' AND TRY_CAST(value AS INT) IS NOT NULL;            
   print '4'            
        /*============================================================            
          2. CREATE NEXT OPEN TRIP FOR THIS VEHICLE            
        ============================================================*/            
        SET @NewTripId = NEXT VALUE FOR seq_trip;            
            
        EXEC dbo.lgt_sp_getNextUniqueTripId            
            @DepartmentRowId = NULL,            
            @BranchRowId = @nLoginBranchRowId,            
            @State = NULL,            
            @TripCategory = NULL,            
            @ComponentName = 'TRIP',            
            @GeneratedSeriesNumber = @GeneratedNewTripNo OUTPUT;            
            
        INSERT INTO tbl_trip (row_id, vehicle_no, trip_id, is_final_close, is_terminated, createDate, start_km, parenttrip,trip_create2branch,trip_create2user)            
        VALUES (@NewTripId, @VehicleId, @GeneratedNewTripNo, 0, 0, GETDATE(), (SELECT close_km FROM dbo.tbl_trip WHERE row_id = @TripId), @TripId,@nLoginBranchRowId,@nLoginUser);            
 print '5'            
        UPDATE tbl_vehicle_master            
        SET row_id2trip = @NewTripId            
        WHERE row_id = @VehicleId;            
            
        /*============================================================            
          2A. CLAIM NON-EXCLUDED UNASSIGNED HEADS FOR OLD TRIP            
          The entry graph shows unassigned same-vehicle LHS/DRS rows.            
          If they are not excluded, bind them to the closing trip so            
          they do not appear again on the newly opened trip.            
        ============================================================*/            
   print '6'            
        UPDATE lh            
        SET lhs_head2trip = @TripId            
        FROM tbl_lhs_head lh            
        WHERE ISNULL(lh.lhs_head2trip, -1) IN (-1, 0)            
          AND lh.veh_no2vehicle_master = @VehicleId            
          AND NOT EXISTS            
          (            
              SELECT 1            
              FROM tbl_app_list_elm st            
              WHERE st.row_id = lh.lhs_status2app_elm            
                AND (            
                    UPPER(ISNULL(st.elm_ref, '')) IN ('LHS_STATUS_CLOSED', 'CLOSED', 'DELIVERED', 'CANCELED', 'CANCELLED', 'PARKED')            
                    OR UPPER(ISNULL(st.name, '')) IN ('CLOSED', 'DELIVERED', 'CANCELED', 'CANCELLED', 'PARKED')            
                )            
          )            
          AND NOT EXISTS            
          (            
              SELECT 1            
              FROM #ExcLhsHead e            
              WHERE e.RowId = lh.row_id            
          );            
     print '7'            
        UPDATE dh            
        SET ts_head2trip = @TripId            
        FROM TBL_TEMPOSHEET_HEAD dh            
        WHERE ISNULL(dh.ts_head2trip, -1) IN (-1, 0)            
          AND dh.ts_vehicle2vehicle = @VehicleId            
          AND NOT EXISTS            
          (            
              SELECT 1            
              FROM tbl_app_list_elm st            
              WHERE st.row_id = dh.ts_status2app_elm            
                AND (            
      UPPER(ISNULL(st.elm_ref, '')) IN ('SETTLED', 'CLOSED', 'DELIVERED', 'CANCELED', 'CANCELLED')            
                    OR UPPER(ISNULL(st.name, '')) IN ('SETTLED', 'CLOSED', 'DELIVERED', 'CANCELED', 'CANCELLED')            
                )            
          )            
          AND NOT EXISTS            
          (            
              SELECT 1            
              FROM #ExcDrsHead e            
              WHERE e.RowId = dh.row_id            
          );            
            
        /*============================================================            
          3. MOVE EXCLUDED HEADS (RE-PARENT)            
        ============================================================*/            
        UPDATE lh            
        SET lhs_head2trip = @NewTripId,            
            IsExcluded = 0            
        FROM tbl_lhs_head lh            
        JOIN #ExcLhsHead e ON e.RowId = lh.row_id;            
            
        UPDATE dh            
        SET ts_head2trip = @NewTripId,            
            IsExcluded = 0            
        FROM TBL_TEMPOSHEET_HEAD dh            
   JOIN #ExcDrsHead e ON e.RowId = dh.row_id;            
            
        /*============================================================            
          4. NORMALIZE CHILD ENTITIES OF MOVED LHS / DRS            
        ============================================================*/            
        UPDATE fd            
        SET fd.trip_id2trip_head = @NewTripId,            
            fd.vehicle2vehicle = @VehicleId,            
            fd.IsExcluded = 0            
        FROM tbl_fuel_details fd            
        JOIN tbl_lhs_head lh            
          ON fd.lhs_id2lhs_head = lh.row_id            
          OR (fd.Doc_Type2app_list = 999539052 AND fd.Doc_Id = lh.row_id)            
       WHERE lh.lhs_head2trip = @NewTripId;            
            
        UPDATE fd            
        SET fd.trip_id2trip_head = @NewTripId,            
            fd.vehicle2vehicle = @VehicleId,            
            fd.IsExcluded = 0            
        FROM tbl_fuel_details fd            
        JOIN tbl_temposheet_head ts            
          ON fd.Doc_Type2app_list = 999539092            
         AND fd.Doc_Id = ts.row_id            
        WHERE ts.ts_head2trip = @NewTripId;            
            
        UPDATE tt            
        SET tt.trip_id2trip_head = @NewTripId,            
            tt.trip2trip = @NewTripId,            
            tt.vehicle2vehicle_master = @VehicleId,            
            tt.IsExcluded = 0            
        FROM tbl_toll_tax_detail tt            
        JOIN tbl_lhs_head lh            
          ON tt.lhs_id2lhs_head = lh.row_id            
          OR (tt.Doc_Type2app_list = 999539052 AND tt.Doc_Id = lh.row_id)            
        WHERE lh.lhs_head2trip = @NewTripId;            
            
        UPDATE tt            
        SET tt.trip_id2trip_head = @NewTripId,            
            tt.trip2trip = @NewTripId,            
            tt.vehicle2vehicle_master = @VehicleId,            
            tt.IsExcluded = 0            
        FROM tbl_toll_tax_detail tt            
        JOIN tbl_temposheet_head ts            
          ON tt.Doc_Type2app_list = 999539092            
         AND tt.Doc_Id = ts.row_id            
        WHERE ts.ts_head2trip = @NewTripId;       
            
        UPDATE te            
        SET te.trip_id2trip_head = @NewTripId,            
            te.vehicle2vehicle_master = @VehicleId,            
            te.IsExcluded = 0            
        FROM TBL_TRIP_EXPENSE_DETAILS te            
        JOIN tbl_lhs_head lh            
          ON te.lhs_id2lhs_head = lh.row_id            
        WHERE lh.lhs_head2trip = @NewTripId;            
            
        UPDATE la            
        SET la.triprow_id = @NewTripId,            
            la.IsExcluded = 0            
        FROM tbl_lhs_advance la          
        JOIN tbl_lhs_head lhs ON lhs.row_id = la.lhs_advance2lhs_head            
        WHERE lhs.lhs_head2trip = @NewTripId;            
            
        /*============================================================            
          5. MOVE INDEPENDENT EXCLUSIONS            
        ============================================================*/            
        UPDATE tt            
        SET tt.trip_id2trip_head = @NewTripId,            
            tt.trip2trip = @NewTripId,            
            tt.vehicle2vehicle_master = @VehicleId,            
            tt.IsExcluded = 0            
    FROM tbl_toll_tax_detail tt            
        JOIN #ExcToll e ON e.RowId = tt.row_id;            
            
        UPDATE fd            
        SET fd.trip_id2trip_head = @NewTripId,            
            fd.vehicle2vehicle = @VehicleId,            
            fd.IsExcluded = 0            
        FROM tbl_fuel_details fd            
        JOIN #ExcFuel e ON e.RowId = fd.row_id;            
            
        UPDATE la            
        SET la.triprow_id = @NewTripId,            
            la.IsExcluded = 0            
        FROM tbl_lhs_advance la            
        JOIN #ExcAdvance e ON e.RowId = la.row_id;            
            
        UPDATE fmch            
        SET fmch.IsExcluded = 0            
        FROM TBL_FIRSTMILE_CHARGES fmch            
        JOIN #ExcAdvance e ON e.RowId = fmch.row_id;            
            
        UPDATE tsch            
        SET tsch.IsExcluded = 0            
        FROM TBL_TS_PURCHASE_CHARGES tsch            
        JOIN #ExcAdvance e ON e.RowId = tsch.row_id;            
            
        UPDATE er            
        SET er.trip2trip = @NewTripId,            
            er.IsExcluded = 0            
        FROM tbl_trip_empty_run er            
        JOIN #ExcEmptyRun e ON e.RowId = er.row_id;        
            
        UPDATE te            
        SET te.trip_id2trip_head = @NewTripId,            
            te.IsExcluded = 0            
        FROM TBL_TRIP_EXPENSE_DETAILS te            
        JOIN #ExcTripExpense e ON e.RowId = te.row_id;            
            
        /*============================================================            
          6. FINALIZE REMAINING DATA (OLD TRIP ONLY)            
        ============================================================*/            
        UPDATE tbl_lhs_head            
        SET isFinal = 1            
        WHERE lhs_head2trip = @TripId;            
            
        UPDATE tbl_fuel_details            
        SET isFinal = 1            
        WHERE trip_id2trip_head = @TripId;            
            
        UPDATE tbl_toll_tax_detail            
        SET isFinal = 1,            
            status2app_elm = 1            
        WHERE trip_id2trip_head = @TripId;            
            
        UPDATE tbl_lhs_advance            
        SET isFinal = 1            
        WHERE triprow_id = @TripId;            
            
        UPDATE tbl_trip_empty_run            
        SET isFinal = 1            
        WHERE trip2trip = @TripId;            
            
        /*============================================================            
          7. CLOSE OLD TRIP            
        ============================================================*/            
   print '9'            
        UPDATE tbl_trip            
        SET is_final_close = 1            
        WHERE row_id = @TripId;            
            


update lh set  lh.lhs_head2trip=vm.row_id2trip
from
TBL_VEHICLE_MASTER vm,
tbl_lhs_head lh
where 
lh.veh_no2vehicle_master=vm.row_id
and vm.vehicle_ownership2app_elm = 268435526
and isnull(lh.lhs_head2trip,0)=0
and vm.row_id2trip is not null

--select lh.*  

update lh set  lh.ts_head2trip=vm.row_id2trip
from
TBL_VEHICLE_MASTER vm,
TBL_TEMPOSHEET_HEAD lh
where 
lh.ts_vehicle2vehicle=vm.row_id
and vm.vehicle_ownership2app_elm = 268435526
and isnull(lh.ts_head2trip,0)=0
and vm.row_id2trip is not null
            
  --EXEC dbo.lgt_sp_call_all_posting_for_trip_closing                    
  --@nRowId = @nRowId,         
  --@nLoginBranch = @nLoginBranchRowId,               
  --@nLoginAccount = @nLoginAccountRowId,               
  --@nLoginUser = @nLoginUserRowId,                  
  --@LoginDeptID = @nLoginDeptRowId,               
  --@finYearID = @nFinYearRowId;            
          
        
        COMMIT;            
    END TRY            
    BEGIN CATCH            
        IF @@TRANCOUNT > 0            
            ROLLBACK;            
        THROW;            
    END CATCH            
END;