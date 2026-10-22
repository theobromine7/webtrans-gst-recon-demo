if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetChallenHeadNumber') and type = 'P')
begin
   drop procedure lgt_sp_GetChallenHeadNumber;
end

go
  
--DECLARE @get VARCHAR(20);      
      
--EXEC lgt_sp_GetChallenHeadNumber      
--  268435724,      
-- @get output      
      
--SELECT @get      
--lgt_sp_GetChallenHeadNumber 268435724                    
CREATE proc [dbo].[lgt_sp_GetChallenHeadNumber]                    
@LoginBrachID int,@ChallenHeadNumber varchar(15) output                  
as                    
begin                    
Declare  @serlen varchar(20), @BranchWise varchar(20),@InvNum varchar(20)                    
--set @LoginBrachID=268435724                    
select @serlen=isnull(def_value,11) from tbl_app_config_var with(nolock) where var_name = 'SERIES_LENGTH'                    
                    
select @BranchWise=ISNULL(ISNULL(def_value,0),0) from TBL_APP_CONFIG_VAR with(nolock) where var_name='BranchwiseInvoiceNumber'                    
                    
if((@BranchWise)='0')                    
begin                    
Declare @des_row_id_central int;Declare @centralCode varchar(20);Declare @cntr int;                    
select @des_row_id_central=row_id,@centralCode=name from TBL_APP_LIST_elm where elm_ref ='Temposheet'                    
if not EXISTS (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 122 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33)                    
begin                    
declare @max_row_id int;declare @new_row_id int;                    
select top 1 @max_row_id=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc                    
set @new_row_id=@max_row_id +1;                    
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id,cntr) values (@new_row_id,'122',@des_row_id_central,'33',0)                    
end                    
SELECT top 1 @cntr=ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 122 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33                    
declare @nsrln int                    
set @nsrln=@serlen-LEN(@centralCode)                    
declare @Ccntr int ;set @Ccntr=@cntr+1                    
set @InvNum=@centralCode+REPLICATE('0', @nsrln - LEN(@Ccntr)) + CAST(@Ccntr as VARCHAR);                    
update TBL_NUM_SCH set cntr= @Ccntr WHERE src_tbl_id = 122 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33                    
end                    
else                     
begin                    
Declare @BranchCode varchar(20);Declare @Bcntr int;                    
select top 1 @BranchCode=branch_id from TBL_BRANCH with(nolock) where row_id=@LoginBrachID;                    
if not exists (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 122 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12)                    
begin                    
declare @max_row_id1 int;declare @new_row_id1 int;                    
select top 1 @max_row_id1=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc                    
set @new_row_id1=@max_row_id1 +1;                    
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id) values (@new_row_id1,'122',@LoginBrachID,'12');                    
end                    
SELECT @Bcntr= ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 122 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12                    
declare @nsrln1 int                    
set @nsrln1=@serlen-LEN(@BranchCode)                    
Declare @Bncntr int; set @Bncntr=@Bcntr+1;                    
set @InvNum=@BranchCode+REPLICATE('0', @nsrln1 - LEN(@Bncntr)) + CAST(@Bncntr as VARCHAR);                    
update TBL_NUM_SCH set cntr= @Bncntr WHERE src_tbl_id = 122 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12                    
end                    
set @ChallenHeadNumber= @InvNum                     
end     
    
    
go


