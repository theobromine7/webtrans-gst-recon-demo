 if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectToLocationSalesContract') and type = 'P')
begin
 drop procedure lgt_sp_SelectToLocationSalesContract;
end
go 
  -- lgt_sp_SelectToLocationSalesContract 6000,'%','%%','','Area_To_Branches'
create procedure lgt_sp_SelectToLocationSalesContract    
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
	  If (@sGeoScope = 'City_Zone_To_City_Zone')
    begin
        select top (@nTopRows) 
               zone.row_id As Code, 
               zone.Title As Text
        From   tbl_city_zone_head zone
        where  (zone.Title LIKE '%' + @sUserSearchText + '%' OR @sUserSearchText = '%%')
        ORDER BY zone.Title  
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
 If (@sGeoScope = 'City_To_City')
    begin
        select top (@nTopRows) 
               city.row_id As Code, 
               city.city_name As Text
        From   TBL_CITY city
        where  (city.city_name LIKE '%' + @sUserSearchText + '%' OR @sUserSearchText = '%%')
        order by city.city_name  
		End
		ELSE IF (@sGeoScope = 'City_To_Airport')
      begin
    select top (@nTopRows)
           branch.row_id AS Code,
           branch.branch_name AS Text
    From TBL_BRANCH branch
    where branch.branch_type2app_elm = 168435525
      And (branch.branch_name LIKE '%' + @sUserSearchText + '%' OR @sUserSearchText = '%%')
    order by branch.branch_name;
    End
		else if (@sGeoScope = 'Airport_To_Airport')
		begin
		select top (@nTopRows)
		branch.row_id as Code,
		branch.branch_name as Text
		from TBL_BRANCH branch
		where branch.branch_name like '%' + @sUserSearchText + '%' or @sUserSearchText = '%%'
		order by branch.branch_name
		End
		else if(@sGeoScope = 'Airport_To_pincode')
		begin
		select top (@nTopRows) 
		Min(area.row_id) as Code,
		area.pincode as Text
		from TBL_AREA area
		where (area.pincode like '%' + @sUserSearchText + '%' or @sUserSearchText = '%%')
		group by area.pincode
		order by area.pincode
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
		else if (@sGeoScope = 'Pincode_to_Airport')
		begin
		Declare @BranchTypeId Int = 168435525;
		 select top(@nTopRows)
		 branch.row_id as Code,
		 branch.branch_name as Text
		 from tbl_branch branch
		 where branch.branch_type2app_elm = @BranchTypeId 
		 and (branch.branch_name like '%' + @sUserSearchText + '%' or @sUserSearchText = '%%')
		 order by branch.branch_name
		 End
      else if (@sGeoScope = 'Airport_to_City')
    begin
        select top (@nTopRows)
               city.row_id AS Code,
               city.city_name AS Text
        from   TBL_CITY city
        where  (city.city_name LIKE '%' + @sUserSearchText + '%' OR @sUserSearchText = '%%')
        order by city.city_name;
    End
	else if (@sGeoScope = 'City_Zone_To_City')
 begin
    select top (@nTopRows) 
           city.row_id AS Code, 
           city.city_name AS Text
    from   TBL_CITY city
    where  (city.city_name LIKE '%' + @sUserSearchText + '%' OR @sUserSearchText = '%%')
    order by city.city_name;  
 End
 Else if (@sGeoScope = 'City_To_City_Zone')
 Begin
     select top (@nTopRows)
            zone.row_id AS Code,
            zone.Title AS Text
     From   tbl_city_zone_head zone
     Where  (zone.Title LIKE '%' + @sUserSearchText + '%' OR @sUserSearchText = '%%')
     order by zone.Title;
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
			else if (@sGeoScope = 'Area_To_Branches')
		begin
		select top (@nTopRows)
		branch.row_id as Code,
		branch.branch_name as Text
		from TBL_BRANCH branch
		where (branch.branch_name like '%' + @sUserSearchText + '%' or @sUserSearchText = '%%')
		order by branch.branch_name
		End
		else if (@sGeoScope = 'Branch To Areas')
		begin
		select top (@nTopRows)
		area.row_id as Code,
		area.name as Text
		from TBL_AREA area
		where (area.name like '%' + @sUserSearchText + '%' or @sUserSearchText = '%%')
		order by area.name
		End
		else if (@sGeoScope = 'Branch To Branches')
		begin
		select top (@nTopRows)
		branch.row_id as Code,
		branch.branch_name as Text
		from TBL_BRANCH branch
		where (branch.branch_name like '%' + @sUserSearchText + '%' or @sUserSearchText = '%%')
		order by branch.branch_name
		End
		else if (@sGeoScope = 'Branch To Regions')
		begin
		select top (@nTopRows)
		region.row_id as Code,
		region.regionname as Text
		from TBL_REGION region
		where (region.regionname like '%' + @sUserSearchText + '%' or @sUserSearchText = '%%')
		order by region.regionname
		End
		else if (@sGeoScope = 'Region To Branches')
		begin
		select top (@nTopRows)
		branch.row_id as Code,
		branch.branch_name as Text
		from TBL_BRANCH branch
		where (branch.branch_name like '%' + @sUserSearchText + '%' or @sUserSearchText = '%%')
		order by branch.branch_name
		End
		else if (@sGeoScope = 'Region_To_City')
		begin
		select top (@nTopRows) 
           city.row_id AS Code, 
           city.city_name AS Text
    from   TBL_CITY city
    where  (city.city_name LIKE '%' + @sUserSearchText + '%' OR @sUserSearchText = '%%')
    order by city.city_name;
		End
		else if (@sGeoScope = 'Branch_To_City')
		begin
		select top (@nTopRows) 
           city.row_id AS Code, 
           city.city_name AS Text
    from   TBL_CITY city
    where  (city.city_name LIKE '%' + @sUserSearchText + '%' OR @sUserSearchText = '%%')
    order by city.city_name;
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