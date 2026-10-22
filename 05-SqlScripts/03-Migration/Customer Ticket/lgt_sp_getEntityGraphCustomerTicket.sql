IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_getEntityGraphCustomerTicket') AND type = 'P')
BEGIN
    DROP PROCEDURE dbo.lgt_sp_getEntityGraphCustomerTicket;
END
GO
--                                     lgt_sp_getEntityGraphCustomerTicket	1

CREATE PROCEDURE [dbo].[lgt_sp_getEntityGraphCustomerTicket]
(
    @nEntityRowId INT
)
AS
BEGIN
    SELECT
        tkt.row_id,
        tkt.title,
        tkt.ticket_id,
        tkt.description,
        tkt.attachment,
        tkt.category AS Category_Code,
        (SELECT elm.name FROM TBL_APP_LIST_ELM elm WITH (NOLOCK) WHERE elm.row_id = tkt.category) AS Category_Text,
        tkt.status AS Status_Code,
        (SELECT elm.name FROM TBL_APP_LIST_ELM elm WITH (NOLOCK) WHERE elm.row_id = tkt.status) AS Status_Text,
        tkt.customer2bus_cust AS Customer_Code,
        (SELECT bc.cust_name FROM TBL_BUS_CUST bc WITH (NOLOCK) WHERE bc.row_id = tkt.customer2bus_cust) AS Customer_Text,
        tkt.created_by AS CreatedBy_Code,
        (SELECT usr.login_id FROM TBL_USER usr WITH (NOLOCK) WHERE usr.row_id = tkt.created_by) AS CreatedBy_Text,
        tkt.created_date,
        tkt.modified_by AS ModifiedBy_Code,
        (SELECT usr.login_id FROM TBL_USER usr WITH (NOLOCK) WHERE usr.row_id = tkt.modified_by) AS ModifiedBy_Text,
        tkt.modified_date
    FROM tbl_customer_ticket tkt WITH (NOLOCK)
    WHERE tkt.row_id = @nEntityRowId;

    SELECT
        c.row_id,
        c.ticket2customer_ticket AS ParentRowId,
        c.comment_text,
        c.created_by AS CreatedBy_Code,
        (SELECT usr.login_id FROM TBL_USER usr WITH (NOLOCK) WHERE usr.row_id = c.created_by) AS CreatedBy_Text,
        c.created_date,
        c.modified_by AS ModifiedBy_Code,
        (SELECT usr.login_id FROM TBL_USER usr WITH (NOLOCK) WHERE usr.row_id = c.modified_by) AS ModifiedBy_Text,
        c.modified_date
    FROM tbl_customer_ticket_comment c WITH (NOLOCK)
    WHERE c.ticket2customer_ticket = @nEntityRowId
    ORDER BY c.created_date, c.row_id;
END
GO


