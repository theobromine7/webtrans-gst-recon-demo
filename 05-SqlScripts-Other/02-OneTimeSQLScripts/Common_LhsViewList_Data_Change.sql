/* 
	Name: Common_LhsViewList_Data_Change.sql
	Date: 03-03-2025
	Purpose: In Old LHS data to be marked as new field 'lhs_type2app_list_elm' added during Fleet LHS screen to 
   updated as REGULAR_LHS (FK from tbl_app_list_elm of LHS_TYPE)	
*/
declare @nRegularLhsTypeRowId int = dbo.rwf_fn_getAppListElmRowId('LHS_TYPE','REGULAR_LHS');

if (@nRegularLhsTypeRowId > -1) begin
	update tbl_lhs_head set lhs_type2app_list_elm = @nRegularLhsTypeRowId;
	print concat('No of rows updated are ', cast(@@rowcount as varchar));
end else
	print 'REGULAR_LHS row id was found as -1 may be LHS_TYPE app list not deployed or element missing';
		
go
