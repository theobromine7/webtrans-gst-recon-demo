 
if exists (select 1 from sys.all_objects where lower(name) = lower('Usp_SaveLHSRouteSeq') and type = 'P')
	drop procedure Usp_SaveLHSRouteSeq;

go			 
 create proc Usp_SaveLHSRouteSeq  
		 @nLhsrow as int,
		 @nLhsfrom as int,
		 @nLhsTo as int
 as 

 begin

	declare @nISRouteComp int
		= (select cast(def_value as int) from tbl_app_config_var where upper(var_name) = 'ISROUTECOMP' );

	 if isnull(@nISRouteComp ,0) =1 
	begin 
		declare @routerowid as int =0
			
		 declare @tmpLhs_routeseq as table(row_id int identity(1,1)
			,linked_dt datetime,	seq_no int, lhs_route2lhs_head	int,lhs_route_add2branch int,
			lhs_via_br_2branches int, distance float	,isfinalbr int)
		 

			insert into @tmpLhs_routeseq
		    select   getdate(), sequenceid ,  @nLhsrow, @nlhsfrom, visitingbr2site,dist_km,0 from tbl_route_Details d,
			 tbl_route_master m where m.row_id = d.routedetails2routehead and m.frombr2site =@nlhsfrom
			 and m.tobr2site = @nlhsto 

			 declare @totcnt as int = isnull((select count(*) from @tmpLhs_routeseq),0)
			 if @totcnt >0 
			 begin
				 select @routerowid =  offset from tbl_rowids  with (updlock) where tbl_id = 125                                                                                             
				update tbl_rowids  set offset = offset +1+@totcnt  where tbl_id = 125                                         
				select @routerowid = POWER(2,28)*1 + isnull(@routerowid,1)   
		 

				 insert into tbl_lhs_route_seq 
				 (row_id	,linked_dt,	seq_no, lhs_route2lhs_head	,lhs_route_add2branch,	lhs_via_br_2branches, distance	,isfinalbr)
					 select @routerowid +row_id, linked_dt,	seq_no, lhs_route2lhs_head	,
						lhs_route_add2branch,	lhs_via_br_2branches, distance	,isfinalbr
						from @tmpLhs_routeseq
			end
				--select 'tbl_lhs_route_seq',* from tbl_lhs_route_seq where lhs_route2lhs_head = 11
		end

 end
 go
