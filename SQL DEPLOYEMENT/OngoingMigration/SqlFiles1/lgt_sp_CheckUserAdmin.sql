
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_CheckUserAdmin') and type = 'P')
begin
   drop procedure lgt_sp_CheckUserAdmin;
end

go



create proc lgt_sp_CheckUserAdmin  
@UserId int,  
@IsAdmin int output  
as  
begin  
set @IsAdmin=0;  
select @IsAdmin=isNull(c.def_value,0) from TBL_APP_CONFIG_VAR v, TBL_CONFIG_VAR_ACCESS_CLS c ,  
tbl_user u   
where v.row_id = c.shared_var2app_cfg_var  and v.var_name ='chargesedit'  
and u.user2access_cls =c.shared2access_cls    
and u.row_id =@UserId  
  
end