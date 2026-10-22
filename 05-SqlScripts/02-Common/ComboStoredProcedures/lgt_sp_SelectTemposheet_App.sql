if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectTemposheet_App') and type = 'P')
begin
   drop procedure lgt_sp_SelectTemposheet_App;
end

go          
      
   -- lgt_sp_SelectTemposheet_App    100,'%','%','',268436339,'2615700155'
CREATE procedure [dbo].lgt_sp_SelectTemposheet_App (                
 @nTopRows int,                
 @sUserSearchText varchar(30),                
 @sUmbrellaSearchText varchar(30),                
 @sExcludeRowIds varchar(2000),            
 @sLoginBranchRowId int  ,
 @sDrsId varchar(20) 
)                
as                    
begin try                    
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                
      declare @tStatus int;          
           
   select @tStatus=a.row_id from TBL_APP_LIST_ELM a with(nolock)        
inner join TBL_APP_LIST b with(nolock) on a.list_elm2app_list=b.row_id        
where b.list_ref='TEMPO_SHEET_STATUS' and a.elm_ref='CREATED'        
          -- controlling branch logic
		      DECLARE @ControllingBrWiseLR INT=0;
    SELECT @ControllingBrWiseLR = def_value
    FROM tbl_app_config_var WITH (NOLOCK)
    WHERE var_name = 'ControlingBranch_Drs_Settlement';
    DECLARE @LoginBranchControllingBranch VARCHAR(15);
    SET @LoginBranchControllingBranch = '';

    IF @ControllingBrWiseLR = 1
    BEGIN
        SELECT @LoginBranchControllingBranch = rep_branch2branch
        FROM tbl_branch WITH (NOLOCK)
        WHERE row_id = @sLoginBranchRowId;
    END
    ELSE
    BEGIN
        SET @LoginBranchControllingBranch = '1';
    END


     IF @ControllingBrWiseLR = 0
    BEGIN        
 select top (@nTopRows)                
  a.row_id as Code, a.temposheet_no as Text,  a.ts_vehicle2vehicle , b.rto_no    ,
  a.vendor2bus_Cust 
 ,isnull((select branch_name from tbl_branch brg where brg.row_id=a.tempo2godown),'') as GodownName
 from TBL_TEMPOSHEET_HEAD a with(nolock)      
 inner join tbl_vehicle_master b with(nolock)      
 on a.ts_vehicle2vehicle=b.row_id    
 where   a.temposheet_no like @sUserSearchText             
 and a.ts_from2branch =@sLoginBranchRowId            
 and a.ts_status2app_elm=@tStatus 
 and a.temposheet_no = @sDrsId
 order by a.temposheet_no;                
              END
    ELSE
    BEGIN
	 -- When Controlling Branch Logic Enabled
        SELECT  distinct TOP (@nTopRows)
            a.row_id AS Code,
            a.temposheet_no AS Text,
            a.ts_vehicle2vehicle , b.rto_no    ,
  a.temposheet_superviser2contact ,cust.fname + cust.lname AS Supervisor_text
  ,isnull((select branch_name from tbl_branch brg where brg.row_id=a.tempo2godown),'') as GodownName

        FROM TBL_TEMPOSHEET_HEAD a WITH (NOLOCK)
        INNER JOIN tbl_vehicle_master b WITH (NOLOCK)
            ON a.ts_vehicle2vehicle = b.row_id
        INNER JOIN tbl_branch br WITH (NOLOCK)
            ON a.ts_from2branch = br.row_id
        INNER JOIN tbl_branch cbr WITH (NOLOCK)
            ON br.rep_branch2branch = cbr.rep_branch2branch
		 LEFT   JOIN TBL_CONTACT cust  WITH (NOLOCK)
            ON cust.row_id = a.temposheet_superviser2contact
        WHERE a.temposheet_no LIKE @sUserSearchText
          AND cbr.rep_branch2branch = @LoginBranchControllingBranch
          AND a.ts_status2app_elm = @tStatus
		  and a.temposheet_no = @sDrsId
        ORDER BY a.temposheet_no;
    END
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


