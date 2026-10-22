--Alter table tbl_bus_cust
--Add address2city Int Null;
--Alter table tbl_bus_cust
--Add address2country Int Null;
--Alter table tbl_bus_cust
--Add address2area Int Null;
--Alter table tbl_bus_cust
--Add address2district Int Null;
--Alter table tbl_bus_cust
--Add address2region Int Null;
--Alter table tbl_bus_cust
--Add address2state Int Null;
--Alter table tbl_bus_cust
--Add line1 varchar(500) Null;
--Alter table tbl_bus_cust
--Add line2 varchar(500) Null;
--Alter table tbl_bus_cust
--Add isshippingaddress bit Null;
--Alter table tbl_bus_cust
--Add contract2app_list int Null;
--Alter table tbl_bus_cust
--Add currency2app_list int Null;
--Alter table tbl_bus_cust
--Add paymentterms varchar(500) Null;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_bus_cust', @ColumnName = 'address2city',      @DataType = 'int',           @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_bus_cust', @ColumnName = 'address2country',   @DataType = 'int',           @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_bus_cust', @ColumnName = 'address2area',      @DataType = 'int',           @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_bus_cust', @ColumnName = 'address2district',  @DataType = 'int',           @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_bus_cust', @ColumnName = 'address2region',    @DataType = 'int',           @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_bus_cust', @ColumnName = 'address2state',     @DataType = 'int',           @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_bus_cust', @ColumnName = 'line1',              @DataType = 'varchar(500)',  @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_bus_cust', @ColumnName = 'line2',              @DataType = 'varchar(500)',  @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_bus_cust', @ColumnName = 'isshippingaddress',  @DataType = 'bit',           @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_bus_cust', @ColumnName = 'contract2app_list',  @DataType = 'int',           @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_bus_cust', @ColumnName = 'currency2app_list',  @DataType = 'int',           @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_bus_cust', @ColumnName = 'paymentterms',       @DataType = 'varchar(500)',  @IsNullable = 1;


insert into TBL_APP_LIST_ELM(row_id, name, pos,elm_ref, is_default, active, list_elm2app_list,statname,createdate,updatedate,IsNOnGSTItem)
values
(999539069,'Internal',1,'INTERNAL',0,1,998435594,null,SYSDATETIME(),null,null),
(999539070,'External',2,'EXTERNAL',0,1,998435594,null,SYSDATETIME(),null,null),
(999539071,'USD',3,'USD',0,1,998435595,null,SYSDATETIME(),null,null),
(999539072,'Kwacha',4,'KWACHA',0,1,998435595,null,SYSDATETIME(),null,null),
(999539073,'Rands',4,'RANDS',0,1,998435595,null,SYSDATETIME(),null,null);

insert into TBL_APP_LIST(row_id, name, list_ref, createdate,updatedate)
values
(998435594,'ContractTypeParty','CONTRACTTYPEPARTY',sysdatetime(),null),
(998435595,'Currency','CURRENCY',sysdatetime(),null)