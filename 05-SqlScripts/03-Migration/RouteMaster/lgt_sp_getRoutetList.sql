if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getRoutetList') and type = 'P')
begin
 drop procedure lgt_sp_getRoutetList;
end
go
create procedure lgt_sp_getRoutetList      
 @FromDate DATE ,                                                                                                                      
    @ToDate DATE, 
 @nLoginBranch INT = 0, 
 @nLoginUser INT = 0, 
 @sUmbrellaSearchText VARCHAR(30),  
 @lIsShowOpenReceiptList BIT      
as      
begin 
 select top 200 
    a.row_id as RowId,
    isnull(a.route_name,'') as [Route Name],  
    --a.length_route,  
    --a.frombr2site,  
    isnull(fromBranch.branch_name ,'') as [From  Branch],
    isnull(toBranch.branch_name,'') as [To Branch]
   , isnull(a.distance,0) as Distance
   , isnull(a.tatdays,0) as [Tat Days]
 
 from  TBL_ROUTE_MASTER
  a 
 left join TBL_BRANCH  fromBranch on a.frombr2site = fromBranch.row_id
 left join TBL_BRANCH toBranch on a.tobr2site = toBranch.row_id
 where 
   (@sUmbrellaSearchText = '%' OR 
    a.route_name like @sUmbrellaSearchText OR
    fromBranch.branch_name like @sUmbrellaSearchText OR
    toBranch.branch_name like @sUmbrellaSearchText 
	
	)
 order by a.row_id desc;      
end;


