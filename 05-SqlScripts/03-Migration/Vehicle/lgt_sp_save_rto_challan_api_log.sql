IF OBJECT_ID('dbo.lgt_sp_save_rto_challan_api_log', 'P') IS NULL
BEGIN
    EXEC('CREATE PROCEDURE dbo.lgt_sp_save_rto_challan_api_log AS BEGIN SET NOCOUNT ON; END');
END
GO

create or ALTER PROCEDURE dbo.lgt_sp_save_rto_challan_api_log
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