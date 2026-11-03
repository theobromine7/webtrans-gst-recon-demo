SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.lgt_sp_without_tbl_tables
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF OBJECT_ID(N'dbo.vw_lgt_constants') IS NULL
    BEGIN
        EXEC sys.sp_executesql N'
        CREATE VIEW dbo.vw_lgt_constants
        AS
        SELECT
            dr_elm           = CONVERT(int,268435687),
            cr_elm           = CONVERT(int,268435634),
            ref_new          = CONVERT(int,268435682),
            ref_against      = CONVERT(int,268435683),
            ref_onaccount    = CONVERT(int,268435684),
            paymode_cash     = CONVERT(int,268435632),
            status_active    = CONVERT(int,268435647),
            bus_acc_default  = CONVERT(int,268435457),
            bus_dept_default = CONVERT(int,268435502);';
    END
    ELSE IF OBJECT_ID(N'dbo.vw_lgt_constants',N'V') IS NULL
    BEGIN
        THROW 51001,
              'dbo.vw_lgt_constants already exists but is not a view. Rename or remove the conflicting object first.',
              1;
    END;

    SELECT name,type_desc
    FROM sys.objects
    WHERE object_id=OBJECT_ID(N'dbo.vw_lgt_constants',N'V');
END;
GO

EXEC dbo.lgt_sp_without_tbl_tables;
GO
