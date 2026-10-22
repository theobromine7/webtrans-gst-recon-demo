IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'tbl_customer_ticket')
BEGIN
    CREATE TABLE tbl_customer_ticket 
    (
        row_id            INT PRIMARY KEY,
        title             VARCHAR(255),
		ticket_id         VARCHAR(100),
        description       VARCHAR(MAX),
        category          INT,
        attachment        VARCHAR(MAX),
        status            INT,
        customer2bus_cust INT,
        created_by        INT,
        created_date      DATETIME2,
        modified_by       INT,
        modified_date     DATETIME2
    );
END


IF NOT EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'tbl_customer_ticket'
      AND COLUMN_NAME = 'ticket_id'
)
BEGIN
    ALTER TABLE tbl_customer_ticket
    ADD ticket_id VARCHAR(100);
END

IF NOT EXISTS (SELECT * FROM sys.tables WHERE name = 'tbl_customer_ticket_comment')
BEGIN
    CREATE TABLE tbl_customer_ticket_comment
    (
        row_id                INT PRIMARY KEY,
        ticket2customer_ticket INT NOT NULL,
        comment_text          VARCHAR(MAX) NOT NULL,
        created_by            INT,
        created_date          DATETIME2,
        modified_by           INT,
        modified_date         DATETIME2
    );
END

IF NOT EXISTS (
    SELECT 1
    FROM sys.foreign_keys
    WHERE name = 'FK_tbl_customer_ticket_comment_customer_ticket')
BEGIN
    ALTER TABLE tbl_customer_ticket_comment
    ADD CONSTRAINT FK_tbl_customer_ticket_comment_customer_ticket
        FOREIGN KEY (ticket2customer_ticket) REFERENCES tbl_customer_ticket(row_id);
END
