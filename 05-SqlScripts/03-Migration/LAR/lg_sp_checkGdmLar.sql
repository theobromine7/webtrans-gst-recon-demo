if exists(select 1 from sys.objects where lower(name) = lower('lg_sp_checkGdmLar') and type = 'P')
begin
   drop procedure lg_sp_checkGdmLar;
end

go

          
      
                
create proc lg_sp_checkGdmLar
(@GDMRowID int,@IsOk int output)
as 
begin
set @IsOk=0;   
if not exists (select top 1 row_id from TBL_LAR_HEAD where lar_gdm2gdm=@GDMRowID)
begin
set @IsOk=1;
end
end
go


