IF EXISTS (
    SELECT 1
    FROM sys.objects
    WHERE LOWER(name) = LOWER('lgt_sp_UpdateVehicleDocExpireStatus')
      AND type = 'P'
)
BEGIN
    DROP PROCEDURE lgt_sp_UpdateVehicleDocExpireStatus;
END
GO

CREATE PROCEDURE lgt_sp_UpdateVehicleDocExpireStatus
AS
BEGIN
    SET NOCOUNT ON;

    ---------------------------------------------------------
    -- UPDATE EXPIRED / EXPIRING WITHIN 30 DAYS
    ---------------------------------------------------------
    UPDATE VM
    SET
        VM.docexpire = 1,
        VM.doc_expire_info =
        ISNULL(
            STUFF
            (
                (
                    SELECT DISTINCT
                        ', ' + AE.name +
                        CASE
                            WHEN CAST(VD1.validupto AS DATE) < CAST(GETDATE() AS DATE)
                                THEN ' Expired'
                            ELSE ' Expiring Within 30 Days'
                        END
                    FROM tbl_vehicle_documents VD1
                    INNER JOIN tbl_app_list_elm AE
                        ON AE.row_id = VD1.doctype2applist
                    WHERE VD1.rowid2vehiclemstr = VM.row_id
                      AND
                      (
                          CAST(VD1.validupto AS DATE) < CAST(GETDATE() AS DATE)
                          OR
                          CAST(VD1.validupto AS DATE) BETWEEN CAST(GETDATE() AS DATE)
                                                         AND DATEADD(DAY,30,CAST(GETDATE() AS DATE))
                      )
                    FOR XML PATH(''), TYPE
                ).value('.', 'NVARCHAR(MAX)')
            ,1,2,'')
        ,'')

    FROM TBL_VEHICLE_MASTER VM
    WHERE EXISTS
    (
        SELECT 1
        FROM tbl_vehicle_documents VD
        WHERE VD.rowid2vehiclemstr = VM.row_id
          AND
          (
              CAST(VD.validupto AS DATE) < CAST(GETDATE() AS DATE)
              OR
              CAST(VD.validupto AS DATE) BETWEEN CAST(GETDATE() AS DATE)
                                             AND DATEADD(DAY,30,CAST(GETDATE() AS DATE))
          )
    );

    ---------------------------------------------------------
    -- CLEAR WARNING FOR OTHER VEHICLES
    ---------------------------------------------------------
    UPDATE VM
    SET
        VM.docexpire = 0,
        VM.doc_expire_info = NULL
    FROM TBL_VEHICLE_MASTER VM
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM tbl_vehicle_documents VD
        WHERE VD.rowid2vehiclemstr = VM.row_id
          AND
          (
              CAST(VD.validupto AS DATE) < CAST(GETDATE() AS DATE)
              OR
              CAST(VD.validupto AS DATE) BETWEEN CAST(GETDATE() AS DATE)
                                             AND DATEADD(DAY,30,CAST(GETDATE() AS DATE))
          )
    );

END
GO