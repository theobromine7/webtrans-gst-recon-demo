if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetLARDetails') and type = 'P')
begin
   drop procedure lgt_sp_GetLARDetails;
end

go

-- exec lgt_sp_GetLARDetails 300002188
create Proc lgt_sp_GetLARDetails
@larRowId int

as 

begin 
select a.row_id LarRowId, a.lar_gdm2gdm GdmRowId, lar_created2bus_acc BusAcc, lar_created2bus_dept BusDept, lar_created2branch CreatedBranch,
swud.id as Id,EWAYUSER_ID,EWAYPASSWORD,	GSTIN,	TRASPORTERID,	STATEROW_ID,	TAXPROEWAYUSER_ID,	AdaequareUserID
	from TBL_LAR_HEAD a
	inner join TBL_BRANCH AS BR on br.row_id = a.lar_created2branch
	INNER JOIN TBL_ADDRESS AS ADR ON ADR.row_id = BR.br_primary_add2address   
	inner join [dbo].[TBL_STATEWISEUSERDATA] AS SWUD on  SWUD.STATEROW_ID = ADR.address2state AND SWUD.company2bus_acc = a.lar_created2bus_acc  
	 
   WHERE a.row_id = @larRowId     

end


