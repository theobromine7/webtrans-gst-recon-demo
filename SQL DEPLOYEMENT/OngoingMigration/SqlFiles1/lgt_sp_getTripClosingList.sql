if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getTripClosingList') and type = 'P')
begin
   drop procedure lgt_sp_getTripClosingList;
end

go 
CREATE PROCEDURE lgt_sp_getTripClosingList --lgt_sp_getTripClosingList '','Open'
    @SearchTerm NVARCHAR(100) = NULL,  -- optional parameter
    @TabChoice varchar(50) 
AS
BEGIN
    SET NOCOUNT ON;

   select t.row_id,
   isnull(t.trip_id, '') as 'Trip Id',
   isnull(t.vehicle_no, '') as 'Vehicle No',
   isnull(t.driver_name, '') as 'Driver',
   isnull(t.trip_status, '') as 'Status',
   isnull(t.createDate, '') as 'Created Date'
   from tbl_trip t
    WHERE                 
  (
        (@TabChoice = 'Closed' 
            and  (t.is_final_close =1)
        )
        OR 
        (@TabChoice = 'Open' 
           and  (t.is_final_close =0)
        )
	 )
	 
	 --and trip_id IS NOT NULL
      AND (
          @SearchTerm IS NULL 
          OR t.vehicle_no LIKE '%' + @SearchTerm + '%'
          OR t.trip_id LIKE '%' + @SearchTerm + '%'
      );
END

