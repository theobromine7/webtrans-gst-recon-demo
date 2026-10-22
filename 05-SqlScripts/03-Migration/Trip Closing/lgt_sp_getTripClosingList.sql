if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getTripClosingList') and type = 'P')
begin
   drop procedure lgt_sp_getTripClosingList;
end

go 
CREATE   PROCEDURE lgt_sp_getTripClosingList -- lgt_sp_getTripClosingList '', 'Open'  
@SearchTerm NVARCHAR(100) = NULL, 
@TabChoice VARCHAR(50) = 'Open'
AS BEGIN     SET NOCOUNT ON;     
SET @SearchTerm = NULLIF(REPLACE(ISNULL(@SearchTerm, ''), '%',

 ''), '');      SELECT     
 t.row_id,         ISNULL(t.trip_id, '') AS [Trip Id],  
 ISNULL(v.rto_no, '') AS [Vehicle No],        
 ISNULL(t.driver_name, '') AS [Driver],     
 CASE             WHEN ISNULL(t.is_final_close, 0) = 1 THEN 'Closed'  
           ELSE 'Open'         END AS [Status],       
		   t.createDate AS [Created Date]   
		   FROM tbl_trip t WITH (NOLOCK)   
		   LEFT JOIN tbl_vehicle_master v WITH (NOLOCK) ON v.row_id = t.vehicle_no 
		   LEFT JOIN TBL_APP_LIST_ELM APL WITH (NOLOCK) ON APL.row_id = V.vehicle_ownership2app_elm   
		   WHERE     
((@TabChoice = 'Closed' AND ISNULL(t.is_final_close, 0) = 1)   
OR (@TabChoice = 'Open' AND ISNULL(t.is_final_close, 0) = 0) )     
AND (             @SearchTerm IS NULL         
OR t.trip_id LIKE '%' + @SearchTerm + '%'       
OR v.rto_no LIKE '%' + @SearchTerm + '%'             OR t.driver_name LIKE '%' + @SearchTerm + '%'         )  
AND APL.elm_ref = 'OWNED'    
ORDER BY t.createDate DESC, t.row_id DESC; 
END 