if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetCashInvoiceNumber') and type = 'P')
begin
   drop procedure lgt_sp_GetCashInvoiceNumber;
end

go  
 --select * from tbl_branch       
 --select * from TBL_CHALLEN_HEAD where isnull(challen_god2godown ,0) =268436552 and chal_createdby2branch =268436118 order by create_dt , challen_id  -- =268435457       
create proc [dbo].[lgt_sp_GetCashInvoiceNumber]             
 @LoginBrachID int        ,@Logingodown int    , @CashInvoiceNumber varchar(15)  output      
--declare  @LoginBrachID int =268436118 , @CashInvoiceNumber varchar(15)           ,@Logingodown int=268436552                
  as                       
begin          
      
 --create table cs_series_log (loginbranch int, logingodon int)  
 --insert into cs_series_log values( @LoginBrachID,@Logingodown)  
declare @docTypeRowid as [int],@mAlfa_code as [varchar](50),@mSeriesType as [varchar](50),@branch_max_row_id as [int], @cashinv_frm2branch int,@cur_id as [varchar](10)                                                                                        
  
    
                              
declare @serLen as [int],@padded as [varchar](10),@padval as [int]                                                                                                        
set @serLen=10;      
        
      
 declare @stationarybr as int ,@count_br int,@Stationary_Type varchar(50)       
 select @count_br=Branch_row_id,@Stationary_Type=stn_type_elm_ref from vw_getseriesdetails       
 with (nolock) where Branch_row_id=@Logingodown and doc_type='CASHINVOICE' and status=1 order by stationary_row_id          
       
 if (@Stationary_Type is null)                                        
 begin        
  set @Stationary_Type='autonum'    
   --SELECT  @Stationary_Type='autonum' FROM TBL_DOCUMENT_TYPES where doc_type='CASHINVOICE' and isautonum=1       
       
   select @docTypeRowid=row_id   from TBL_APP_LIST_ELM where elm_ref='CASHINVOICE'                                        
 end         
      
 --select @Stationary_Type,@docTypeRowid      
       
 IF (ISNULL(@Logingodown,0)<>0 and @count_br>0)                                            
 BEGIN                                            
   SET @cashinv_frm2branch=@Logingodown;              
 END              
                                          
IF @Stationary_Type='POSTPRINTED'                                                                                                    
begin                                                                                                    
  select top 1 @docTypeRowid=doc_type_row_id,@mAlfa_code=alfa_code,@mSeriesType=series_type_elm_ref from vw_getseriesdetails  with (nolock) where Branch_row_id=@cashinv_frm2branch and doc_type='CASHINVOICE' and status=1 order by stationary_row_id         
  
    
       
       
  IF @mAlfa_code<>'' AND @mSeriesType='ALFANUM'                                                                                                                   
  BEGIN                                                                                                                      
   select top 1 @branch_max_row_id=br_max_row_id from vw_getmaxstationary with (nolock) where Br_row_id=@cashinv_frm2branch and Doc_row_id=@docTypeRowid and alfa_code=@mAlfa_code                                                                             
  
    
     
  END                                                                                                                      
  ELSE                                                                                   
  BEGIN                                                                       
   select top 1 @branch_max_row_id=br_max_row_id from vw_getmaxstationary with (nolock) where Br_row_id=@cashinv_frm2branch and Doc_row_id=@docTypeRowid                                                                                   
  END                                                                  
                                                                                                                             
  select @cur_id=cur_id+1 from TBL_BRANCH_MAX_IDS with (updlock) where row_id=@branch_max_row_id                                                                                                                 
    update      TBL_BRANCH_MAX_IDS set    cur_id =cur_id+1             where row_id=@branch_max_row_id                                                                      
  IF @mSeriesType='ALFANUM'                                            
   BEGIN                                                                                                                     
     IF @mAlfa_code<>''                                                                                                                      
     BEGIN                                                                                                    
       set @padval=@serLen-(len(@cur_id)+len(@mAlfa_code))                                                                  
       if @padval=0 set @padval= @padval+1                         
        IF @padval>=0                                                                      
         BEGIN                                        
        set @padded='';declare @i as [int];set @i=0;                                                                                                                      
        WHILE (@i<=@padval-1)                                          
         BEGIN                                                                                                                      
          set @padded=@padded+'0';set @i=@i+1 ;                                                                                                                     
         END                                                                                                                      
        set @CashInvoiceNumber=@mAlfa_code+@padded+@cur_id                    
        END                                                                                                        
     END                                           
   END                                                                                                     
 END                                                                                             
ELSE IF @Stationary_Type='autonum'            
begin      
    Declare    @BranchWise varchar(3),@InvNum varchar(20)                        
                         
    select @serlen=isnull(def_value,11) from tbl_app_config_var with(nolock) where var_name = 'SERIES_LENGTH'                        
                        
    select @BranchWise=ISNULL(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where var_name='BranchwiseInvoiceNumber'                        
                        
    if(@BranchWise='0')                        
    begin                        
    Declare @des_row_id_central int;Declare @centralCode varchar(20);Declare @cntr int;                        
    select @des_row_id_central=row_id,@centralCode=name from TBL_APP_LIST_elm where elm_ref ='CASHINVOICE'                        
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
    else                         
    begin                        
    Declare @BranchCode varchar(3);Declare @Bcntr int;                        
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
          
    declare @totalen as int =   LEN(@Bncntr)             
    declare @balLen as int = @nsrln1 - @totalen          
          
          
    set @InvNum=@BranchCode+REPLICATE('0',  @balLen) + CAST(@Bncntr as VARCHAR);            
    --set @InvNum=@BranchCode+REPLICATE('0', @nsrln1 - LEN(@Bncntr)) + CAST(@Bncntr as VARCHAR);                        
    update TBL_NUM_SCH set cntr= @Bncntr WHERE src_tbl_id = 1001 AND des_row_id=@LoginBrachID  AND des_tbl_id = 12      
    set @CashInvoiceNumber= @InvNum        
    end               
  end      
             
    --select @CashInvoiceNumber       
      
end 
go


