  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetCreditInvoiceNumber') and type = 'P')
begin
   drop procedure lgt_sp_GetCreditInvoiceNumber;
end

go
-- MH-IN-2425-0000008
      
CREATE proc [dbo].[lgt_sp_GetCreditInvoiceNumber]              
@LoginBrachID int , @CashInvoiceNumber varchar(50) output  
,@nStateRowId int =0
as              
begin              
Declare  @serlen varchar(20), @BranchWise varchar(20),@InvNum varchar(50)              
--set @LoginBrachID=268435724              
select @serlen=isnull(def_value,11) from tbl_app_config_var with(nolock) where var_name = 'SERIES_LENGTH'              
              
  
  
select top 1 @BranchWise=ISNULL(InvoiceNumberSchema,4) from TBL_BUS_ACC with(nolock)   
           
if(@BranchWise='1')              
begin              
Declare @des_row_id_central int;Declare @centralCode varchar(20);Declare @cntr int;              
select @des_row_id_central=row_id,@centralCode=name from TBL_APP_LIST_elm where elm_ref ='CREDITINVOICE'              
if not EXISTS (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1001 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33)              
begin              
declare @max_row_id int;declare @new_row_id int;              
select top 1 @max_row_id=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc              
set @new_row_id=@max_row_id +1;              
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id,cntr) values (@new_row_id,'1001',@des_row_id_central,'33',0)              
end              
SELECT top 1 @cntr=ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1001 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33              
declare @nsrln int              
set @nsrln=@serlen-LEN(@centralCode)              
declare @Ccntr int ;set @Ccntr=@cntr+1              
set @InvNum=@centralCode+REPLICATE('0', @nsrln - LEN(@Ccntr)) + CAST(@Ccntr as VARCHAR);              
update TBL_NUM_SCH set cntr= @Ccntr WHERE src_tbl_id = 1001 AND des_row_id=@des_row_id_central  AND des_tbl_id = 33              
end              
else if(@BranchWise='2')                 
begin              
Declare @BranchCode varchar(20);Declare @Bcntr int;              
select top 1 @BranchCode=branch_id from TBL_BRANCH with(nolock) where row_id=@LoginBrachID;              
if not exists (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1001 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12)              
begin              
declare @max_row_id1 int;declare @new_row_id1 int;              
select top 1 @max_row_id1=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc              
set @new_row_id1=@max_row_id1 +1;              
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id) values (@new_row_id1,'1001',@LoginBrachID,'12');              
end              
SELECT @Bcntr= ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1001 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12              
declare @nsrln1 int              
set @nsrln1=@serlen-LEN(@BranchCode)              
Declare @Bncntr int; set @Bncntr=@Bcntr+1;              
set @InvNum=@BranchCode+REPLICATE('0', @nsrln1 - LEN(@Bncntr)) + CAST(@Bncntr as VARCHAR);              
update TBL_NUM_SCH set cntr= @Bncntr WHERE src_tbl_id = 1001 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12              
end         
  
else if(@BranchWise='3')                 
begin              
    
  
Declare @StateCode varchar(20);Declare @Scntr int,@StRwID int;              
select top 1 @StateCode=State_code,@StRwID=S.row_id from TBL_BRANCH b with(nolock)  
inner join TBL_ADDRESS ad on ad.row_id=b.br_primary_add2address  
inner join TBL_STATE S on s.row_id=ad.address2state  
where b.row_id=@LoginBrachID;     
           
if not exists (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1001 AND des_row_id=@StRwID  AND des_tbl_id = 9)              
begin              
declare @max_row_id2 int;declare @new_row_id2 int;              
select top 1 @max_row_id2=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc              
set @new_row_id2=@max_row_id2 +1;              
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id) values (@new_row_id2,'1001',@StRwID,'9');              
end              
SELECT @Scntr= ISNULL(cntr,0) FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1001 AND des_row_id=@StRwID  AND des_tbl_id = 9              
declare @nsrln2 int              
set @nsrln2=@serlen-LEN(@StateCode)              
Declare @Sncntr int; set @Sncntr=@Scntr+1;              
set @InvNum=@StateCode+REPLICATE('0', @nsrln2 - LEN(@Sncntr)) + CAST(@Sncntr as VARCHAR);              
update TBL_NUM_SCH set cntr= @Sncntr WHERE src_tbl_id = 1001 AND des_row_id=@StRwID  AND des_tbl_id = 9     
             
end    
else if(@BranchWise='4')        -- rightway logic         
begin              
  -- HP-INV26-00001  
  declare @sMidFix varchar(40) = '-INV26-';
           
select top 1 @StateCode=isnull(STATE_ALFA_CODE,''),@StRwID=S.row_id from tbl_state S where row_id =@nStateRowId;
           
if not exists (SELECT top 1 * FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1001 AND des_row_id=@StRwID  AND des_tbl_id = 9)              
begin              
           
select top 1 @max_row_id2=ISNULL(row_id,0) from TBL_NUM_SCH with(nolock) order by row_id desc              
set @new_row_id2=@max_row_id2 +1;              
insert into TBL_NUM_SCH (row_id,src_tbl_id,des_row_id,des_tbl_id) values (@new_row_id2,'1001',@StRwID,'9');              
end              
SELECT @Scntr= ISNULL(cntr,0)+1 FROM TBL_NUM_SCH with(nolock)  WHERE src_tbl_id = 1001 AND des_row_id=@StRwID  AND des_tbl_id = 9    


set @nsrln2=@serlen-LEN(@StateCode)-len(@Scntr) ; 

set @InvNum=@StateCode+@sMidFix+REPLICATE('0', (5-len(@Scntr))) + CAST(@Scntr as VARCHAR); 

update TBL_NUM_SCH set cntr= @Scntr WHERE src_tbl_id = 1001 AND des_row_id=@StRwID  AND des_tbl_id = 9     
             
end    


set @CashInvoiceNumber= @InvNum          
end       