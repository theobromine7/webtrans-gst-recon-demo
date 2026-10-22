if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getgdmlist' and type = 'P')
begin
   drop procedure lgt_sp_getGdmList;
end

go

create procedure lgt_sp_getGdmList
	@nLoginBranch int,
	@sUmbrellaSearchText varchar(30),
	@lIsShowOpenGdmList bit	
	 , @fromDate datetime = null,
 @toDate datetime = null,
     @bIsFromApp bit = null

as
begin
	select top 200
		a.row_id as RowId, a.gdm_id as GdmId, format(a.create_date, 'dd/MM/yyyy') as CreateDate,
		b.name as GdmType, c.name as GdmStatus, d.rto_no as GdmVehicleNo,e.branch_name as ToBranch
	from tbl_gdm_head a, tbl_app_list_elm b, tbl_app_list_elm c, tbl_vehicle_master d,tbl_branch e
	where a.load_type2app_list_elm = b.row_id
	and   a.gdm_status2app_elm = c.row_id
	and   a.gdm_vehicle2vehicle = d.row_id
	and   a.gdm_to_br2branch=e.row_id
	and 	a.gdm_create2branch = @nLoginBranch	
	and   1 = case 
			when (@lIsShowOpenGdmList > 0) and (c.elm_ref  in ('LOADING')) then 1
			when (@lIsShowOpenGdmList < 1) and (c.elm_ref  not in ('LOADING')) then 1
			else 0
		end
	and  1 = case
			when @sUmbrellaSearchText ='%' then 1
			when a.gdm_id like @sUmbrellaSearchText then 1
			when d.rto_no like @sUmbrellaSearchText then 1
			else 0
		end		

		    AND (@bIsFromApp IS NULL OR a.IsFromApp = @bIsFromApp)


		AND (@fromDate IS NULL OR CAST(a.create_date AS DATE) >= CAST(@fromDate AS DATE))
      AND (@toDate IS NULL OR CAST(a.create_date AS DATE) <= CAST(@toDate AS DATE))
	order by a.create_date desc;
end;

go


