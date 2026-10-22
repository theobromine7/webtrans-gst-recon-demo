
   if exists(select 1 from sys.objects where lower(name) = 'USP_VALID_UPTO_DATE_UPDATE_FROM_DLL' and type = 'P')
begin
   drop procedure USP_VALID_UPTO_DATE_UPDATE_FROM_DLL;
end

CREATE procedure USP_VALID_UPTO_DATE_UPDATE_FROM_DLL-- USP_VALID_UPTO_DATE_UPDATE_FROM_DLL 'UPDATE','301009278611','15/02/2024 11:59:00 PM'      
@Type varchar(100)=null,      
@EwayBillNo varchar(100)=null,      
@ValidUpto varchar(100)=null      
as      
if @Type='FETCH'      
begin   
declare @IsUpdatePartB bit=0;     
select @IsUpdatePartB=convert(bit,isnull(def_value,0))   from tbl_app_config_var where var_name='Con_DLL_IsUpdatePartB'  
select ISNULL (@IsUpdatePartB,0)    as def_value  
end      
if @Type='UPDATE'      
begin      
update tbl_EWAYBILLNOS set validUpto=CONVERT(datetime, @ValidUpto, 103),ValidUptoDate=CONVERT(datetime, @ValidUpto, 103) where ewaybillNo=@EwayBillNo      
end