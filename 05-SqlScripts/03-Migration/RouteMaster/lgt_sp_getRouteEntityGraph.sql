
  --       lgt_sp_getRouteEntityGraph @nEntityRowId = 2120


      if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getRouteEntityGraph') and type = 'P')
begin
   drop procedure lgt_sp_getRouteEntityGraph;
end

go
   create PROCEDURE lgt_sp_getRouteEntityGraph(  
    @nEntityRowId INT  
)  
AS  
BEGIN  
    -- Fetch route master details  
    SELECT   
        a.row_id,   
        a.route_id,   
        a.route_name,   
        a.length_route,   
        a.frombr2site AS FromBranch_Code,  
        (SELECT branch_name FROM tbl_branch WHERE row_id = a.frombr2site) AS FromBranch_Text,  
        a.tobr2site AS ToBranch_Code,  
        (SELECT branch_name FROM tbl_branch WHERE row_id = a.tobr2site) AS ToBranch_Text,  
        a.frombr2area AS FromArea_Code,  
        (SELECT name FROM tbl_area WHERE row_id = a.frombr2area) AS FromArea_Text,  
        a.tobr2area AS ToArea_Code,  
        (SELECT name FROM tbl_area WHERE row_id = a.tobr2area) AS ToArea_Text,  
        a.chkwtlose,  
        a.wtlose_per,  
        CAST(a.arrival_time AS VARCHAR(5)) AS ArrivalTime,  
        CAST(a.departure_time AS VARCHAR(5)) AS DepartureTime
		,isnull(a.distance,0) as distance ,
		isnull(a.tatdays,0) as tatdays,
		a.late_penalty_amount,
		a.driver_penalty_per_km

    FROM tbl_route_master a  
    WHERE a.row_id = @nEntityRowId;  
  
    -- Fetch route details  
    SELECT   
         
        b.row_id ,  
        b.sequenceid ,  
        b.dist_km ,  
        b.visitingbr2site AS VisitingBranchToSite_Code,  
        (SELECT branch_name FROM tbl_branch WHERE row_id = b.visitingbr2site) AS VisitingBranchToSite_Text,  
        b.visitingbr2area AS VisitingArea_Code,  
        (SELECT name FROM tbl_area WHERE row_id = b.visitingbr2area) AS VisitingArea_Text,  
        b.routedetails2routehead AS RouteDetails2RouteHead  
   -- FROM tbl_route_master a  
    FROM tbl_route_details b   
    WHERE b.routedetails2routehead = @nEntityRowId;  

	  SELECT            
        rc.row_id,  
		--rc.route_charg2route_head AS RouteChargToChargHead,
		rc.route_charg2charg_head,
		rc.route_charg2charg_head AS RouteChargToChargHead_Code,  
        (SELECT title FROM TBL_CHRG_HEAD WHERE row_id = rc.route_charg2charg_head) AS RouteChargToChargHead_Text,  
        rc.amount_1,
		rc.amount_2
 
   FROM tbl_route_charges rc
    WHERE rc.route_charg2route_head = @nEntityRowId;  
END;  

