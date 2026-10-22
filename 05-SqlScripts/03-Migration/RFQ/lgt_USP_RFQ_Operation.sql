

IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_USP_RFQ_Operation') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_USP_RFQ_Operation;
END
GO


create PROCEDURE lgt_USP_RFQ_Operation                                            
(                                            
  @sOpr Varchar(300),                                            
  @sCondition varchar(max)=null,                                            
  @nCreatedUserId Int=null,                                            
  @nUserAccessClassId Int=null,                                
  @nCreatedBranchId Int,                                            
  @nCreatedDeptId Int=null,                                            
  @nCreatedBusAccId Int = null,                                            
  @xmlData xml=null ,                                       
  @sCondition1 varchar(max)=null,                                      
  @sCondition2 varchar(max)=null,                                      
  @sCondition3 varchar(max)=null                                      
)                                            
AS                                            
BEGIN                                            
SET NOCOUNT ON;                                      
/*****************************                                      
******************************************************************                                      
NOTE : Dont Change Any Query Before Check Where Is It used In Code,                                      
Because Its Possible One Choice Is Use Multiple Time For Multiple Purpose.                                      
******************************************************************                                      
*******************************/                                      
BEGIN--[INSERT]                                        
  IF(@sOpr='CRUD')                                       
  BEGIN 
   DECLARE @branchCode VARCHAR(50), @deptCode VARCHAR(50),@startCode VARCHAR(50),@RFQ_id VARCHAR(50),  @OPS_STATUS VARCHAR(50),                                      
   @RFQ_ROW_ID INT,@nVenderId INT,@sEmail NVARCHAR(1000),@nRound_Cntr Int,@intFlag INT,@totcnt INT,@val NVARCHAR(MAX); DECLARE @nvendor_email_row_id int=0;                                      
                                      
   IF(@sCondition='INSERT')                                       
   BEGIN                                        
    SELECT @branchCode=branch_id FROM TBL_branch where row_id= @nCreatedBranchId;                                       
    --SELECT @deptCode=dept_id FROM TBL_bus_dept where row_id= @nCreatedDeptId;                                           
    SET @startCode='RFQ';--+@branchCode;                                        
       EXEC dbo.SP_GETNEXTNUMSCHEMEFORALLDOC 'row_id2branch',268436380,'706','9','9','9',@startCode,@RFQ_id output ,null;                                      
                                      
    INSERT INTO tbl_rfq_head([rfq_id]          
      ,[rfq_date]          
      ,[row_id2indent_head]          
      ,[from_city_id2city]          
      ,[to_city_id2city]          
      ,[row_id2veh_type]          
      ,[service_type2app_list_elm]          
      ,[cargo_diamention]          
      ,[cargo_weight]          
      ,[row_id2branch]          
      ,[row_id2bus_dept]          
      ,[row_id2bus_acc]          
      ,[create_user2user]          
      ,[create_date]          
      ,[update_user2user]          
      ,[update_date]          
      ,[rfq_status]          
      ,[rfq_round]          
      ,[approve_user]          
      ,[approve_date])                                     
    SELECT        
    @RFQ_id,                                          
    convert(datetime,x.record.query('RFQ_DATE').value('.','varchar(max)') , 103),                                            
    x.record.query('INDENT_ROW_ID').value('.','varchar(200)'),                                     
    x.record.query('F_CITY_ROW_ID').value('.','varchar(200)'),                                      
x.record.query('D_CITY_ROW_ID').value('.','varchar(200)'),                                      
    x.record.query('VEH_TYPE_ROW_ID').value('.','varchar(200)'),                                      
    x.record.query('SERVICE_TYPE_ROW_ID').value('.','varchar(200)'),                                      
    x.record.query('CARGO_DAIMENSION').value('.','varchar(200)'),                                      
    x.record.query('CARGO_WEIGHT').value('.','varchar(200)'),                                      
    @nCreatedBranchId,@nCreatedDeptId,@nCreatedBusAccId,                                      
    @nCreatedUserId,GETDATE(),null,null,1,---For Initiated                                      
    x.record.query('RFQ_ROUND').value('.','varchar(200)'),null,null                       
    FROM @xmlData.nodes('CRUD/INSERT/RFQ_HEAD') as x(record);                                       
                                
    SET @RFQ_ROW_ID = SCOPE_IDENTITY();                                      
                 
    SELECT '     Record Save With Doc No. '+@RFQ_id+ '  Successfully...!'+cast(@RFQ_ROW_ID as varchar(50));                               
                                          
                                             
    SELECT @nRound_Cntr=x.record.query('RFQ_ROUND').value('.','varchar(200)')                                      
    FROM @xmlData.nodes('CRUD/INSERT/RFQ_HEAD') as x(record);                                       
                                  
      IF (SELECT @xmldata.exist('(//VENDOR_ROW_ID)'))=1                                       
      BEGIN                                      
      SET @intFlag = 1;SET @totcnt=0;                                      
      SELECT @totcnt =@XmlData.value('count(/CRUD/INSERT/VENDOR_EMAIL/VENDOR_ROW_ID)', 'int');                                 
                                            
      WHILE (@intFlag <=@totcnt)                                           
      BEGIN                                             
          SET @nVenderId=0; SET @val='';                                                                                   
       SET @val='/CRUD[1]/INSERT[1]/VENDOR_EMAIL[1]/VENDOR_ROW_ID['+CONVERT(varchar, @intFlag)+']';                                                                              
          EXECUTE [dbo].[Xpath] @XmlData,@val,@nVenderId output;                                              
                                                   
      SET @sEmail=0; SET @val='';                                                                                   
          SET @val='/CRUD[1]/INSERT[1]/VENDOR_EMAIL[1]/EMAIL['+CONVERT(varchar, @intFlag)+']';                                                                                                                            
          EXECUTE [dbo].[Xpath] @XmlData,@val,@sEmail output;                                           
                                          
          SET @OPS_STATUS=0; SET @val='';                                        
          SET @val='/CRUD[1]/INSERT[1]/VENDOR_EMAIL[1]/OPS_STATUS['+CONVERT(varchar, @intFlag)+']';                                                                                                                            
          EXECUTE [dbo].[Xpath] @XmlData,@val,@OPS_STATUS output;                                            
                                               
          INSERT INTO [TBL_RFQ_VENDOR_EMAIL](row_id2rfq_head,vendor2bus_cust,vendor_email,approve_status,round_counter,OpsStatus)                                            
          values(@RFQ_ROW_ID,@nVenderId,@sEmail,0,@nRound_Cntr,0);                                             
                                             
         SET @nvendor_email_row_id = SCOPE_IDENTITY();                                      
         if(isnull(@nRound_Cntr,0)>0)                                      
          BEGIN                                      
          INSERT INTO TBL_RFQ_ENTRY(row_id2rfq_head,row_id2bus_cust,round,create_date,row_id2rfq_vendor_email,submit_status)                                      
          values(@RFQ_ROW_ID,@nVenderId,@nRound_Cntr,GETDATE(),@nvendor_email_row_id,0)                                      
          END                          
         SET @intFlag=@intFlag+1;                                       
                                                              
       END                                        
      END                                      
                                      
                                      
   END                                      
   IF(@sCondition='UPDATE')                                       
   BEGIN                                        
    --INSERT INTO tbl_rfq_head                                      
    ;with cte as                                      
    (                                      
     SELECT                                         
     x.record.query('RFQ_ROW_ID').value('.','varchar(200)')RFQ_ROW_ID,                                          
     x.record.query('INDENT_ROW_ID').value('.','varchar(200)')INDENT_ROW_ID,                                      
     x.record.query('F_CITY_ROW_ID').value('.','varchar(200)')F_CITY_ROW_ID,                    
     x.record.query('D_CITY_ROW_ID').value('.','varchar(200)')D_CITY_ROW_ID,                                      
     x.record.query('VEH_TYPE_ROW_ID').value('.','varchar(200)')VEH_TYPE_ROW_ID,                      
     x.record.query('SERVICE_TYPE_ROW_ID').value('.','varchar(200)')SERVICE_TYPE_ROW_ID,                                      
     x.record.query('CARGO_DAIMENSION').value('.','varchar(200)')CARGO_DAIMENSION,                                      
     x.record.query('CARGO_WEIGHT').value('.','varchar(200)')CARGO_WEIGHT ,                                      
     x.record.query('RFQ_ROUND').value('.','varchar(200)')RFQ_ROUND                    
     FROM @xmlData.nodes('CRUD/UPDATE/RFQ_HEAD') as x(record)                                      
    )                                      
    UPDATE rh                                      
    set rh.row_id2indent_head=INDENT_ROW_ID,                                      
    rh.from_city_id2city=F_CITY_ROW_ID,                                      
    rh.to_City_id2city=c.D_CITY_ROW_ID,                                      
    rh.row_id2veh_type=c.VEH_TYPE_ROW_ID,                                      
    rh.service_type2app_list_elm=c.SERVICE_TYPE_ROW_ID,                                      
    rh.cargo_diamention=c.CARGO_DAIMENSION,                                      
    rh.cargo_weight=c.CARGO_WEIGHT,                                      
    rh.update_user2user=@nCreatedUserId,                                      
    rh.update_date=getdate(),                                      
    rh.rfq_round=c.RFQ_ROUND                                      
 from  tbl_RFQ_HEAD rh                                      
    inner join cte c on c.RFQ_ROW_ID=rh.row_id;                                      
                                           
     SET @nRound_Cntr=0;                                      
     SELECT @RFQ_ROW_ID=x.record.query('RFQ_ROW_ID').value('.','varchar(200)')                                           
     FROM @xmlData.nodes('CRUD/UPDATE/RFQ_HEAD') as x(record);                                      
                                             
      SELECT ' Record Updated Successfully...!'+cast(@RFQ_ROW_ID as varchar(50));                                      
                                         
      DELETE from TBL_RFQ_VENDOR_EMAIL where row_id2rfq_head=@RFQ_ROW_ID and OpsStatus=0;                                      
                                      
      IF (SELECT @xmldata.exist('(//VENDOR_ROW_ID)'))=1                                       
      BEGIN                                      
      SET @intFlag = 1;SET @totcnt=0;                                      
      SELECT @totcnt =@XmlData.value('count(/CRUD/UPDATE/VENDOR_EMAIL/VENDOR_ROW_ID)', 'int');                                      
                                            
      WHILE (@intFlag <=@totcnt)                                             
      BEGIN                                             
          SET @nVenderId=0; SET @val='';                                                                                   
          SET @val='/CRUD[1]/UPDATE[1]/VENDOR_EMAIL[1]/VENDOR_ROW_ID['+CONVERT(varchar, @intFlag)+']';                                           
          EXECUTE [dbo].[Xpath] @XmlData,@val,@nVenderId output;                                              
                                                   
          SET @sEmail=0; SET @val='';                                                                                   
          SET @val='/CRUD[1]/UPDATE[1]/VENDOR_EMAIL[1]/EMAIL['+CONVERT(varchar, @intFlag)+']';                                                                                                                  
          EXECUTE [dbo].[Xpath] @XmlData,@val,@sEmail output;                                           
                                          
          SET @OPS_STATUS=0; SET @val='';                                        
          SET @val='/CRUD[1]/UPDATE[1]/VENDOR_EMAIL[1]/OPS_STATUS['+CONVERT(varchar, @intFlag)+']';                                                                                                                      
          EXECUTE [dbo].[Xpath] @XmlData,@val,@OPS_STATUS output;                                       
                                                
          SET @nRound_Cntr=0; SET @val='';                              
          SET @val='/CRUD[1]/UPDATE[1]/VENDOR_EMAIL[1]/ROUND_CTR['+CONVERT(varchar, @intFlag)+']';                                                                                                                            
          EXECUTE [dbo].[Xpath] @XmlData,@val,@nRound_Cntr output;                                            
                                                 
          INSERT INTO [TBL_RFQ_VENDOR_EMAIL](row_id2rfq_head,vendor2bus_cust,vendor_email,approve_status,round_counter,OpsStatus)                                            
          values(@RFQ_ROW_ID,@nVenderId,@sEmail,0,@nRound_Cntr,0);                                      
                                               
          SET @nvendor_email_row_id = SCOPE_IDENTITY();                                      
          if(isnull(@nRound_Cntr,0)>0)                                      
          BEGIN                                      
          INSERT INTO TBL_RFQ_ENTRY(row_id2rfq_head,row_id2bus_cust,round,create_date,row_id2rfq_vendor_email,submit_status)                                      
          values(@RFQ_ROW_ID,@nVenderId,@nRound_Cntr,GETDATE(),@nvendor_email_row_id,0)                                      
          END                                      
                                      
          SET @intFlag=@intFlag+1;                                        
                                                     
       END                                        
      END                                      
                                            
                                      
   END                                      
   IF(@sCondition='INSERT_TRANS_RFQ')                                      
   BEGIN                                      
    DECLARE @nVEN_ROW_ID INT,@nRFQ_ROW_ID INT,@nRound INT,@nRFQ_ENTRY_ROW_ID INT;                                      
                            
    SELECT                       
    @nVEN_ROW_ID=x.record.query('VEN_ROW_ID').value('.','varchar(200)'),                                      
    @nRFQ_ROW_ID=x.record.query('RFQ_ROW_ID').value('.','varchar(200)'),                                      
    @nRound=x.record.query('RFQ_ROUND').value('.','varchar(200)')                                      
    FROM @xmlData.nodes('INSERT/HEAD') as x(record);                                       
                                           
    --INSERT INTO TBL_RFQ_ENTRY values( @nRFQ_ROW_ID,@nVEN_ROW_ID,@nRound,getdate(),0);                                      
    --SET @nRFQ_ENTRY_ROW_ID = SCOPE_IDENTITY();                                      
    update TBL_RFQ_ENTRY set  submit_status=@sCondition2,Remark=@sCondition3 where row_id=@sCondition1;                                      
                                          
    IF(@sCondition2=1)--Submit_Status=1---Sumbmitted                                      
    BEGIN                                      
     UPDATE TBL_RFQ_VENDOR_EMAIL SET OpsStatus=2                                       
     WHERE vendor2bus_cust= @nVEN_ROW_ID and row_id2rfq_head=@nRFQ_ROW_ID and round_counter=@nRound;                                      
    END                                      
                                          
    DELETE FROM TBL_RFQ_CHARGES where row_id2rfq_entry=@sCondition1;                                      
    DECLARE @nCHRG_ROW_ID INT,@nAmount Float;                                      
    IF (SELECT @xmldata.exist('(//CHRG_ROW_ID)'))=1                                       
       BEGIN            
      SET @intFlag = 1;SET @totcnt=0;                                      
      SELECT @totcnt =@XmlData.value('count(/INSERT/DETAILS/CHRG_ROW_ID)', 'int');                                      
                                            
      WHILE (@intFlag <=@totcnt)                                                                                                                          
      BEGIN                                    
          SET @nCHRG_ROW_ID=0; SET @val='';                                                                                   
          SET @val='/INSERT[1]/DETAILS[1]/CHRG_ROW_ID['+CONVERT(varchar, @intFlag)+']';                                                                                                                            
          EXECUTE [dbo].[Xpath] @XmlData,@val,@nCHRG_ROW_ID output;                                              
               
          SET @nAmount=0; SET @val='';                                                                                   
          SET @val='/INSERT[1]/DETAILS[1]/AMT['+CONVERT(varchar, @intFlag)+']';                                                                                                                            
          EXECUTE [dbo].[Xpath] @XmlData,@val,@nAmount output;                                           
                                           
          --INSERT INTO [TBL_RFQ_CHARGES]VALUES                                      
          --(@nAmount,@sCondition1,@nCHRG_ROW_ID,@nRFQ_ROW_ID,@nVEN_ROW_ID)                                      
                                                     
         SET @intFlag=@intFlag+1;                                             
       END                                        
      END                                      
                                      
   END                                     
   IF(@sCondition='APPROVE_RFQ')                                      
   BEGIN                                      
    DECLARE @iRFQ_ROW_ID VArchar(50),@iTRANSP_ROW_ID VArchar(50),@iRFQ_ENTRY_ROW_ID VArchar(50),@iROUND varchar(20);                                      
   SELECT                                         
    @iRFQ_ROW_ID=x.record.query('RFQ_ROW_ID').value('.','varchar(200)') ,                                          
    @iTRANSP_ROW_ID=x.record.query('TRANSP_ROW_ID').value('.','varchar(200)') ,                                      
    @iRFQ_ENTRY_ROW_ID=x.record.query('RFQ_ENTRY_ROW_ID').value('.','varchar(200)') ,                                      
    @iROUND=x.record.query('ROUND').value('.','varchar(200)')                                       
    FROM @xmlData.nodes('CRUD') as x(record);                                      
                                           
    declare @dApprove_date datetime,@nIndentRow_id int,@nTranspAssi2appListElm int;                                      
    SET @dApprove_date=GETDATE();                                      
                                      
    update TBL_RFQ_VENDOR_EMAIL                                       
    SET  approve_status=1,OpsStatus=3,approve_user=@nCreatedUserId,approve_date=@dApprove_date                                      
    WHERE  vendor2bus_cust=@iTRANSP_ROW_ID and  row_id2rfq_head=@iRFQ_ROW_ID and round_counter=@iROUND;                                      
                                          
    update TBL_RFQ_ENTRY SET  approve_status=1                                      
    WHERE  row_id2bus_cust =@iTRANSP_ROW_ID and  row_id2rfq_head =@iRFQ_ROW_ID and row_id=@iRFQ_ENTRY_ROW_ID;                                      
                                          
    UPDATE TBL_RFQ_HEAD SET  rfq_status=2,                                        
    approve_user=@nCreatedUserId,approve_date=@dApprove_date             
    WHERE row_id=@iRFQ_ROW_ID;                                      
                                          
    select @nIndentRow_id= row_id2indent_head from TBL_RFQ_HEAD where  row_id=@iRFQ_ROW_ID;                                      
                                          
    select @nTranspAssi2appListElm=row_id from TBL_APP_LIST_ELM where elm_ref='TRANSPORTER_ASSIGNED'                                       
    and list_elm2app_list in(select top 1 row_id from tbl_app_list where list_ref='LR_OPS_STATUS');                          
                                      
    update TBL_INDENT_HEAD set                                       
    transporter2bus_cust=@iTRANSP_ROW_ID,                                       
    row_id2rfq_entry=@iRFQ_ENTRY_ROW_ID,                                      
    lr_ops_status2app_elm =case when lr_ops_status2app_elm = 898435926 then @nTranspAssi2appListElm else lr_ops_status2app_elm end--@nTranspAssi2appListElm                                       
    where row_id=@nIndentRow_id;                                      
    -- table tbl_indent_head add row_id2rfq_entry int                                      
    Select 'Approve Successfully...!'                                      
   END                                      
   IF(@sCondition='UPDATED_OPSSTATUS')                                      
   BEGIN                                      
    UPDATE TBL_RFQ_VENDOR_EMAIL SET OpsStatus=1 where row_id=@sCondition1;                                      
   END                                      
   IF(@sCondition='UPDATED_OPSSTATUS_EMAIL_FAIL')                                  
   BEGIN                                      
    UPDATE TBL_RFQ_VENDOR_EMAIL SET OpsStatus=4 where row_id=@sCondition1;                                      
   END                                      
                                         
  END                                      
END--[INSERT]                                      
BEGIN--[SELECT DATA]                           
 IF(@sOpr='ACCESS_CLASS')                                      
 BEGIN 
  IF EXISTS (select * from TBL_ACCESS_CLASS where row_id=@nUserAccessClassId   and title in('Accounts','Accounts1')  )                          
  BEGIN                           
   select 'NO'Allow                          
  end                          
  ELSE                          
  BEGIN                          
   select 'YES' Allow                          
  END           
 END                          
  IF(@sOpr='isINDENT_ALREADY_DONE')                                      
  BEGIN 
   SELECT *,'RFQ Already Generated For This Indent...!' as Msg                                       
   from TBL_RFQ_HEAD where row_id2indent_head=@sCondition;                                      
  END                  
  IF(@sOpr='INDENT_BY_QS')--For Query String                                        
  BEGIN 
  select ih.row_id,ih.lr_id Indent,                                      
  vt.type_id as Veh_Type,ih.vehicletype_trans2app_elm veh_row_id,                                      
  dbo.jwf_fn_getAppListElm_Name(ih.servicetype_trans2app_elm) as Service_Type,servicetype_trans2app_elm serv_row_id,                                       
  CRCT.CITY_name FCity,CRCT.row_id fcity_row_id,ConCT.CITY_name TCity,ConCT.row_id TCity_row_id,                                      
  ih.lr_total_weight C_wt,100 As C_Dia,                           
  dbo.jwf_fn_getAppListElm_Name(ih.servicetype_trans2app_elm) as Service_Type,                                      
     ih.servicetype_trans2app_elm ser_row_id                                      
  from TBL_INDENT_HEAD ih                                      
  --vehicletype_trans2app_elm servicetype_trans2app_elm                                      
  left join TBL_VEHICLE_TYPE vt on vt.row_id=ih.vehicletype_trans2app_elm                                      
  LEFT JOIN TBL_BUS_CUST bc with(nolock) ON ih.lr_cor2bc_cust = bc.row_id --Consinor                                                                                
  LEFT JOIN TBL_BUS_CUST bc2 with(nolock) ON ih.lr_con2bc_cust = bc2.row_id --Consinee                                       
                                  LEFT JOIN TBL_ADDRESS CRADD WITH (NOLOCK) ON  CRADD.row_id = BC.bc2primary_addr                                                                                      
  LEFT JOIN TBL_AREA CRARE WITH (NOLOCK) ON CRARE.ROW_ID = CRADD.ADDRESS2AREA                                                                                                 
  LEFT JOIN TBL_CITY CRCT WITH (NOLOCK) ON CRCT.ROW_ID = CRARE.area_belongs2city                                                                                                
                                                                                                   
  LEFT JOIN TBL_ADDRESS ConADD WITH (NOLOCK) ON  ConADD.row_id = BC2.bc2primary_addr                                                                                                
  LEFT JOIN TBL_AREA ConARE WITH (NOLOCK) ON ConARE.ROW_ID = ConADD.ADDRESS2AREA                                                                                                 
  LEFT JOIN TBL_CITY ConCT WITH (NOLOCK) ON ConCT.ROW_ID = ConARE.area_belongs2city                                       
  Where ih.row_id= @sCondition or ih.lr_id=@sCondition                                      
 END                                      
  IF(@sOpr='EDIT_DATA')                                      
  BEGIN                                      
   SELECT top 200 ROW_NUMBER()over(order by (select 1)) Id,rf.row_id,rf.rfq_id,rf.rfq_date,rf.row_id2indent_head,ih.lr_id Indent,                                      
   vt.type_id as Veh_Type,rf.row_id2veh_type,                                      
   fcity.city_name FCity,fcity.row_id fcity_row_id,                                      
   tcity.city_name TCity,tcity.row_id TCity_row_id ,                                      
   rf.cargo_diamention,rf.cargo_weight,                                      
   dbo.jwf_fn_getAppListElm_Name(rf.service_type2app_list_elm) as Service_Type,                                      
   rf.service_type2app_list_elm ser_row_id,                                      
   rfq_round ,case when isnull(rf.rfq_status,0)=2 Then 'Approved'  when isnull(rf.rfq_status,0)=3 Then 'Cancelled' else 'Initiated' end Rfq_Status,ap.login_id Approve_By          ,                          
   ven.cust_name as [Approve Transporter],Rfq_Cancel_Reason                           
   FROM TBL_RFQ_HEAD RF                               
   left join TBL_RFQ_VENDOR_EMAIL ve on ve.row_id2rfq_head=rf.row_id and ve.approve_status=1                          
   left join TBL_BUS_CUST ven on ven.row_id=ve.vendor2bus_cust                          
   left join TBL_USER ap on ap.row_id=rf.approve_user                                     
   LEFT JOIN TBL_INDENT_HEAD ih on ih.row_id=RF.row_id2indent_head                                        
   left join TBL_VEHICLE_TYPE vt on vt.row_id= rf.row_id2veh_type                
   left join TBL_CITY fcity on fcity.row_id=rf.from_city_id2city                                      
   left join TBL_CITY tcity on tcity.row_id=rf.to_city_id2city                                      
   WHERE 1 = (case when @sCondition='' then 1  when @sCondition<>'' and exists( SELECT items FROM  dbo.Split(@sCondition, ',') where items=RF.row_id) then 1 else 0 end)                                         
   and 1 = (case when @sCondition1='' then 1  when @sCondition1<>'' and exists( SELECT items FROM  dbo.Split(@sCondition1, ',') where items=RF.rfq_id) then 1 else 0 end)                                         
   order by rf.rfq_date desc                
  END                                      
  IF(@sOpr='GET_RFQ_ENTRY_DATA')                                      
  BEGIN                                      
   SELECT distinct rf.row_id,rf.rfq_id,rf.rfq_date,rf.row_id2indent_head,ih.lr_id Indent,                                      
   vt.type_id as Veh_Type,rf.row_id2veh_type,                                      
   fcity.city_name FCity,fcity.row_id fcity_row_id,                                      
   tcity.city_name TCity,tcity.row_id TCity_row_id ,                                      
   rf.cargo_diamention,rf.cargo_weight,                                      
   dbo.jwf_fn_getAppListElm_Name(rf.service_type2app_list_elm) as Service_Type,                                      
   rf.service_type2app_list_elm ser_row_id,rfq_round ,                                      
   cor.cust_name consignor,con.cust_name consignee,conAdd.line1+' '+conAdd.line2 corAdd                                  
   ,corAdd.line1+' '+corAdd.line2 conAdd,dbo.jwf_fn_getAppListElm_Name(ih.lr_transmode2app_elm)TransportMode,ih.lr_total_qty,ih.expected_collection_date,                          
   conCity.city_name DestCity,corCity.city_name OrigCity         
                        
   FROM TBL_RFQ_HEAD RF inner join TBL_RFQ_ENTRY vm on vm.row_id2rfq_head=rf.row_id                                      
   LEFT JOIN TBL_INDENT_HEAD ih on ih.row_id=RF.row_id2indent_head                   
   left join TBL_BUS_CUST con on con.row_id=ih.lr_con2bc_cust                                      
   left join TBL_BUS_CUST cor on cor.row_id=ih.lr_cor2bc_cust                                      
                             
   left join TBL_ADDRESS conAdd on conAdd.row_id=con.bc2primary_addr                                      
   left join TBL_ADDRESS corAdd on corAdd.row_id=cor.bc2primary_addr                           
                             
   left join TBL_AREA conArea on conArea.row_id=conAdd.address2area                                     
   left join TBL_AREA corArea on corArea.row_id=corAdd.address2area                          
                          
   left join TBL_CITY conCity on conCity.row_id=conArea.area_belongs2city                          
   left join TBL_CITY corCity on corCity.row_id=corArea.area_belongs2city                          
                          
   left join TBL_VEHICLE_TYPE vt on vt.row_id= rf.row_id2veh_type                                        
   left join TBL_CITY fcity on fcity.row_id=rf.from_city_id2city                                      
   left join TBL_CITY tcity on tcity.row_id=rf.to_city_id2city                                      
   WHERE  RF.row_id=@sCondition and vm.round=@sCondition1 and vm.row_id2bus_cust =@sCondition2                                  
  END                                      
  IF(@sOpr='EDIT_DATA_BY_INDENT')                                      
  BEGIN                                      
   SELECT ROW_NUMBER()over(order by (select 1)) Id,rf.row_id,rf.rfq_id,rf.rfq_date,rf.row_id2indent_head,ih.lr_id Indent,                                      
   vt.type_id as Veh_Type,rf.row_id2veh_type,                                      
   fcity.city_name FCity,fcity.row_id fcity_row_id,                                      
   tcity.city_name TCity,tcity.row_id TCity_row_id ,                                      
   rf.cargo_diamention,rf.cargo_weight,                             
   dbo.jwf_fn_getAppListElm_Name(rf.service_type2app_list_elm) as Service_Type,rf.service_type2app_list_elm ser_row_id,                                      
   rfq_round ,rf.Rfq_Cancel_Reason       
   ,(select top 1 elm_ref from TBL_APP_LIST_ELM where row_id=ih.lr_ops_status2app_elm) as indent_status                                  
   FROM TBL_RFQ_HEAD RF                                      
   LEFT JOIN TBL_INDENT_HEAD ih on ih.row_id=RF.row_id2indent_head                                      
   left join TBL_VEHICLE_TYPE vt on vt.row_id= rf.row_id2veh_type                                        
   left join TBL_CITY fcity on fcity.row_id=rf.from_city_id2city                                      
   left join TBL_CITY tcity on tcity.row_id=rf.to_city_id2city                                      
   WHERE 1 = (case when @sCondition='' then 1  when @sCondition<>'' and exists( SELECT items FROM  dbo.Split(@sCondition, ',') where items=RF.row_id2indent_head) then 1 else 0 end)                                      
  END                              
  IF(@sOpr='CHK_INDENT_IS_DONE')                                      
  BEGIN                                      
   SELECT* ,isnull(rfq_status,0)rfqstatus                                      
   FROM TBL_RFQ_HEAD RF                                      
   WHERE rf.row_id2indent_head= @sCondition                                      
  END                                      
  IF(@sOpr='CHK_RFQ_IS_DONE')                                      
  BEGIN                                      
   SELECT* ,isnull(rfq_status,0)rfqstatus      
    ,(select top 1 elm_ref from TBL_APP_LIST_ELM where row_id=( select top 1 ih.lr_ops_status2app_elm from TBL_INDENT_HEAD ih where ih.row_id=row_id2indent_head)) as indent_status                                  
                                     
   FROM TBL_RFQ_HEAD RF                                     
   WHERE rf.row_id= @sCondition                                      
  END                                      
  IF(@sOpr='TRANSP_DATA_EDIT')                                          
  BEGIN                                        
  select row_number()over(order by (select 1))srNo, * from (                                        
   select distinct bc.row_id,bc.cust_name as Transporter,rv.vendor_email as Email                                       
   from TBL_RFQ_VENDOR_EMAIL rv  inner join TBL_BUS_CUST bc on bc.row_id=rv.vendor2bus_cust                                      
   where rv.row_id2rfq_head=@sCondition and rv.OpsStatus in (0))x --OpsStatus 0,4  New And Faild Email                                      
  END                                      
  IF(@sOpr='TRANSP_RFQ_CHRGES')                                      
  BEGIN                              
    ;with cte as                                      
    (                                      
   SELECT                                         
   dbo.TBL_CHRG_HEAD.row_id AS Head_def_row_id, dbo.TBL_CHRG_TMPL_DET.rank,                                      
   case when chrg_code='@DET' then 'Detention charges' else dbo.TBL_CHRG_HEAD.title end title                                      
   FROM dbo.TBL_CHRG_HEAD           
   INNER JOIN dbo.TBL_CHRG_TMPL_DET ON dbo.TBL_CHRG_HEAD.row_id = dbo.TBL_CHRG_TMPL_DET.chrg_tmpl_det2chrg_head                                       
   INNER JOIN dbo.TBL_CHRG_TMPL_DEF ON dbo.TBL_CHRG_TMPL_DET.chrg_tmpl_det2chrg_tmpl_def = dbo.TBL_CHRG_TMPL_DEF.row_id                                           
   WHERE tml_id='LHS' and chrg_code not in  ('@ADV','@BAL','@FSC','@ERC','@CGS','@SGS','@IGS','@UGS','@DTC'))                                      
   ,cte2 as                                      
   ( select * from TBL_RFQ_CHARGES rc where rc.row_id2rfq_entry =@sCondition1)                                      
                                      
   select c.Head_def_row_id,c.rank,c.title,isnull(rc.amount,0)amount                                      
   from cte c left join cte2 rc on rc.row_id2chrg_head=c.Head_def_row_id                                      
  ORDER BY rank                                       
  END                                      
 IF(@sOpr='SELECT_RFQ_ENTRY')                                      
  BEGIN                           
   select * from                                       
   (                                      
    select ve.row_id2rfq_head,re.row_id row_id2rfq_entry,ve.vendor2bus_cust row_id2bus_Cust,bc.cust_name Transporter,                                      
    ve.round_counter  round,                                      
    case when   re.submit_status=1 then  sum(isnull(rc.amount,0)) else 0 end Amount, re.remark as Remark ,                                   
    ve.approve_status,rh.rfq_status,                                      
    case when ve.OpsStatus=0 then 'New'                                       
    WHEN ve.OpsStatus=1 then 'Initiated'                                        
    WHEN ve.OpsStatus=2 then 'Submited'                                      
    WHEN ve.OpsStatus=3 then 'Approved'                                      
    WHEN ve.OpsStatus=4 then 'Email Failed'                                      
    END OpsStatus, case when ve.opsstatus=3 then  ap.login_id end  Approve_By                                      
    from TBL_RFQ_HEAD rh                               
     left join TBL_USER ap on ap.row_id=rh.approve_user                                      
    inner join TBL_RFQ_VENDOR_EMAIL ve on ve.row_id2rfq_head=rh.row_id                                      
    inner join  TBL_BUS_CUST bc on bc.row_id=ve.vendor2bus_cust                                      
    left join tbl_rfq_Entry re on re.row_id2rfq_head=ve.row_id2rfq_head and re.row_id2bus_cust=ve.vendor2bus_cust                                      
    and ve.round_counter=re.round                                      
    left join TBL_RFQ_CHARGES rc on rc.row_id2rfq_entry=re.row_id                                      
    WHERE rh.row_id=@sCondition                                      
  group by   ap.login_id,re.submit_status,ve.row_id2rfq_head,re.row_id  ,ve.vendor2bus_cust ,bc.cust_name  ,ve.round_counter,ve.approve_status,rh.rfq_status,ve.OpsStatus ,re.remark                                     
   )X                                       
   left join                                       
   ( SELECT * FROM ( select amount,row_id2rfq_entry, ch.title                                      
         from TBL_RFQ_CHARGES rc inner join TBL_CHRG_HEAD ch on ch.row_id=rc.row_id2chrg_head                                      
         inner join TBL_RFQ_ENTRY en on en.row_id=rc.row_id2rfq_entry                                      
         where rc.row_id2rfq_head=@sCondition and en.submit_status=1                                      
       )Tab1 PIVOT (SUM(amount) FOR [title] IN (                                      
       [Base freight],[Lr charges],[Fuel surcharges],[Stopover charges],[Vehicle deviation charges],[Expediate chargess],                                      
       [Union area charges],[Detention charges @ origin],[Detention charges @ destination],[Mathadi charges],[Warai charges],                                      
       [Crossdock charges],[Others])) AS Tab2                                        
   )Y on x.row_id2rfq_entry=Y.row_id2rfq_entry                                      
   where isnull(x.row_id2rfq_entry ,0)<>0                                      
   order by Amount asc,round desc                                      
  END                                      
  IF(@sOpr='TRANS_MAIL_DETAILS')                                      
  BEGIN                                      
   select  ROW_NUMBER()over(order by (select 1))as SrNo,rh.row_id,rh.rfq_id,rv.vendor2bus_cust,                                      
   bc.cust_name as Transporter,rv.vendor_email as Email ,                                      
   row_id2indent_head,ih.lr_id Indent,rv.round_counter rfq_round,rv.row_id VenEmailRowId,                                      
   re.row_id rfq_entry_row_id,                                       '<div style="text-align: left;">'                                      
   +'<p><span style="font-size: 10pt; font-family: Verdana,sans-serif;">Dear Associate,</span></p>'                                      
   +'<p><span style="font-size: 10pt; font-family: Verdana,sans-serif;">Refer to below details, we request you to please see the link of RFQ, you need to click on the same link and provide best rates for movement.<br />You&nbsp;will get a Shipment profil
  
    
      
        
           
           
              
                
                  
                    
                      
                        
                           
                           
                              
                                
                                  
                                    
e &amp; other details in the same link. We are looking forward to your best quotes considering the delivery timeline.</span></p>'                                      
   +'<p><span style="font-size: 10pt; font-family: Verdana,sans-serif;">Please provide separate per trip quote as per below movement</span></p>'                                      
   +'<p><span style="font-family: Verdana,sans-serif; font-size: 10pt;"><strong>                                      
   <a href="LINK_REPLACE" target="_blank" rel="noopener">LINK : LINK_REPLACE</a>                                 
   </strong></span></p>'                                      
   +'<p><strong><u><span style="font-size: 11pt; font-family: Verdana,sans-serif;color:red;">Please ensure Availability of lash belts and tarpaulins.</span></u></strong></p>'                                      
   +'<p><span style="font-size: 10pt; font-family: Verdana,sans-serif;">Quote Submission Date &amp; Time :- Today within 6hrs after receiving an RFQ</span></p>'                                      
   +'<p><strong><u><span style="font-size: 10pt; font-family: Verdana,sans-serif;">Your immediate reply with a competitive quote will be highly appreciable.</span></u></strong></p>'                                      
   +'<p><span style="font-size: 10pt; font-family: Verdana,sans-serif;">Any further clarity required, please revert back to us.</span></p>'                                      
   +'</div>'                                      
   +'<p><u></u><u></u> <br /><br /><strong>Thanks and regards<br />'                                      
   +'<img src="https://lh6.googleusercontent.com/Rfytv26tPXnC8DNlfb4m0wPTKXonCbwMQqiHs0bY9iX0WVYMVK4hNV0LHiWEgFr0dlhl_vn9I6VaylTH4j0rvSPXLEBSABOp_oWZ4M9hmajSC8Aj1-R0K0wAiHBQylo15OJN3OAW" width="171" height="48" style="border: none;" class="fr-fic fr-dii" 
  
    
              
>                      
                        
                             
'                                      
   +'</strong></p>' MAIL_BODY                                      
                                      
   from TBL_RFQ_ENTRY re                                       
   inner join TBL_RFQ_HEAD rh on rh.row_id=re.row_id2rfq_head    
   inner join TBL_RFQ_VENDOR_EMAIL rv on rv.row_id=row_id2rfq_vendor_email                                      
   inner join TBL_BUS_CUST bc on bc.row_id=rv.vendor2bus_cust            
   left join TBL_INDENT_HEAD ih on ih.row_id=rh.row_id2indent_head                                      
   where rv.row_id2rfq_head=@sCondition and rv.OpsStatus=0;                                      
  END                                        
  IF(@sOpr='RFQ_CHRG_TEMPLET_BY_RFQ')                                      
  BEGIN                                      
   DECLARE @nIndentRowId1 Int,@nRfqRowId1 int;                                      
   SELECT @nRfqRowId1=row_id,@nIndentRowId1=row_id2indent_head from TBL_RFQ_HEAD where row_id=@sCondition;                                      
   DECLARE @tempData1 TABLE (Id INT,Amount Float,Title Varchar(200))                                      
   INSERT INTO @tempData1                                      
   select Id,isnull(Amount,0)Amount,Title FROM                                      
   (                                    
    select 1 Id,sum(isnull(lc.amount,0))Amount,'Customer Billing Base Freight / Revenue' as 'Title'                                       
    from TBL_LR_CHARGES  lc                                      
    inner join TBL_CHRG_HEAD ch on ch.row_id=lc.lr_chrg_hd2chrg_hd                                      
    inner join TBL_LR_HEAD lr on lr.row_id=lc.lr_chrg_item2lr_head                                      
    where ch.chrg_code  in('@FRT')                                      
    and lr.indentid2Indent_Head=@nIndentRowId1                                      
                                      
    UNION ALL                                      
                                      
    select 2 Id,sum(isnull(lc.amount,0))Amount,'Fuel surcharges' as 'Title'                                       
    from TBL_LR_CHARGES  lc                                      
    inner join TBL_CHRG_HEAD ch on ch.row_id=lc.lr_chrg_hd2chrg_hd                                      
    inner join TBL_LR_HEAD lr on lr.row_id=lc.lr_chrg_item2lr_head                                      
    where ch.chrg_code  in('@FSC')                                      
    and lr.indentid2Indent_Head=@nIndentRowId1                                      
                                      
    UNION ALL                                      
                                      
    select 3 Id,sum(isnull(lc.amount,0))Amount,'Vendor Payment Charges / Cost' as 'Title'                                       
    from TBL_RFQ_CHARGES  lc                                      
    inner join TBL_RFQ_ENTRY re on re.row_id=lc.row_id2rfq_entry                                      
    inner join TBL_CHRG_HEAD ch on ch.row_id=lc.row_id2chrg_head                                      
    inner join TBL_RFQ_HEAD rh on rh.row_id=  lc.row_id2rfq_head                                       
    inner join TBL_RFQ_VENDOR_EMAIL rv on rh.row_id=  rv.row_id2rfq_head                                      
    where ch.chrg_code  in('@FRT','@CHR')                                      
    and rh.row_id=@nRfqRowId1                                      
    and isnull(rv.approve_status,0)=1                                      
    and isnull(re.approve_status,0)=1                                      
                                      
  --UNION ALL                 
                                      
    --select 4 Id,sum(isnull(lc.amount,0))Amount,'Fuel surcharges' as 'Title'                                       
    --from TBL_RFQ_CHARGES  lc                                      
    --inner join TBL_RFQ_ENTRY re on re.row_id=lc.row_id2rfq_entry                                      
    --inner join TBL_CHRG_HEAD ch on ch.row_id=lc.row_id2chrg_head                                      
    --inner join TBL_RFQ_HEAD rh on rh.row_id=  lc.row_id2rfq_head                                       
    --inner join TBL_RFQ_VENDOR_EMAIL rv on rh.row_id=  rv.row_id2rfq_head                                      
    --and rv.vendor2bus_cust=lc.row_id2bus_cust                                      
    --where ch.chrg_code  in('@FSC')                                      
    --and rh.row_id=@nRfqRowId1                                      
    --and isnull(rv.approve_status,0)=1                                      
    --and isnull(re.approve_status,0)=1                                      
                                          
   )x                                      
                                         
   DECLARE @fLrCharges1 FLOAT,@fRfqCharges1 FLOAT;                                      
   select @fLrCharges1=sum(Amount) from @tempData1 where Id in (1,2)                                      
   select @fRfqCharges1= sum(Amount) from @tempData1 where Id in (3,4)                                      
                                      
   INSERT INTO @tempData1 SELECT 5,@fLrCharges1- @fRfqCharges1 ,'Profit in INR'                                      
   INSERT INTO @tempData1 SELECT 6,case when (@fLrCharges1-@fRfqCharges1)>0 then 100 * (@fLrCharges1-@fRfqCharges1)/@fLrCharges1 else 0 end,'Profit in %'                                      
   SELECT Id,cast(Amount as decimal(18,2))Amount ,Title FROM @tempData1 ORDER by Id asc;                                       
  END                                      
  IF(@sOpr='RFQ_CHRG_TEMPLET')                                      
  BEGIN                                      
   DECLARE @nIndentRowId Int;                                      
   SELECT @nIndentRowId=row_id from TBL_INDENT_HEAD where row_id=@sCondition;                            
   DECLARE @tempData TABLE (Id INT,Amount Float,Title Varchar(200))                                      
   INSERT INTO @tempData                                      
   select Id,isnull(Amount,0)Amount,Title FROM                                      
   (                                      
    select 1 Id,sum(isnull(lc.amount,0))Amount,'Customer Billing Base Freight / Revenue' as 'Title'                                       
    from TBL_LR_CHARGES  lc                                      
    inner join TBL_CHRG_HEAD ch on ch.row_id=lc.lr_chrg_hd2chrg_hd                                      
    inner join TBL_LR_HEAD lr on lr.row_id=lc.lr_chrg_item2lr_head                                     
    where ch.chrg_code  in('@FRT')                                      
    and lr.indentid2Indent_Head=@nIndentRowId                                      
                                      
    UNION ALL                                      
                                      
    select 2 Id,sum(isnull(lc.amount,0))Amount,'Fuel surcharges' as 'Title'                                       
    from TBL_LR_CHARGES  lc                                      
    inner join TBL_CHRG_HEAD ch on ch.row_id=lc.lr_chrg_hd2chrg_hd                                      
    inner join TBL_LR_HEAD lr on lr.row_id=lc.lr_chrg_item2lr_head                                      
    where ch.chrg_code  in('@FSC')                                      
    and lr.indentid2Indent_Head=@nIndentRowId                                      
                                      
    UNION ALL                                      
                                      
    select 3 Id,sum(isnull(lc.amount,0))Amount,'Vendor Payment Charges / Cost' as 'Title'                                       
    from TBL_RFQ_CHARGES  lc                                      
    inner join TBL_RFQ_ENTRY re on re.row_id=lc.row_id2rfq_entry                                      
    inner join TBL_CHRG_HEAD ch on ch.row_id=lc.row_id2chrg_head                            
    inner join TBL_RFQ_HEAD rh on rh.row_id=  lc.row_id2rfq_head                                       
    inner join TBL_RFQ_VENDOR_EMAIL rv on rh.row_id=  rv.row_id2rfq_head                                      
    where ch.chrg_code  in('@FRT','@CHR')--not in('@ADV','@BAL')                              
    and rh.row_id2indent_head=@nIndentRowId                                      
    and isnull(rv.approve_status,0)=1                                      
    and isnull(re.approve_status,0)=1                                      
                                      
    --UNION ALL                                      
                                      
    --select 4 Id,sum(isnull(lc.amount,0))Amount,'Fuel surcharges' as 'Title'                                       
    --from TBL_RFQ_CHARGES  lc                                      
    --inner join TBL_RFQ_ENTRY re on re.row_id=lc.row_id2rfq_entry                                    
    --inner join TBL_CHRG_HEAD ch on ch.row_id=lc.row_id2chrg_head                                      
    --inner join TBL_RFQ_HEAD rh on rh.row_id=  lc.row_id2rfq_head                                       
    --inner join TBL_RFQ_VENDOR_EMAIL rv on rh.row_id=  rv.row_id2rfq_head                --and rv.vendor2bus_cust=lc.row_id2bus_cust                              
    --where ch.chrg_code  in('@FSC')                                  
    --and rh.row_id2indent_head=@nIndentRowId                                      
    --and isnull(rv.approve_status,0)=1                                    
    --and isnull(re.approve_status,0)=1                                      
                                          
   )x                                      
                                         
   DECLARE @fLrCharges FLOAT,@fRfqCharges FLOAT;                                      
   select @fLrCharges=sum(Amount) from @tempData where Id in (1,2)                                      
   select @fRfqCharges= sum(Amount) from @tempData where Id in (3,4)                                      
                                      
   INSERT INTO @tempData SELECT 5,@fLrCharges- @fRfqCharges ,'Profit in INR'                                      
   INSERT INTO @tempData SELECT 6,case when (@fLrCharges-@fRfqCharges)>0 then 100 * (@fLrCharges-@fRfqCharges)/@fLrCharges else 0 end,'Profit in %'                                      
   SELECT Id,cast(Amount as decimal(18,2))Amount,Title FROM @tempData ORDER by Id asc;                                  
  END                                      
  IF(@sOpr='VALIDATE_ROUND_TRANS')                                      
  BEGIN                                      
  IF EXISTS                                      
    (SELECT * from TBL_RFQ_ENTRY                                        
 where row_id2rfq_head=@sCondition                   
 AND row_id2bus_cust=@sCondition1                   
 And round=@sCondition2 and isnull(submit_status,0)=1)                                    
 BEGIN                                                
    SELECT 0 STATUS,* from TBL_RFQ_ENTRY                                        
    where row_id2rfq_head=@sCondition                   
    AND row_id2bus_cust=@sCondition1                   
    And round=@sCondition2 and isnull(submit_status,0)=1;                                      
    END                                      
    ELSE                                       
    BEGIN                                   
    declare @aRfq_round int;                                  
    select @aRfq_round=Rfq_round from TBL_RFQ_HEAD where row_id=@sCondition                                  
  --2 meance link expire                                  
    --SELECT case when @aRfq_round>round then 2 else  1 end as  STATUS,* from TBL_RFQ_ENTRY                                        
    SELECT case when @aRfq_round>round then 2 else  1 end as  STATUS,* from TBL_RFQ_ENTRY                                        
    where row_id2rfq_head=@sCondition AND row_id2bus_cust=@sCondition1 And round=@sCondition2 and isnull(submit_status,0)=0;                                      
    END                                     
  END                                      
  IF(@sOpr='GET_APPROVE_CONTROL')                                      
  BEGIN                                      
   declare @sUserRowIds varchar(max)                                      
   select top 1 @sUserRowIds=def_value from TBL_APP_CONFIG_VAR where var_name='RFQ_APPROVE_CONTROL'                                      
   select * from (                                      
   select * from dbo.SplitString (@sUserRowIds,',')                                       
   )x where item=@sCondition;                                  
  END                            
  IF(@sOpr='EDIT_DATA_EXPORT')                                      
  BEGIN                                      
   SELECT                           
   ROW_NUMBER()over(order by (select 1)) [Sr.No.],                          
   rf.rfq_id [RFQ No],                          
   case when isnull(rf.rfq_status,0)=2 Then 'Approve' when isnull(rf.rfq_status,0)=3 Then 'Cancelled' else 'Initiated' end Rfq_Status,                          
   ap.login_id [Approve By],                           
   rf.rfq_date[RFQ Date],                          
   ih.lr_id Indent,                                      
                             
   fcity.city_name [From City],                          
   tcity.city_name [To City],                          
   ven.cust_name [Approved Transporter],                          
   vt.type_id as [Vehicle Type],                          
   dbo.jwf_fn_getAppListElm_Name(rf.service_type2app_list_elm) as [Service Type],                          
                          
   rf.cargo_diamention[Cargo Diam.],rf.cargo_weight [Cargo Wt]                                      
     ,(select  sum(amount) from tbl_rfq_charges where row_id2rfq_head=rf.row_id and row_id2bus_cust=ve.vendor2bus_cust-- and row_id2rfq_entry=2
	 ) [Transporter Based Freight]                                             
   FROM TBL_RFQ_HEAD RF                               
   left join TBL_RFQ_VENDOR_EMAIL ve on ve.row_id2rfq_head=rf.row_id and ve.approve_status=1                          
   left join TBL_BUS_CUST ven on ven.row_id=ve.vendor2bus_cust                          
   left join TBL_USER ap on ap.row_id=rf.approve_user                                     
   LEFT JOIN TBL_INDENT_HEAD ih on ih.row_id=RF.row_id2indent_head                                        
left join TBL_VEHICLE_TYPE vt on vt.row_id= rf.row_id2veh_type                                        
   left join TBL_CITY fcity on fcity.row_id=rf.from_city_id2city                                    
   left join TBL_CITY tcity on tcity.row_id=rf.to_city_id2city                                      
   WHERE 1 = (case when @sCondition='' then 1  when @sCondition<>'' and exists( SELECT items FROM  dbo.Split(@sCondition, ',') where items=RF.row_id) then 1 else 0 end)                                         
   and 1 = (case when @sCondition1='' then 1  when @sCondition1<>'' and exists( SELECT items FROM  dbo.Split(@sCondition1, ',') where items=RF.rfq_id) then 1 else 0 end)                                         
  END                                      
                                      
END--[SELECT DATA]                                      
BEGIN--[Bind Cmbx]                                      
  IF(@sOpr='INDENT_NO')                                         
  BEGIN                                            
     SELECT ih.row_id,ih.lr_id as Indent_Id,                                      
     cor.cust_name as 'Consinor',con.cust_name 'Consinee'                                      
     FROM TBL_INDENT_HEAD ih                                       
     inner join TBL_BUS_CUST con on con.row_id=ih.lr_con2bc_cust                                      
     inner join TBL_BUS_CUST cor on cor.row_id=ih.lr_cor2bc_cust                                      
     order by ih.creation_dt desc;                                      
  END                                       
  IF(@sOpr='ORIGIN_CITY')                          
  BEGIN                                            
     SELECT oc.row_id,oc.city_name as O_City FROM TBL_CITY oc;                                      
  END                                            
  IF(@sOpr='DESTINATION_CITY')      
  BEGIN                                            
     SELECT dc.row_id,dc.city_name as D_City FROM TBL_CITY dc;                                      
  END                                      
  IF(@sOpr='VEHICLE_TYPE')                                          
  BEGIN                                            
     SELECT vt.row_id,vt.type_id as Veh_Type            
     FROM TBL_VEHICLE_TYPE vt inner join TBL_INDENT_HEAD ih on ih.vehicletype_trans2app_elm=vt.row_id                                      
     --vehicletype_trans2app_elm servicetype_trans2app_elm;                                      
  END                                      
  IF(@sOpr='SERVICE_TYPE')                                        
  BEGIN                                            
     select distinct el.row_id,el.name 'ServiceType' from TBL_APP_LIST_ELM el                                       
     inner join TBL_INDENT_HEAD ih on ih.servicetype_trans2app_elm=el.row_id                                      
     --where el.list_elm2app_list in (                                      
     --select row_id from TBL_APP_LISt ls inner join TBL_INDENT_HEAD ih on ih.servicetype_trans2app_elm=ls.row_id where list_ref='LR_TYPES')                                      
  END                                        
  IF(@sOpr='TRANSPORTER')                                          
  BEGIN                                     
       IF(ISNULL(@sCondition1,'')='')                          
    BEGIN                                  
     select ROW_NUMBER()over(order by (select 1))as SrNo,bc.row_id,bc.cust_name as Transporter,bc.email_id as Email   ,0 Checks                      
     from TBL_BUS_CUST bc                                       
     where bc.bc_type2app_elm in (                                      
     select row_id from TBL_APP_LIST_ELM where elm_ref in('OTHER_VENDOR','VEHICLE_AGENT'))  and   bc.bc_status2app_elm=268435547          
     and 1 = (case when @sCondition='' then 1  when @sCondition<>'' and exists( SELECT items FROM  dbo.Split(@sCondition, ',') where items=bc.row_id) then 1 else 0 end);                                  
  END                                  
  ELSE                                  
  BEGIN                                  
   select ROW_NUMBER()over(order by (select 1))as SrNo,bc.row_id,bc.cust_name as Transporter,bc.email_id as Email  ,0 Checks                                  
     from TBL_BUS_CUST bc                                       
     where bc.bc_type2app_elm in (                                      
     select row_id from TBL_APP_LIST_ELM where elm_ref in('OTHER_VENDOR','VEHICLE_AGENT'))    and   bc.bc_status2app_elm=268435547                                        
     and 1 = (case when @sCondition='' then 1  when @sCondition<>'' and exists( SELECT items FROM  dbo.Split(@sCondition, ',') where items=bc.row_id) then 1 else 0 end)                                                                                      
  
    
      
        
     and bc.row_id not in (select row_id2bus_cust from TBL_RFQ_ENTRY where row_id2rfq_head=@sCondition1 and isnull(submit_status,0)=0 );                                  
  END                     
  END                                      
END--[Bind Cmbx]                                      
if(@Sopr='CANCEL_RFQ')                                      
BEGIN            
  --alter table tbl_rfq_head add Rfq_Cancel_By bigint,Rfq_Cancel_At datetime,Rfq_Cancel_Reason varchar(max);          
  update tbl_rfq_head set            
  rfq_status=3,          
  Rfq_Cancel_Reason=@sCondition1,          
  Rfq_Cancel_By=@nCreatedUserId,          
  Rfq_Cancel_At=getdate()          
  where row_id=@sCondition;            
END            
END 