

if not exists(select 1 from sys.tables where name = 'tbl_drs_route')
begin
    create table dbo.tbl_drs_route
    (
        row_id int not null constraint PK_tbl_drs_route primary key,
        drs_route2ts_head int not null,
        drs_route2localroute int not null
    );
end
go

if not exists(select 1 from sys.indexes where name = 'IX_tbl_drs_route_drs' and object_id = object_id('dbo.tbl_drs_route'))
begin
    create index IX_tbl_drs_route_drs on dbo.tbl_drs_route(drs_route2ts_head);
end
go

if not exists(select 1 from sys.indexes where name = 'UX_tbl_drs_route_drs_route' and object_id = object_id('dbo.tbl_drs_route'))
begin
    create unique index UX_tbl_drs_route_drs_route on dbo.tbl_drs_route(drs_route2ts_head, drs_route2localroute);
end
go

if not exists(select 1 from sys.sequences where name = 'seq_drs_route')
begin
    --create sequence dbo.seq_drs_route
    --    as int
    --    start with 1
    --    increment by 1;
	EXEC rwf_sp_create_seq_for_table @sTableName = 'tbl_drs_route', @sSeqName   = 'seq_drs_route';
end
go
