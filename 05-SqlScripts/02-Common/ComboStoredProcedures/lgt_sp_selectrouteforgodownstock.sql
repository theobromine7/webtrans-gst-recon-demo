if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_selectrouteforgodownstock' and type = 'P')
begin
   drop procedure lgt_sp_selectrouteforgodownstock;
end
go

-- exec lgt_sp_selectrouteforgodownstock '%','',100,'','100001077,100001756'
create procedure lgt_sp_selectrouteforgodownstock  
    @sUserSearchText     VARCHAR(30),  
    @sUmbrellaSearchText VARCHAR(30),  
    @nTopRows            INT,  
    @sExcludeRowIds      VARCHAR(2000),  
    @sBranchRowIds       VARCHAR(MAX) = ''  
as  
begin  
    declare @aBranches table (branch_row_id int primary key);  

    if (isnull(@sBranchRowIds, '') <> '')  
    begin  
        insert into @aBranches (branch_row_id)  
        select cast(val as int)  
        from dbo.fn_String_To_Table(@sBranchRowIds, ',', 1);  
    end  

    ;with routes as
    (
        select top (@nTopRows)  
            rt.row_id as Code,  
            rt.local_route_name as Text  
        from TBL_LOCAL_ROUTE rt  
        where (@sUserSearchText = '%' or rt.local_route_name like '%' + @sUserSearchText + '%')  
          and  
          (  
              not exists (select 1 from @aBranches)  
              or rt.branch2branch in (select branch_row_id from @aBranches)  
          )  
        order by rt.local_route_name desc
    )
    select Code, Text, 0 as sort_order
    from (select -2 as Code, 'Unassign' as Text) u

    union all

    select Code, Text, 1 as sort_order
    from routes

    order by sort_order, Text desc;
end;
GO