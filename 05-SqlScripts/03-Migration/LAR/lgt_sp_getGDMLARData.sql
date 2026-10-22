if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getGDMLARData') and type = 'P')
begin
   drop procedure lgt_sp_getGDMLARData;
end

go

          
CREATE proc lgt_sp_getGDMLARData    
(@GDMID varchar(250),    
@isExist int output,    
@DBGDMRowID int output,    
@LHSID int output,    
@LARID int output    
)    
as    
begin    
set @isExist=0    
set @DBGDMRowID=0    
set @LHSID=0    
 set @LARID=0    
select @DBGDMRowID=row_id from TBL_GDM_HEAD with(nolock) where gdm_id= @GDMID    
select top 1 @LHSID=lhs_det2lhs_head from tbl_lhs_det with(nolock) where lhs_gdm2gdm_head=@DBGDMRowID    
if exists (select top 1 row_id from TBL_LAR_HEAD with(nolock) where lar_gdm2gdm=@DBGDMRowID)    
begin    
set @isExist=1;    
select @LARID=row_id from TBL_LAR_HEAD with(nolock) where lar_gdm2gdm=@DBGDMRowID    
end    
end    


