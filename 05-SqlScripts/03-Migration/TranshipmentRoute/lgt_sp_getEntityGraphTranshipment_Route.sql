
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraphTranshipment_Route') and type = 'P')
begin
 drop procedure lgt_sp_getEntityGraphTranshipment_Route;
end
go

--    lgt_sp_getEntityGraphTranshipment_Route 1

CREATE PROCEDURE lgt_sp_getEntityGraphTranshipment_Route
(
    @nEntityRowId INT 
)

AS
BEGIN
    SELECT
      gdmmstr.row_id,	
	  gdmmstr.gdm_from_branch_id AS GdmFromBranch_Code,
	  (SELECT fmb.branch_name FROM TBL_BRANCH fmb WITH (NOLOCK) WHERE fmb.row_id =  gdmmstr.gdm_from_branch_id) AS GdmFromBranch_Text,
	  gdmmstr.gdm_to_branch_id AS GdmToBranch_Code,
	  (SELECT tmb.branch_name FROM TBL_BRANCH tmb WITH (NOLOCK) WHERE tmb.row_id =  gdmmstr.gdm_to_branch_id) AS GdmToBranch_Text	 

   FROM
      tbl_route_file_gdm_master gdmmstr WITH (NOLOCK) 

   WHERE
        gdmmstr.row_id = @nEntityRowId;

		Select 
		det.row_id,
		det.route_file_gdm_master_id,
		det.to_allowed_station_branch_id AS ToAllowedStationBranchId_Code,
	   (SELECT t.branch_name FROM TBL_BRANCH t WITH (NOLOCK) WHERE t.row_id =  det.to_allowed_station_branch_id) AS ToAllowedStationBranchId_Text,
	   det.create_date,
	   	det.created_by AS CreatedBy_Code,
	   (SELECT usr.login_id FROM TBL_USER usr WITH (NOLOCK) WHERE usr.row_id =  det.created_by) AS CreatedBy_Text
	   
	FROM tbl_route_file_detail det WITH (NOLOCK) 

		where det.route_file_gdm_master_id = @nEntityRowId;

END












