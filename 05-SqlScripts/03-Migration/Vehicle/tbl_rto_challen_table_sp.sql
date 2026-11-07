

IF OBJECT_ID('dbo.tbl_rto_challen_data', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.tbl_rto_challen_data
    (
        row_id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tbl_rto_challen_data PRIMARY KEY,
        vehicle_row_id INT NOT NULL,
        rto_no VARCHAR(50) NOT NULL,
        challan_no NVARCHAR(100) NOT NULL,
        state NVARCHAR(20) NULL,
        challan_date DATETIME2 NULL,
        challan_amount DECIMAL(18,2) NULL,
        status NVARCHAR(50) NULL,
        challan_for NVARCHAR(100) NULL,
        accused_type NVARCHAR(100) NULL,
        violator_name NVARCHAR(300) NULL,
        violator_father_name NVARCHAR(300) NULL,
        violator_contact_no NVARCHAR(100) NULL,
        dl_rc_number NVARCHAR(100) NULL,
        investigate_under NVARCHAR(300) NULL,
        long_lat NVARCHAR(100) NULL,
        challan_location NVARCHAR(1000) NULL,
        challan_remark NVARCHAR(1000) NULL,
        rto_name NVARCHAR(200) NULL,
        owner_name NVARCHAR(300) NULL,
        owner_address NVARCHAR(1000) NULL,
        court_id NVARCHAR(200) NULL,
        court_status NVARCHAR(100) NULL,
        court_name NVARCHAR(300) NULL,
        payment_source NVARCHAR(200) NULL,
        payment_date DATETIME2 NULL,
        transaction_id NVARCHAR(200) NULL,
        receipt_no NVARCHAR(200) NULL,
        vehicle_class NVARCHAR(200) NULL,
        vehicle_type NVARCHAR(200) NULL,
        vehicle_upto NVARCHAR(100) NULL,
        permit_upto NVARCHAR(100) NULL,
        chassis_no NVARCHAR(100) NULL,
        engine_no NVARCHAR(100) NULL,
        violation_details_json NVARCHAR(MAX) NULL,
        raw_challan_json NVARCHAR(MAX) NULL,
        raw_response_json NVARCHAR(MAX) NULL,
        response_hash VARBINARY(32) NULL,
        http_response_code INT NULL,
        request_id NVARCHAR(100) NULL,
        client_ref_num NVARCHAR(100) NULL,
        result_code INT NULL,
        rc_number NVARCHAR(50) NULL,
        echallan_count INT NULL,
        createdt DATETIME2 NOT NULL CONSTRAINT DF_tbl_rto_challen_data_createdt DEFAULT SYSDATETIME(),
        updatedt DATETIME2 NOT NULL CONSTRAINT DF_tbl_rto_challen_data_updatedt DEFAULT SYSDATETIME()
    );

    CREATE UNIQUE INDEX UX_tbl_rto_challen_data_vehicle_challan
        ON dbo.tbl_rto_challen_data(vehicle_row_id, challan_no);
END
GO

IF OBJECT_ID('dbo.tbl_rto_challen_data_log', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.tbl_rto_challen_data_log
    (
        log_row_id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tbl_rto_challen_data_log PRIMARY KEY,
        challan_data_row_id INT NOT NULL,
        vehicle_row_id INT NOT NULL,
        rto_no VARCHAR(50) NOT NULL,
        challan_no NVARCHAR(100) NOT NULL,
        old_data_json NVARCHAR(MAX) NULL,
        new_data_json NVARCHAR(MAX) NULL,
        change_type VARCHAR(20) NOT NULL,
        changedt DATETIME2 NOT NULL CONSTRAINT DF_tbl_rto_challen_data_log_changedt DEFAULT SYSDATETIME()
    );
END
GO

IF OBJECT_ID('dbo.tbl_rto_challen_api_log', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.tbl_rto_challen_api_log
    (
        row_id INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tbl_rto_challen_api_log PRIMARY KEY,
        vehicle_row_id INT NULL,
        rto_no VARCHAR(50) NULL,
        request_json NVARCHAR(MAX) NULL,
        response_json NVARCHAR(MAX) NULL,
        http_status_code INT NULL,
        success BIT NOT NULL CONSTRAINT DF_tbl_rto_challen_api_log_success DEFAULT 0,
        error_message NVARCHAR(MAX) NULL,
        createdt DATETIME2 NOT NULL CONSTRAINT DF_tbl_rto_challen_api_log_createdt DEFAULT SYSDATETIME()
    );
END
GO

IF OBJECT_ID('dbo.lgt_sp_fetch_own_vehicle', 'P') IS NULL
BEGIN
    EXEC('CREATE PROCEDURE dbo.lgt_sp_fetch_own_vehicle AS BEGIN SET NOCOUNT ON; END');
END
GO

 

IF OBJECT_ID('dbo.lgt_sp_save_rto_challan_api_log', 'P') IS NULL
BEGIN
    EXEC('CREATE PROCEDURE dbo.lgt_sp_save_rto_challan_api_log AS BEGIN SET NOCOUNT ON; END');
END
GO

ALTER PROCEDURE dbo.lgt_sp_save_rto_challan_api_log
    @vehicle_row_id INT = NULL,
    @rto_no VARCHAR(50) = NULL,
    @request_json NVARCHAR(MAX) = NULL,
    @response_json NVARCHAR(MAX) = NULL,
    @http_status_code INT = NULL,
    @success BIT = 0,
    @error_message NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.tbl_rto_challen_api_log
    (
        vehicle_row_id, rto_no, request_json, response_json,
        http_status_code, success, error_message
    )
    VALUES
    (
        @vehicle_row_id, @rto_no, @request_json, @response_json,
        @http_status_code, @success, @error_message
    );
END
GO

IF OBJECT_ID('dbo.lgt_sp_upsert_rto_challen_data', 'P') IS NULL
BEGIN
    EXEC('CREATE PROCEDURE dbo.lgt_sp_upsert_rto_challen_data AS BEGIN SET NOCOUNT ON; END');
END
GO

ALTER PROCEDURE dbo.lgt_sp_upsert_rto_challen_data
    @vehicle_row_id INT,
    @rto_no VARCHAR(50),
    @http_response_code INT = NULL,
    @request_id NVARCHAR(100) = NULL,
    @client_ref_num NVARCHAR(100) = NULL,
    @result_code INT = NULL,
    @rc_number NVARCHAR(50) = NULL,
    @echallan_count INT = NULL,
    @challan_no NVARCHAR(100),
    @state NVARCHAR(20) = NULL,
    @challan_date DATETIME2 = NULL,
    @challan_amount DECIMAL(18,2) = NULL,
    @status NVARCHAR(50) = NULL,
    @challan_for NVARCHAR(100) = NULL,
    @accused_type NVARCHAR(100) = NULL,
    @violator_name NVARCHAR(300) = NULL,
    @violator_father_name NVARCHAR(300) = NULL,
    @violator_contact_no NVARCHAR(100) = NULL,
    @dl_rc_number NVARCHAR(100) = NULL,
    @investigate_under NVARCHAR(300) = NULL,
    @long_lat NVARCHAR(100) = NULL,
    @challan_location NVARCHAR(1000) = NULL,
    @challan_remark NVARCHAR(1000) = NULL,
    @rto_name NVARCHAR(200) = NULL,
    @owner_name NVARCHAR(300) = NULL,
    @owner_address NVARCHAR(1000) = NULL,
    @court_id NVARCHAR(200) = NULL,
    @court_status NVARCHAR(100) = NULL,
    @court_name NVARCHAR(300) = NULL,
    @payment_source NVARCHAR(200) = NULL,
    @payment_date DATETIME2 = NULL,
    @transaction_id NVARCHAR(200) = NULL,
    @receipt_no NVARCHAR(200) = NULL,
    @vehicle_class NVARCHAR(200) = NULL,
    @vehicle_type NVARCHAR(200) = NULL,
    @vehicle_upto NVARCHAR(100) = NULL,
    @permit_upto NVARCHAR(100) = NULL,
    @chassis_no NVARCHAR(100) = NULL,
    @engine_no NVARCHAR(100) = NULL,
    @violation_details_json NVARCHAR(MAX) = NULL,
    @raw_challan_json NVARCHAR(MAX) = NULL,
    @raw_response_json NVARCHAR(MAX) = NULL,
    @response_hash VARBINARY(32) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @existing_row_id INT;
    DECLARE @existing_hash VARBINARY(32);
    DECLARE @old_data_json NVARCHAR(MAX);

    SELECT @existing_row_id = row_id,
           @existing_hash = response_hash
      FROM dbo.tbl_rto_challen_data
     WHERE vehicle_row_id = @vehicle_row_id
       AND challan_no = @challan_no;

    IF @existing_row_id IS NULL
    BEGIN
        INSERT INTO dbo.tbl_rto_challen_data
        (
            vehicle_row_id, rto_no, challan_no, state, challan_date, challan_amount, status,
            challan_for, accused_type, violator_name, violator_father_name, violator_contact_no,
            dl_rc_number, investigate_under, long_lat, challan_location, challan_remark,
            rto_name, owner_name, owner_address, court_id, court_status, court_name,
            payment_source, payment_date, transaction_id, receipt_no, vehicle_class, vehicle_type,
            vehicle_upto, permit_upto, chassis_no, engine_no, violation_details_json,
            raw_challan_json, raw_response_json, response_hash, http_response_code, request_id,
            client_ref_num, result_code, rc_number, echallan_count
        )
        VALUES
        (
            @vehicle_row_id, @rto_no, @challan_no, @state, @challan_date, @challan_amount, @status,
            @challan_for, @accused_type, @violator_name, @violator_father_name, @violator_contact_no,
            @dl_rc_number, @investigate_under, @long_lat, @challan_location, @challan_remark,
            @rto_name, @owner_name, @owner_address, @court_id, @court_status, @court_name,
            @payment_source, @payment_date, @transaction_id, @receipt_no, @vehicle_class, @vehicle_type,
            @vehicle_upto, @permit_upto, @chassis_no, @engine_no, @violation_details_json,
            @raw_challan_json, @raw_response_json, @response_hash, @http_response_code, @request_id,
            @client_ref_num, @result_code, @rc_number, @echallan_count
        );

        SELECT 'INSERT' AS action_taken;
        RETURN;
    END

    IF ISNULL(CONVERT(VARCHAR(100), @existing_hash, 2), '') = ISNULL(CONVERT(VARCHAR(100), @response_hash, 2), '')
    BEGIN
        SELECT 'NOCHANGE' AS action_taken;
        RETURN;
    END

    SELECT @old_data_json =
    (
        SELECT *
          FROM dbo.tbl_rto_challen_data
         WHERE row_id = @existing_row_id
           FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
    );

    INSERT INTO dbo.tbl_rto_challen_data_log
    (
        challan_data_row_id, vehicle_row_id, rto_no, challan_no,
        old_data_json, new_data_json, change_type
    )
    VALUES
    (
        @existing_row_id, @vehicle_row_id, @rto_no, @challan_no,
        @old_data_json, @raw_challan_json, 'UPDATE'
    );

    UPDATE dbo.tbl_rto_challen_data
       SET rto_no = @rto_no,
           state = @state,
           challan_date = @challan_date,
           challan_amount = @challan_amount,
           status = @status,
           challan_for = @challan_for,
           accused_type = @accused_type,
           violator_name = @violator_name,
           violator_father_name = @violator_father_name,
           violator_contact_no = @violator_contact_no,
           dl_rc_number = @dl_rc_number,
           investigate_under = @investigate_under,
           long_lat = @long_lat,
           challan_location = @challan_location,
           challan_remark = @challan_remark,
           rto_name = @rto_name,
           owner_name = @owner_name,
           owner_address = @owner_address,
           court_id = @court_id,
           court_status = @court_status,
           court_name = @court_name,
           payment_source = @payment_source,
           payment_date = @payment_date,
           transaction_id = @transaction_id,
           receipt_no = @receipt_no,
           vehicle_class = @vehicle_class,
           vehicle_type = @vehicle_type,
           vehicle_upto = @vehicle_upto,
           permit_upto = @permit_upto,
           chassis_no = @chassis_no,
           engine_no = @engine_no,
           violation_details_json = @violation_details_json,
           raw_challan_json = @raw_challan_json,
           raw_response_json = @raw_response_json,
           response_hash = @response_hash,
           http_response_code = @http_response_code,
           request_id = @request_id,
           client_ref_num = @client_ref_num,
           result_code = @result_code,
           rc_number = @rc_number,
           echallan_count = @echallan_count,
           updatedt = SYSDATETIME()
     WHERE row_id = @existing_row_id;

    SELECT 'UPDATE' AS action_taken;
END
GO
