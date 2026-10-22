-- lgt_sp_getPartList '','',268436333,268435552,'%',''

if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getVehicalTypeList' and type = 'P')
begin
   drop procedure lgt_sp_getVehicalTypeList;
end

go
create PROCEDURE lgt_sp_getVehicalTypeList (
 @FromDate DATE = null,                                                                                                                        
 @ToDate DATE = null,   
 @nLoginBranch INT,  
 @nLoginUser int , 
 @sUmbrellaSearchText VARCHAR(30) ,   
 @lIsShowOpenReceiptList BIT = null
)
AS
BEGIN

  SELECT TOP 1000 
    vtp.row_id AS RowId,
    isnull(vtp.type_id,'') AS [Vehical Type],
    isnull(vtp.carry_capacity,'') AS [Capacity],
	isnull(vtp.length,'') AS Length,
	isnull(vtp.widht,'') AS Widyth,
	isnull(vtp.height,'') AS Height,
	--isnull(vtp.vehicle_status2app_elm,'') AS [Vehical status],
	isnull(vtp.Make,'') AS Make,
	isnull(vtp.Model,'') AS Model,
	isnull(vtp.no_tyre_in_front,'') AS [Number of tyre in front],
	isnull(vtp.no_tyre_in_rear,'') AS  [Number of tyre in center],
	isnull(vtp.no_tyre_in_centre,'') AS  [Number of tyre in rear]


 FROM TBL_VEHICLE_TYPE vtp

  WHERE (vtp.type_id LIKE '%' + @sUmbrellaSearchText + '%')


  -- Add more OR conditions for other searchable columns if needed
  ORDER BY vtp.row_id DESC;
END;
GO



