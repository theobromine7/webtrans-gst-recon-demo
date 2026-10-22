IF NOT EXISTS (
    SELECT * 
    FROM sys.objects 
    WHERE object_id = OBJECT_ID(N'OTC_Inward_head') 
    AND type = 'U'
)
BEGIN
    CREATE TABLE OTC_Inward_head (
        row_id INT PRIMARY KEY,
        inward_id VARCHAR(50) UNIQUE,
        inward_date datetime2,
        agency2bus_cust INT,
        agency_doc_no VARCHAR(50),
        agency_doc_date datetime2,
        vehicle_number VARCHAR(20),
        total_docket_count INT,
        entered_docket_count INT,
        remark VARCHAR(255),
        total_commission float,
        advance float,
        created_branch2branch INT,
        dept2bus_dept INT,
        acc2bus_acc INT,
        finance_year2finance_year INT,
        create_date datetime2,
        create_use2user INT,
        modify_date datetime2,
        modify_user2user INT
    );
END


