/* Vehicle profitability static-rate master
   Uses the existing Tools API execute-SP flow. Rates are versioned by effective date
   and can be enabled/disabled without changing operational expense transactions. */
IF OBJECT_ID(N'dbo.TBL_VEHICLE_PROFITABILITY_RATE_CONFIG', N'U') IS NOT NULL AND OBJECT_ID(N'dbo.TBL_VEHICLE_INDIRECT_EXPENSE_RATE_CONFIG', N'U') IS NULL
    EXEC sys.sp_rename N'dbo.TBL_VEHICLE_PROFITABILITY_RATE_CONFIG', N'TBL_VEHICLE_INDIRECT_EXPENSE_RATE_CONFIG';
GO

IF OBJECT_ID(N'dbo.TBL_VEHICLE_INDIRECT_EXPENSE_RATE_CONFIG', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.TBL_VEHICLE_INDIRECT_EXPENSE_RATE_CONFIG
    (
        row_id bigint IDENTITY(1,1) NOT NULL CONSTRAINT PK_TBL_VEHICLE_INDIRECT_EXPENSE_RATE_CONFIG PRIMARY KEY,
        rate_code varchar(60) NOT NULL,
        expense_head varchar(150) NOT NULL,
        allocation_basis varchar(30) NOT NULL,
        rate_amount decimal(18,4) NULL,
        rate_unit varchar(40) NOT NULL,
        reason varchar(500) NULL,
        is_active bit NOT NULL CONSTRAINT DF_VP_RATE_CONFIG_ACTIVE DEFAULT(1),
        effective_from date NOT NULL CONSTRAINT DF_VP_RATE_CONFIG_FROM DEFAULT(CONVERT(date,GETDATE())),
        effective_to date NULL,
        created_date datetime2(0) NOT NULL CONSTRAINT DF_VP_RATE_CONFIG_CREATED DEFAULT(SYSDATETIME()),
        updated_date datetime2(0) NULL,
        CONSTRAINT UQ_VEHICLE_INDIRECT_EXPENSE_CODE_FROM UNIQUE(rate_code,effective_from),
        CONSTRAINT CK_VP_RATE_CONFIG_BASIS CHECK(allocation_basis IN('km','day','duty-day','operating-day','day-or-km')),
        CONSTRAINT CK_VP_RATE_CONFIG_DATES CHECK(effective_to IS NULL OR effective_to>=effective_from),
        CONSTRAINT CK_VP_RATE_CONFIG_AMOUNT CHECK(rate_amount IS NULL OR rate_amount>=0)
    );
    CREATE INDEX IX_VEHICLE_INDIRECT_EXPENSE_ACTIVE ON dbo.TBL_VEHICLE_INDIRECT_EXPENSE_RATE_CONFIG(is_active,effective_from,effective_to);
END;
GO

CREATE OR ALTER PROCEDURE dbo.lgt_sp_vehicle_indirect_expense_rate_config
    @Action varchar(10),
    @RateJson nvarchar(max)=NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF @Action='GET'
    BEGIN
        SELECT row_id,rate_code,expense_head,allocation_basis,basis_label=CASE allocation_basis WHEN 'km' THEN 'Per kilometre' WHEN 'day' THEN 'Per calendar day' WHEN 'duty-day' THEN 'Per duty day' WHEN 'operating-day' THEN 'Per operating day' ELSE 'Per day or kilometre' END,rate_amount,rate_unit,reason,is_active,effective_from,effective_to
        FROM dbo.TBL_VEHICLE_INDIRECT_EXPENSE_RATE_CONFIG
        WHERE is_active=1 AND effective_from<=CONVERT(date,GETDATE()) AND (effective_to IS NULL OR effective_to>=CONVERT(date,GETDATE()))
        ORDER BY row_id;
        RETURN;
    END;
    IF @Action='SAVE'
    BEGIN
        IF ISJSON(@RateJson)<>1 THROW 51001,'RateJson must be valid JSON.',1;
        MERGE dbo.TBL_VEHICLE_INDIRECT_EXPENSE_RATE_CONFIG AS target
        USING (SELECT rate_code,expense_head,allocation_basis,rate_amount,rate_unit,reason,is_active,effective_from,effective_to FROM OPENJSON(@RateJson) WITH(rate_code varchar(60),expense_head varchar(150),allocation_basis varchar(30),rate_amount decimal(18,4),rate_unit varchar(40),reason varchar(500),is_active bit,effective_from date,effective_to date)) AS source
        ON target.rate_code=source.rate_code AND target.effective_from=source.effective_from
        WHEN MATCHED THEN UPDATE SET expense_head=source.expense_head,allocation_basis=source.allocation_basis,rate_amount=source.rate_amount,rate_unit=source.rate_unit,reason=source.reason,is_active=source.is_active,effective_to=source.effective_to,updated_date=SYSDATETIME()
        WHEN NOT MATCHED THEN INSERT(rate_code,expense_head,allocation_basis,rate_amount,rate_unit,reason,is_active,effective_from,effective_to) VALUES(source.rate_code,source.expense_head,source.allocation_basis,source.rate_amount,source.rate_unit,source.reason,source.is_active,source.effective_from,source.effective_to);
        SELECT CAST(1 AS bit) AS saved;
    END
END;
GO

/* Backward-compatible API name for existing callers. */
CREATE OR ALTER PROCEDURE dbo.lgt_sp_vehicle_profitability_rate_config
    @Action varchar(10), @RateJson nvarchar(max)=NULL
AS
BEGIN
    EXEC dbo.lgt_sp_vehicle_indirect_expense_rate_config @Action=@Action,@RateJson=@RateJson;
END;
GO
