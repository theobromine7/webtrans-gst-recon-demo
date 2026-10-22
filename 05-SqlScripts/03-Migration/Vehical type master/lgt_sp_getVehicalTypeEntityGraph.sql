--exec lgt_sp_getVehicalTypeEntityGraph 268437481
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getVehicalTypeEntityGraph' and type = 'P')
begin
   drop procedure lgt_sp_getVehicalTypeEntityGraph;
end

go
  create PROCEDURE lgt_sp_getVehicalTypeEntityGraph
    @nEntityRowId INT

AS
BEGIN
    -- Fetch part master details
    SELECT 
      t.row_id,
	  t.type_id,
	  t.carry_capacity,
	  t.height,
	  t.length,
	  t.widht,
	  t.Make,
	  t.Model,
	  t.no_tyre_in_front,
	  t.no_tyre_in_rear,
	  t.no_tyre_in_centre,
	  t.year,
	   t.vehicle_status2app_elm as Vehical_Status_Code,
	  (select name from TBL_APP_LIST_ELM with(nolock) where row_id = t.vehicle_status2app_elm) as Vehical_Status_Text,
	  t.createdBy AS CreatedBy_Code,
ISNULL(creBy.login_id, '') AS CreatedBy_Text,

t.updatedBy AS UpdatedBy_Code,
ISNULL(updBy.login_id, '') AS UpdatedBy_Text,
t.created_date,
t.updated_date
	

    FROM TBL_VEHICLE_TYPE t

	   left join tbl_user creBy with (nolock) on creBy.row_id=t.createdBy 
    left join tbl_user updBy with (nolock) on updBy.row_id=t.updatedBy

    WHERE t.row_id = @nEntityRowId;

 
END;
GO








