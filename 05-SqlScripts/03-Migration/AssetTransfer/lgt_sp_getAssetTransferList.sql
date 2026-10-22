

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getAssetTransferList') and type = 'P')
begin
 drop procedure lgt_sp_getAssetTransferList;
end
go

-- Example Execution:
-- EXEC lgt_sp_getAssetTransferList @sUmbrellaSearchText = '', @sFromDate = '2023-01-01', @sToDate = '2025-12-31'
-- EXEC lgt_sp_getAssetTransferList @sUmbrellaSearchText = 'EXCH123', @sFromDate = '', @sToDate = ''

create PROCEDURE lgt_sp_getAssetTransferList (
  @sUmbrellaSearchText varchar(50), 
  @FromDate varchar(20), 
  @ToDate varchar(20)
)
AS
BEGIN
  SET NOCOUNT ON;

  -- Convert date strings to DATE type variables for safer comparison
  DECLARE @dFromDate DATE = NULL;
  DECLARE @dToDate DATE = NULL;

  IF ISNULL(@FromDate, '') <> ''
      SET @dFromDate = CONVERT(DATE, @FromDate, 120); -- Assumes yyyy-MM-dd format from Angular date input
  
  IF ISNULL(@ToDate, '') <> ''
      -- Add one day to the ToDate to include all records on that date
      SET @dToDate = DATEADD(day, 1, CONVERT(DATE, @ToDate, 120)); 

  SELECT TOP 1000 
    excHed.row_id,
	excHed.exchange_no AS ExchangeNo,
	excHed.ex_created_date AS CreatedDate,
	isnull(excHed.exchanged_qty,0) AS ExchangedQty,
	isnull(itmstr.ITEM_NAME,'') AS ItemName,
	isnull(elm.elm_ref,'') AS AssigneeType,
    isnull(
	  CASE
          
            WHEN EXISTS (SELECT 1 FROM TBL_BRANCH brn WITH (NOLOCK) WHERE brn.row_id = excHed.assignee)
                THEN (SELECT brn.branch_name FROM TBL_BRANCH brn WITH (NOLOCK) WHERE brn.row_id = excHed.assignee)
  
            WHEN EXISTS (SELECT 1 FROM TBL_VEHICLE_MASTER vm WITH (NOLOCK) WHERE vm.row_id = excHed.assignee)
                THEN (SELECT vm.rto_no FROM TBL_VEHICLE_MASTER vm WITH (NOLOCK) WHERE vm.row_id = excHed.assignee)
            ELSE NULL
        END,
		'') AS Assignee	

  FROM TBL_EXCHANGE_HEAD excHed WITH (NOLOCK)

  left join TBL_ITEM_PURCHASE itmstr with (nolock) on itmstr.row_id = excHed.exchange_head2item_master
  left join TBL_APP_LIST_ELM elm with (nolock) on elm.row_id = excHed.assigneeType

  WHERE 
    (
        -- Umbrella Search on Exchange No (or add other fields here if needed)
        ISNULL(@sUmbrellaSearchText, '') = '' OR excHed.exchange_no LIKE '%' + @sUmbrellaSearchText + '%'
    )
    -- Date Filter: If @dFromDate is set, enforce the minimum date
    AND (@dFromDate IS NULL OR excHed.ex_created_date >= @dFromDate)
    -- Date Filter: If @dToDate is set, enforce the maximum date (exclusive of the next day)
    AND (@dToDate IS NULL OR excHed.ex_created_date < @dToDate)
  
  ORDER BY excHed.row_id DESC;
END;