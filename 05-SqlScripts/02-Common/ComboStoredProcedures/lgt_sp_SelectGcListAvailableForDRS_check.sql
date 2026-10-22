if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectGcListAvailableForDRS_check') and type = 'P')
begin
   drop procedure lgt_sp_SelectGcListAvailableForDRS_check;
end

go

          
      
          
 --exec lgt_sp_SelectGcListAvailableForDRS_check 200,'%','','','268436378',''                                                
--USE [WEBTRANS_BATCOTEST]    
--GO    
--/****** Object:  StoredProcedure [dbo].[lgt_sp_SelectGcListAvailableForDRS_check]    Script Date: 8/7/2024 4:13:29 PM ******/    
--SET ANSI_NULLS ON    
--GO    
--SET QUOTED_IDENTIFIER ON    
--GO    
     
     
               --select * from tbl_branch where branch_name like 'aur%'                                        
CREATE procedure [dbo].[lgt_sp_SelectGcListAvailableForDRS_check]      
(         
@nTopRows int=200,                                                        
 @sUserSearchText varchar(30),                                                        
 @sUmbrellaSearchText varchar(30),                                                        
 @sExcludeRowIds varchar(2000),                                                        
 @sLoginBranchRowId varchar(15),                                                    
 @sCustRowId varchar(15)     =''     
      
--declare            
 -- @nTopRows int=200,                                                        
 --@sUserSearchText varchar(30)='15010030063',                                                        
 --@sUmbrellaSearchText varchar(30)='15010030063',                                                        
 --@sExcludeRowIds varchar(2000),                                                        
 --@sLoginBranchRowId varchar(15)=268437037,                                                    
 --@sCustRowId varchar(15)     =''                                            
                                                         
)                                                         
as       
 --declare          
 -- @nTopRows int=200,                                                        
 --@sUserSearchText varchar(30)='15%',                                                        
 --@sUmbrellaSearchText varchar(30),                                                        
 --@sExcludeRowIds varchar(2000),                                                        
 --@sLoginBranchRowId varchar(15)=268437109,                                                    
 --@sCustRowId varchar(15)   =''                                             
                                                               
SET NOCOUNT ON;     
begin try                      
      
      
  declare                
  @nTopRows_Sniff int=@nTopRows,                                                        
 @sUserSearchText_Sniff varchar(30)=@sUserSearchText,                                                        
 @sUmbrellaSearchText_Sniff varchar(30)= @sUmbrellaSearchText,                                                        
 @sExcludeRowIds_Sniff varchar(2000)=@sExcludeRowIds,                                                        
 @sLoginBranchRowId_Sniff varchar(15)=@sLoginBranchRowId,                                                    
 @sCustRowId_Sniff varchar(15)=@sCustRowId                                  
                    
   declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                                          
   declare @fromdate as datetime = '04/01/2018'    
   declare @LR_IrrespectiveOfDelType  varchar(15),@GODOWNDELIVERY int                       
   select top 1 @LR_IrrespectiveOfDelType=def_value from TBL_APP_CONFIG_VAR with(nolock) where var_name='LR_IrrespectiveOfDelType'                      
   select top 1 @GODOWNDELIVERY= row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref='GODOWN_DELIVERY'           
      
   declare @ControllingBrWiseLR  int                                                  
   select @ControllingBrWiseLR = def_value from tbl_app_config_var  with(nolock)   where var_name='ControllingBrWiseLR_inCS'                                                  
   --select @ControllingBrWiseLR    
  --declare @DELIVERED_Row_ID int,@CANCELLED_Row_ID int ,@DELIVERY_PLANNED_Row_ID int    
  declare @LoginBranchControlingbranch  varchar(15)                                           
 set @LoginBranchControlingbranch='';     
 --EXEC [Usp_Getapp_list_elm] 'GODOWN_DELIVERY', 'DELIVERY_TYPE',@GODOWNDELIVERY output    
 --EXEC [Usp_Getapp_list_elm] 'DELIVERED', 'LR_OPS_STATUS',@DELIVERED_Row_ID output    
 --EXEC [Usp_Getapp_list_elm] 'CANCELLED', 'LR_OPS_STATUS',@CANCELLED_Row_ID output    
 --EXEC [Usp_Getapp_list_elm] 'DELIVERY_PLANNED', 'LR_OPS_STATUS',@DELIVERY_PLANNED_Row_ID output    
 if @ControllingBrWiseLR ='1'                                          
  begin                                          
    select @LoginBranchControlingbranch = rep_branch2branch from tbl_branch with(nolock)  where     
    row_id = @sLoginBranchRowId_Sniff                                          
    print @LoginBranchControlingbranch;                                          
  end                                          
  else                                          
  begin                                          
   set @LoginBranchControlingbranch ='1'                                          
  end                                          
    Print @LoginBranchControlingbranch      
    
declare @DELIVERED_Row_ID int = (          
  select b.row_id           
  from tbl_app_list_elm b, tbl_app_list a          
  where b.list_elm2app_list = a.row_id          
  and   a.list_ref = 'LR_OPS_STATUS'          
  and   b.elm_ref = 'DELIVERED'          
 );          
          
 declare @CANCELLED_Row_ID int = (          
  select b.row_id           
  from tbl_app_list_elm b, tbl_app_list a          
  where b.list_elm2app_list = a.row_id          
  and   a.list_ref = 'LR_OPS_STATUS'          
  and   b.elm_ref = 'CANCELLED'          
 );       
       
 declare @DELIVERY_PLANNED_Row_ID int = (          
  select b.row_id          
  from tbl_app_list_elm b, tbl_app_list a          
  where b.list_elm2app_list = a.row_id          
  and   a.list_ref = 'LR_OPS_STATUS'          
  and   b.elm_ref = 'DELIVERY_PLANNED'          
 );       
                   
  declare @lrrowid as table (lrrowid int)    
  delete from @lrrowid     
    
  if @ControllingBrWiseLR =0     
    
  begin     
  insert into @lrrowid     
   select  top (@nTopRows)    row_id from tbl_lr_head lr with (nolock)     
   where lr.lr_ops_status2app_elm not in (@DELIVERED_Row_ID,@CANCELLED_Row_ID,@DELIVERY_PLANNED_Row_ID)    
   and lr.lr_id like @sUserSearchText and lr.lr_to2branch = lr.lr_current_br2site    
   and convert (Date,lr.creation_dt)>=@fromdate    
   and lr.lr_current_br2site = @sLoginBranchRowId    
     and 1= case                      
     when @LR_IrrespectiveOfDelType='0'  then 1                     
     when @LR_IrrespectiveOfDelType='1' and lr.lr_del_typ2app_elm <> @GODOWNDELIVERY then 1                    
     else 0                      
     end         
    
 end    
    
 ELSE    
 BEGIN    
     
 insert into @lrrowid     
   select  top (@nTopRows)    lr.row_id from tbl_lr_head lr with (nolock)    
   inner join  tbl_branch d  with(nolock) on d.row_id = lr.lr_to2branch    
   inner join tbl_branch CB  with(nolock)on lr_current_br2site=CB.row_id    
       
   where  lr.lr_ops_status2app_elm not in (@DELIVERED_Row_ID,@CANCELLED_Row_ID,@DELIVERY_PLANNED_Row_ID)    
    and lr.lr_id like @sUserSearchText and d.rep_branch2branch=CB.rep_branch2branch    
      and convert (Date,lr.creation_dt)>=@fromdate    
   and CB.rep_branch2branch = @LoginBranchControlingbranch--lr should not accpet in other controlling branch    
   and 1= case                      
     when @LR_IrrespectiveOfDelType='0'  then 1                     
     when @LR_IrrespectiveOfDelType='1' and lr.lr_del_typ2app_elm <> @GODOWNDELIVERY then 1                    
     else 0                      
     end         
 END    
    
 --select * from @lrrowid    
    
if(@sCustRowId_Sniff='')                  
begin                  
                                                 
  select    a.row_id as Code, a.lr_id as Text,                                   
     cast(a.creation_dt as varchar(10)) as LrCreatedDate,    
	  isnull((select name from TBL_APP_LIST_ELM al where al.row_id=a.lr_payment_type2app_elm),'') as LRPayMentText,
	  isnull(a.lr_total_qty,0) as LrQty,
      f.cust_name as LrConsignee,a.grand_total as GCamount                            
              from tbl_lr_head a  with(nolock)     
     inner join tbl_bus_cust f  with(nolock) on a.lr_con2bc_cust = f.row_id    
     inner join @lrrowid lrt    on lrt.lrrowid = a.row_id          
           
end                  
else                  
begin                  
select top (@nTopRows)                                                        
   a.row_id as Code, a.lr_id as Text , cast(a.creation_dt as varchar(10)) as LrCreatedDate,       
    isnull((select name from TBL_APP_LIST_ELM al where al.row_id=a.lr_payment_type2app_elm),'') as LRPayMentText,
	  isnull(a.lr_total_qty,0) as LrQty,
   f.cust_name as LrConsignee,a.grand_total as GCamount                                                         
                                   
                                    
  from tbl_lr_head a  with(nolock) , tbl_app_list_elm b  with(nolock) , tbl_app_list_elm c  with(nolock),     
  tbl_branch d  with(nolock) , tbl_bus_cust e  with(nolock) , tbl_bus_cust f  with(nolock) ,TBL_BRANCH j  with(nolock)    
  ,tbl_branch CB  with(nolock)   ,@lrrowid lrt      
                               
  where lrt.lrrowid = a.row_id and a.lr_ops_status2app_elm = b.row_id                                                        
  and   a.lr_payable2app_elm = c.row_id          
  and   a.lr_to2branch = d.row_id                                                         
  and   a.lr_con2bc_cust = e.row_id                                                        
  and   a.lr_cor2bc_cust = f.row_id                                         
  and   a.lr_frm2branch = j.row_id                      
  and a.lr_current_br2site=CB.row_id                    
                     
          
                  
  --and   1 = case                                                        
  --   when @LoginBranchControlingbranch = '0' and (a.lr_current_br2site in (select row_id from tbl_branch where rep_branch2branch=@sLoginBranchRowId_Sniff) or a.lr_current_br2site = @sLoginBranchRowId_Sniff) then 1                                       
   
     
  --   when @LoginBranchControlingbranch <> '0' and  a.lr_current_br2site = @sLoginBranchRowId_Sniff  then 1                                                    
  --   else 0                                                        
  --  end                       
--and 1= case                      
-- when @LR_IrrespectiveOfDelType='1'  then 1                     
-- when @LR_IrrespectiveOfDelType='0' and a.lr_del_typ2app_elm <> @GODOWNDELIVERY then 1                    
-- else 0                      
-- end                      
--  and a.lr_id like @sUserSearchText_Sniff                   
  and a.lr_cor2bc_cust=@sCustRowId_Sniff                  
end                  
                                                    
SET NOCOUNT off;                                                      
goto Normal_Exit;                            
                            
Custom_Error_Exit:                            
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                            
                            
Normal_Exit:                            
                            
end try                                
begin catch                                 
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                            
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                            
end catch; 
go


