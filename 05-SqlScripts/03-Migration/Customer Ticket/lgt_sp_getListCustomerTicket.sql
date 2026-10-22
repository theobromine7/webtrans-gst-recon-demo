IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_getListCustomerTicket') AND type = 'P')
BEGIN
    DROP PROCEDURE dbo.lgt_sp_getListCustomerTicket;
END
GO

-- EXEC lgt_sp_getListCustomerTicket @nLoginUserRowId = '268438870', @sTabType = 'OPEN'
-- EXEC lgt_sp_getListCustomerTicket @nLoginUserRowId = '268438870', @sTabType = 'CLOSED', @sSearch = 'test', @nCategory = '', @nStatus = ''
--
-- Result1 : ticket list for the selected tab (OPEN = status NOT Closed/Cancel, CLOSED = status Closed/Cancel)
--           RowId   = internal row_id (used by Edit, hidden in the grid)
--           TicketId = ticket_id (the user-facing Ticket ID shown in the grid)
-- Result2 : status counts for EVERY configured status (CUSTOMER_TICKET_STATUS master), 0 when no tickets
--           (StatusCode, StatusName, IsClosed, StatusCount)
--           counts respect Search / Category / Customer filters, but NOT the tab and NOT the Status filter.
-- Result3 : category dropdown values from the CUSTOMER_TICKET_CATEGORY master (CategoryCode, CategoryName)

CREATE PROCEDURE [dbo].lgt_sp_getListCustomerTicket
(
      @nLoginUserRowId  VARCHAR(50)
    , @sSearch          VARCHAR(255) = NULL   -- Title OR Description OR Ticket ID
    , @Custrow_ID       VARCHAR(50)  = NULL   -- Customer Filter Parameter
    , @nCategory        VARCHAR(50)  = NULL   -- TBL_APP_LIST_ELM.row_id
    , @nStatus          VARCHAR(50)  = NULL   -- TBL_APP_LIST_ELM.row_id
    , @sTabType         VARCHAR(10)  = 'OPEN' -- OPEN / CLOSED
)
AS
BEGIN
    SET NOCOUNT ON;

    -- Master lists (TBL_APP_LIST.list_ref)
    DECLARE @sStatusListRef   VARCHAR(50) = 'CUSTOMER_TICKET_STATUS';
    DECLARE @sCategoryListRef VARCHAR(50) = 'CUSTOMER_TICKET_CATEGORY';

    -- Status elm_ref values treated as "closed" (master spells Cancel as CANCLE; CANCEL kept in case it is corrected)
    DECLARE @sClosedRef1 VARCHAR(50) = 'CLOSED';
    DECLARE @sClosedRef2 VARCHAR(50) = 'CANCLE';
    DECLARE @sClosedRef3 VARCHAR(50) = 'CANCEL';

    -- Sanitize filter inputs (NULL / empty / whitespace / 'null' / 0 / -1 => no filter)
    SET @sSearch      = NULLIF(LTRIM(RTRIM(ISNULL(@sSearch, ''))), '');

    SET @Custrow_ID   = NULLIF(LTRIM(RTRIM(ISNULL(@Custrow_ID, ''))), '');
    IF @Custrow_ID IN ('null', '0', '-1') SET @Custrow_ID = NULL;

    SET @nCategory    = NULLIF(LTRIM(RTRIM(ISNULL(@nCategory, ''))), '');
    IF @nCategory IN ('null', '0', '-1') SET @nCategory = NULL;

    SET @nStatus      = NULLIF(LTRIM(RTRIM(ISNULL(@nStatus, ''))), '');
    IF @nStatus IN ('null', '0', '-1') SET @nStatus = NULL;

    SET @sTabType = UPPER(LTRIM(RTRIM(ISNULL(@sTabType, 'OPEN'))));
    IF @sTabType NOT IN ('OPEN', 'CLOSED') SET @sTabType = 'OPEN';

    -- Same permission pattern as lgt_CRM_booking_Statement:
    -- users mapped in TBL_USER_CUSTOMER see only their customers, unmapped users see all
    DECLARE @hasUserCustMapping BIT = 0;
    IF ISNULL(@nLoginUserRowId, '') <> ''
       AND EXISTS (SELECT 1 FROM TBL_USER_CUSTOMER WITH (NOLOCK) WHERE User_2row_id = @nLoginUserRowId)
        SET @hasUserCustMapping = 1;

    -- Everything the user is allowed to see (permission + customer filter).
    -- PassFilter = 1 when the row also satisfies Search / Category.
    SELECT
          tkt.row_id                          AS RowId
        , ISNULL(tkt.ticket_id, '')           AS TicketId
        , ISNULL(tkt.title, '')               AS Title
        , ISNULL(bc.cust_name, '')            AS Customer
        , tkt.category                        AS CategoryCode
        , ISNULL(cat.name, '')                AS Category
        , CASE WHEN ISNULL(tkt.attachment, '') = '' THEN '' ELSE 'Yes' END AS Attachment
        , tkt.status                          AS StatusCode
        , ISNULL(sts.name, '')                AS Status
        , CASE WHEN UPPER(LTRIM(RTRIM(ISNULL(sts.elm_ref, '')))) IN (@sClosedRef1, @sClosedRef2, @sClosedRef3)
               THEN 1 ELSE 0 END              AS IsClosed
        , ISNULL(cusr.login_id, '')           AS CreatedBy
        , tkt.created_date                    AS CreatedDate
        , ISNULL(musr.login_id, '')           AS ModifiedBy
        , tkt.modified_date                   AS ModifiedDate
        , CASE WHEN (@nCategory IS NULL OR tkt.category = @nCategory)
                AND (   @sSearch IS NULL
                     OR tkt.title       LIKE '%' + @sSearch + '%'
                     OR tkt.description LIKE '%' + @sSearch + '%'
                     OR tkt.ticket_id   LIKE '%' + @sSearch + '%')
               THEN 1 ELSE 0 END              AS PassFilter
    INTO #Scope
    FROM tbl_customer_ticket tkt WITH (NOLOCK)
    LEFT JOIN TBL_BUS_CUST bc       WITH (NOLOCK) ON bc.row_id   = tkt.customer2bus_cust
    LEFT JOIN TBL_APP_LIST_ELM cat  WITH (NOLOCK) ON cat.row_id  = tkt.category
    LEFT JOIN TBL_APP_LIST_ELM sts  WITH (NOLOCK) ON sts.row_id  = tkt.status
    LEFT JOIN TBL_USER cusr         WITH (NOLOCK) ON cusr.row_id = tkt.created_by
    LEFT JOIN TBL_USER musr         WITH (NOLOCK) ON musr.row_id = tkt.modified_by
    WHERE
        (@Custrow_ID IS NULL OR tkt.customer2bus_cust = @Custrow_ID)
        AND (
              @hasUserCustMapping = 0
              OR tkt.customer2bus_cust IN (
                    SELECT Cust_2row_id
                    FROM TBL_USER_CUSTOMER WITH (NOLOCK)
                    WHERE User_2row_id = @nLoginUserRowId
              )
        );

    -- Result1 : ticket list. TAB AND STATUS AND SEARCH AND CATEGORY.
    -- The tab condition is always applied, so the Status filter can never bypass it
    -- (Open tab + Status = Closed => 0 rows).
    SELECT TOP 1000
          RowId
        , TicketId
        , Title
        , Customer
        , Category
        , Attachment
        , Status
        , CreatedBy
        , CreatedDate
        , ModifiedBy
        , ModifiedDate
    FROM #Scope
    WHERE PassFilter = 1
      AND (   (@sTabType = 'OPEN'   AND IsClosed = 0)
           OR (@sTabType = 'CLOSED' AND IsClosed = 1))
      AND (@nStatus IS NULL OR StatusCode = @nStatus)
    ORDER BY RowId DESC;

    -- Result2 : status counts. Starts from the status master so statuses with no tickets return 0.
    SELECT
          e.row_id                     AS StatusCode
        , e.name                       AS StatusName
        , CASE WHEN UPPER(LTRIM(RTRIM(ISNULL(e.elm_ref, '')))) IN (@sClosedRef1, @sClosedRef2, @sClosedRef3)
               THEN 1 ELSE 0 END       AS IsClosed
        , ISNULL(c.StatusCount, 0)     AS StatusCount
    FROM TBL_APP_LIST_ELM e WITH (NOLOCK)
    INNER JOIN TBL_APP_LIST l WITH (NOLOCK)
            ON l.row_id = e.list_elm2app_list
           AND l.list_ref = @sStatusListRef
    LEFT JOIN (
            SELECT StatusCode, SUM(PassFilter) AS StatusCount
            FROM #Scope
            WHERE StatusCode IS NOT NULL
            GROUP BY StatusCode
         ) c ON c.StatusCode = e.row_id
    WHERE e.active = 1 OR c.StatusCode IS NOT NULL   -- inactive statuses still shown if tickets use them
    ORDER BY e.pos, e.row_id;

    -- Result3 : category dropdown values from the category master
    SELECT
          e.row_id                     AS CategoryCode
        , e.name                       AS CategoryName
    FROM TBL_APP_LIST_ELM e WITH (NOLOCK)
    INNER JOIN TBL_APP_LIST l WITH (NOLOCK)
            ON l.row_id = e.list_elm2app_list
           AND l.list_ref = @sCategoryListRef
    WHERE e.active = 1
       OR EXISTS (SELECT 1 FROM #Scope s WHERE s.CategoryCode = e.row_id)
    ORDER BY e.pos, e.row_id;

    DROP TABLE #Scope;
END
GO