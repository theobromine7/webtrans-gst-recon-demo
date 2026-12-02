if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_CheckHoBranch') and type = 'P')
begin
   drop procedure lgt_sp_CheckHoBranch;
end

go
 lgt_sp_CheckHoBranch 268436359

CREATE proc lgt_sp_CheckHoBranch      
@LoginBranchId int,      
@BiilingStateId int output,      
@BiilingStateName varchar(200) output      
as      
begin      
declare @HoBranchId int,@BSID int,@statname varchar(200);      
set @statname='';    
select @HoBranchId=def_value from TBL_APP_CONFIG_VAR with(nolock) WHERE var_name like '%Ho_Branch_row_id'      
if @HoBranchId=@LoginBranchId      
begin      
set @BSID=0;      
end      
else      
begin      
select @BSID=ISNULL(a.address2state,0) from TBL_BRANCH b with(nolock) inner join TBL_ADDRESS a with(nolock) on b.br_primary_add2address=a.row_id      
where b.row_id=@LoginBranchId      
      
end      
 if  @BSID <> 0    
 begin    
 select @statname=state_name from TBL_STATE with(nolock) where row_id=@BSID    
 end    
set @BiilingStateId=@BSID      
set @BiilingStateName=@statname     
      
end