

IF OBJECT_ID('dbo.lgt_sp_getTripExpenseList', 'P') IS NOT NULL
    DROP PROCEDURE dbo.lgt_sp_getTripExpenseList;
GO

CREATE PROCEDURE dbo.lgt_sp_getTripExpenseList
(

   @nLoginBranch INT,
    @sUmbrellaSearchText VARCHAR(MAX) = '%',
    @TransportMode INT = -1,
    @ExpenseId INT = -1,
    @lIsShowOpenList BIT = 1,   
    @fromDate DATETIME = NULL,
    @toDate DATETIME = NULL,
    @nLoginUser INT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        SELECT Distinct
            H.row_id  as RowId        ,
			H.expense_id as [TripExpenseId],
			isnull((select title from TBL_CHRG_HEAD ch where ch.row_id=h.charge2charge_head),'') as [Expense Charge],
			FORMAT(H.create_date, 'dd/MM/yyyy') AS  [Create Date],

			isnull(th.tripid,'')            AS [Trip Id],
			isnull(vm.rto_no ,'')      AS [Vehicle No],
			isnull(elm.name,'') as  Status, 
            isnull(H.remark ,'')         AS Remarks,
			H.amount          AS Amount,
			isnull(H.description ,'')     AS Description,
            isnull(U.login_id,'')         AS [Created User]
            
			

        FROM 
            dbo.tbl_trip_expense_details H
			left join TBL_APP_LIST_ELM elm with (nolock) on elm.row_id = H.status2app_elm 
			left join TBL_VEHICLE_MASTER vm WITH (NOLOCK) on vm.row_id = H.vehicle2vehicle_master 
			left join TBL_TRIP_HEAD th WITH (NOLOCK) on th.row_id = H.trip_id2trip_head
            LEFT JOIN TBL_USER U ON U.row_id = H.create_user
        WHERE
            ( @sUmbrellaSearchText IS NULL 
             
              OR H.expense_id LIKE '%' + @sUmbrellaSearchText + '%'
            )
      AND ( @nLoginUser IS NULL OR H.create_user= @nLoginUser )
			 AND (
            @fromDate IS NULL
            OR H.create_date >= DATEADD(DAY, DATEDIFF(DAY, 0, @fromDate), 0)
        )
        AND (
            @toDate IS NULL
            OR H.create_date < DATEADD(DAY, DATEDIFF(DAY, 0, @toDate) + 1, 0)
        )
			AND
(
    (@lIsShowOpenList = 1 AND ISNULL(H.is_final_aprove, 0) = 0)  
 OR (@lIsShowOpenList = 0 AND ISNULL(H.is_final_aprove, 0) = 1)  
)
 AND (
            @ExpenseId = -1
            OR H.charge2charge_head = @ExpenseId
        )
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
