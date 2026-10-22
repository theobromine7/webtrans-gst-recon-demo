  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectBranchMulti') and type = 'P')
begin
   drop procedure lgt_sp_SelectBranchMulti;
end
go  
 -- exec [lgt_sp_SelectBranchMulti] 200,'%','','',268435584,0
Create procedure [dbo].[lgt_sp_SelectBranchMulti]        
(                        
 @nTopRows int,                        
 @sUserSearchText varchar(30),                        
 @sUmbrellaSearchText varchar(30),                        
 @sExcludeRowIds varchar(2000) ,                 
 @LoginUserRowId  int =0 ,
 @ExcludeCode VARCHAR(max) = ''
)      
                   
as                            
begin try                            
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                    
  declare @AdminRowId int;
  select @AdminRowId= row_id from tbl_access_class where title like '%Admin%'
  --select @AdminRowId
	  select  a.row_id as Code, a.branch_name as Text from tbl_branch a                        
	  where  
	      (
            ISNULL(@ExcludeCode, '') = ''
            OR a.row_id NOT IN (
                SELECT TRY_CAST(items AS INT) FROM dbo.Split(@ExcludeCode, ',')
                WHERE ISNUMERIC(items) = 1
            )
        )
        AND (
            -- Check if user is Admin
            (SELECT user2access_cls FROM tbl_user WHERE row_id = @LoginUserRowId) = @AdminRowId

            -- OR user has working branch access
            OR a.row_id IN (
                SELECT wrk_branch2branch
                FROM TBL_CNTCT_WRKNG_BRNCH
                WHERE wrkng_cntact2contact IN (
                    SELECT row_id FROM tbl_contact WHERE contact_user2user = @LoginUserRowId
                )
            )
        )
        AND a.branch_name LIKE @sUserSearchText
    ORDER BY a.branch_name;
--	    (
--    ISNULL(@ExcludeCode, '') = '' 
--    OR a.row_id NOT IN (
--        SELECT TRY_CAST(items AS INT) FROM dbo.Split(@ExcludeCode, ',')
--        WHERE ISNUMERIC(items) = 1
--    )
--)  
--and   (SELECT user2access_cls FROM tbl_user WHERE row_id = @LoginUserRowId) = @AdminRowId or
--row_id in (select wrk_branch2branch from TBL_CNTCT_WRKNG_BRNCH where wrkng_cntact2contact in (select row_id from tbl_contact where  contact_user2user = @LoginUserRowId))
--and a.branch_name like @sUserSearchText    order by a.branch_name  
            
goto Normal_Exit;         
                      
Custom_Error_Exit:                        
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                
                         
Normal_Exit:              
                      
end try                            
begin catch                             
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                        
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                        
end catch;