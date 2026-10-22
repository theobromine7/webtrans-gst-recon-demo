if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetLARDetails') and type = 'P')
begin
   drop procedure lgt_sp_GetLARDetails;
end

go

-- exec lgt_sp_GetLARDetails 300002188
--select * from sys.procedures order by modify_date desc  
  
    
-- exec lgt_sp_GetLARDetails 300003666    
Create PROCEDURE [dbo].[lgt_sp_GetLARDetails]    
@larRowId int    
    
as     
  
    
begin     
select a.row_id LarRowId, a.lar_gdm2gdm GdmRowId, lar_created2bus_acc BusAcc, lar_created2bus_dept BusDept, lar_created2branch CreatedBranch,    
gs.id as Id,gs.EWAYUSER_ID,gs.EWAYPASSWORD, gs.GSTIN, ast.TRASPORTERID, gs.STATEROW_ID, gs.TAXPROEWAYUSER_ID, gs.AdaequareUserID    
 from TBL_LAR_HEAD a   
 inner join tbl_gdm_head g on g.row_id = a.lar_gdm2gdm   
 inner join TBL_BRANCH AS GBR on GBR.row_id = g.gdm_create2branch  
 INNER JOIN TBL_ADDRESS AS GDR ON GDR.row_id = GBR.br_primary_add2address    
 inner join [dbo].[TBL_STATEWISEUSERDATA] AS gs on  gs.STATEROW_ID = GDR.address2state AND gs.company2bus_acc = g.gdm_created2bus_acc      
 inner join TBL_BRANCH AS ABR on ABR.row_id = a.lar_created2branch  
 INNER JOIN TBL_ADDRESS AS ADR ON ADR.row_id = ABR.br_primary_add2address       
 inner join [dbo].[TBL_STATEWISEUSERDATA] AS ast on  ast.STATEROW_ID = ADR.address2state AND ast.company2bus_acc = a.lar_created2bus_acc     
      
   WHERE a.row_id = @larRowId         
    
end
