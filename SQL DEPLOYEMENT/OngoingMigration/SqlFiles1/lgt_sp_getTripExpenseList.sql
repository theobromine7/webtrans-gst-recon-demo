

IF OBJECT_ID('dbo.lgt_sp_getTripExpenseList', 'P') IS NOT NULL
    DROP PROCEDURE dbo.lgt_sp_getTripExpenseList;
GO

CREATE PROCEDURE dbo.lgt_sp_getTripExpenseList
(
  @nLoginUser INT = NULL, 
  @sUmbrellaSearchText varchar(30)=NUll ,
  @dCreatedDate Datetime2(7) = null,
  @nLoginBranch INT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        SELECT Distinct
            H.row_id          ,
			H.expense_id as TripExpenseId,
			H.create_date     AS TripExpenseDate,
			th.tripid            AS TripId,
			vm.rto_no       AS VehicleNo,
			elm.name Status,
            H.vehicle2vehicle_master       AS Vehicle_Code,
			
            
            H.remark          AS Remarks,
			H.amount          AS Amount,
			H.description      AS Description,
            H.trip_id2trip_head  AS TripHead_Code,
          
            H.create_user        AS CreatedBy,
            U.login_id         AS CreatedByUser,
            H.create_date      AS CreatedDate
			

        FROM 
            dbo.tbl_trip_expense_details H
			left join TBL_APP_LIST_ELM elm with (nolock) on elm.row_id = H.status2app_elm 
			left join TBL_VEHICLE_MASTER vm WITH (NOLOCK) on vm.row_id = H.vehicle2vehicle_master 
			left join TBL_TRIP_HEAD th WITH (NOLOCK) on th.row_id = H.trip_id2trip_head
            LEFT JOIN TBL_USER U ON U.row_id = H.create_user
        WHERE
            ( @sUmbrellaSearchText IS NULL 
              --OR H.ve LIKE '%' + @sSearchText + '%'
              OR H.remark LIKE '%' + @sUmbrellaSearchText + '%'
            )
            AND ( @nLoginUser IS NULL OR H.create_user= @nLoginUser )
        ORDER BY H.row_id DESC;
    END TRY
    BEGIN CATCH
        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE(),
                @ErrSeverity INT = ERROR_SEVERITY(),
                @ErrState INT = ERROR_STATE();

        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO
