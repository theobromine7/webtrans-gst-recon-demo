 if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectFromLocationSalesContract') and type = 'P')
begin
 drop procedure lgt_sp_SelectFromLocationSalesContract;
end
go   
  -- lgt_sp_SelectFromLocationSalesContract 500,'%','%%','','Area_To_Branches'

  CREATE procedure lgt_sp_SelectFromLocationSalesContract    
(                    
 @nTopRows int,                    
 @sUserSearchText varchar(30),                    
 @sUmbrellaSearchText varchar(30),                    
 @sExcludeRowIds varchar(2000),
 @sGeoScope varchar(50) = NULL
 -- @sLoginBranchRowId int                 
)                    
as                        
begin 
try                        
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                    
      declare @customer_type2app_elm int;    
 If (@sGeoScope = 'City_To_City')
    begin
        select top (@nTopRows) 
               city.row_id As Code, 
               city.city_name As Text
        From   TBL_CITY city
        where  (city.city_name LIKE '%' + @sUserSearchText + '%' OR @sUserSearchText = '%%')
        ORDER BY city.city_name  
		End
		If (@sGeoScope = 'City_Zone_To_City_Zone')
    begin
        select top (@nTopRows) 
               zone.row_id As Code, 
               zone.Title As Text
        From   tbl_city_zone_head zone
        where  (zone.Title LIKE '%' + @sUserSearchText + '%' OR @sUserSearchText = '%%')
        ORDER BY zone.Title  
		End
		else if(@sGeoScope = 'State_To_State')
		begin
		select top (@nTopRows)
		state.row_id as Code,
		state.state_name as Text
		from TBL_STATE state
		where (state.state_name like '%' + @sUserSearchText + '%' or @sUserSearchText = '%%')
		order by state.state_name
		End
		else if(@sGeoScope = 'City_To_Airport')
        begin
            select top (@nTopRows)
                   city.row_id AS Code,
                   city.city_name AS Text
            from TBL_CITY city
            where (city.city_name LIKE '%' + @sUserSearchText + '%' OR @sUserSearchText = '%%')
			order by city.city_name;
        End
		else if(@sGeoScope = 'Pincode_to_Pincode')
        begin
            select top (@nTopRows) 
		area.pincode as Code,
		area.pincode as Text
		from TBL_AREA area
		where (area.pincode like '%' + @sUserSearchText + '%' or @sUserSearchText = '%%')
		group by area.pincode
		order by area.pincode
        End
		else if(@sGeoScope = 'Pincode_to_Airport')
		begin
		select top (@nTopRows) 
		area.pincode as Code,
		area.pincode as Text
		from TBL_AREA area
		where (area.pincode like '%' + @sUserSearchText + '%' or @sUserSearchText = '%%')
		group by area.pincode
		order by area.pincode
		End
		else if (@sGeoScope = 'Zone_To_Zone')
		begin
		select top (@nTopRows)
		region.row_id as Code,
		region.Title as Text
		from tbl_region_head region
		where (region.Title like '%' + @sUserSearchText + '%' or @sUserSearchText = '%%')
		order by region.Title
		End
		else if (@sGeoScope = 'Airport_To_Airport')
		begin
		Declare @BranchTypeId int = 168435525;
		--Set @BranchTypeId = Case 
  --                         When @sGeoScope = 'AIRPORT_TO_AIRPORT' then 168435525
		--				   End;
		select top (@nTopRows)
		branch.row_id as Code,
		branch.branch_name as Text
		from TBL_BRANCH branch
		where branch.branch_type2app_elm = @BranchTypeId 
		and (branch.branch_name like '%' + @sUserSearchText + '%' or @sUserSearchText = '%%')
		order by branch.branch_name
		End
		ELSE IF (@sGeoScope = 'Airport_to_City')
    BEGIN
        SELECT TOP (@nTopRows)
               branch.row_id AS Code,
               branch.branch_name AS Text
        FROM   TBL_BRANCH branch
        WHERE  branch.branch_name LIKE '%' + @sUserSearchText + '%' OR @sUserSearchText = '%%'
        ORDER BY branch.branch_name;
    END
	 else if (@sGeoScope = 'Airport_To_pincode')
begin
    select top (@nTopRows)
           branch.row_id as Code,
           branch.branch_name as Text
    from   TBL_BRANCH branch
    where branch.branch_name like '%' + @sUserSearchText + '%' or @sUserSearchText = '%%'
    order by branch.branch_name;
end
ELSE IF (@sGeoScope = 'City_Zone_To_City')
 BEGIN
    SELECT TOP (@nTopRows) 
           zone.row_id AS Code, 
           zone.Title AS Text
    FROM   tbl_city_zone_head zone
    WHERE  (zone.Title LIKE '%' + @sUserSearchText + '%' OR @sUserSearchText = '%%')
    ORDER BY zone.Title;  
 END
 ELSE IF (@sGeoScope = 'City_To_City_Zone')
 BEGIN
     SELECT TOP (@nTopRows)
            city.row_id AS Code,
            city.city_name AS Text
     FROM   TBL_CITY city
     WHERE  (city.city_name LIKE '%' + @sUserSearchText + '%' OR @sUserSearchText = '%%')
     ORDER BY city.city_name;
 END
 else if(@sGeoScope = 'Area_To_Branches')
        begin
            select top (@nTopRows)
                   area.row_id AS Code,
                   area.name AS Text
            from TBL_AREA area
            where (area.name LIKE '%' + @sUserSearchText + '%' OR @sUserSearchText = '%%')
			order by area.name;
        End
		else if(@sGeoScope = 'Branch To Areas')
        begin
            select top (@nTopRows)
                   branch.row_id AS Code,
                   branch.branch_name AS Text
            from TBL_BRANCH branch
            where (branch.branch_name LIKE '%' + @sUserSearchText + '%' OR @sUserSearchText = '%%')
			order by branch.branch_name;
        End
		else if(@sGeoScope = 'Branch To Branches')
        begin
            select top (@nTopRows)
                   branch.row_id AS Code,
                   branch.branch_name AS Text
            from TBL_BRANCH branch
            where (branch.branch_name LIKE '%' + @sUserSearchText + '%' OR @sUserSearchText = '%%')
			order by branch.branch_name;
        End
		else if(@sGeoScope = 'Branch To Regions')
        begin
            select top (@nTopRows)
                   branch.row_id AS Code,
                   branch.branch_name AS Text
            from TBL_BRANCH branch
            where (branch.branch_name LIKE '%' + @sUserSearchText + '%' OR @sUserSearchText = '%%')
			order by branch.branch_name;
        End
		else if(@sGeoScope = 'Region To Branches')
        begin
            select top (@nTopRows)
                   region.row_id AS Code,
                   region.regionname AS Text
            from TBL_REGION region
            where (region.regionname LIKE '%' + @sUserSearchText + '%' OR @sUserSearchText = '%%')
			order by region.regionname;
        End
		If (@sGeoScope = 'Region_To_City')
    begin
        select top (@nTopRows)
                   region.row_id AS Code,
                   region.regionname AS Text
            from TBL_REGION region
            where (region.regionname LIKE '%' + @sUserSearchText + '%' OR @sUserSearchText = '%%')
			order by region.regionname;
		End
		If (@sGeoScope = 'Branch_To_City')
    begin
        select top (@nTopRows)
                   branch.row_id AS Code,
                   branch.branch_name AS Text
            from TBL_BRANCH branch
            where (branch.branch_name LIKE '%' + @sUserSearchText + '%' OR @sUserSearchText = '%%')
			order by branch.branch_name;
		End
goto Normal_Exit;                    
                    
Custom_Error_Exit:                    
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                    
                    
Normal_Exit:                    
                    
end try                        
begin catch                         
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                    
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                    
end catch;