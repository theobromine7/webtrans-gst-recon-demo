/* 
	Date			: 30-10-2023, 04-12-2024
	SP Name		: lgt_sp_getNewGdmId
	Description	: Get new GDM id before saving new GDM document, if save failed counter is lost
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getNewGdmId' and type = 'P')
begin
   drop procedure lgt_sp_getNewGdmId;
end

go

create procedure lgt_sp_getNewGdmId(    
 @nLoginBranchRowId int,    
 @sFinancialYear varchar(4),    
 @sNewGdmId varchar(15) output    
)     
as    
begin    
set @sFinancialYear ='26'      
  
 declare @nCounterPadSize int = (select cast(def_value as int) from tbl_app_config_var where var_name = 'LGT_GDM_NUM_SCHEME_PADSIZE');    
 declare @sPadZeros varchar(10) = replicate('0',@nCounterPadSize), @nGdmNewCounter int = 0, @sGdmNewCounter varchar(15) = '', @sBranchId varchar(2) = '';    
     
	  IF NOT EXISTS
        (
            SELECT 1
            FROM s_gdm_num_scheme WITH (UPDLOCK, HOLDLOCK)
            WHERE branch_row_id = @nLoginBranchRowId
        )
        BEGIN
            INSERT INTO s_gdm_num_scheme
            (
              
                branch_row_id,
                gdm_counter
            )
            VALUES
            (
             
                @nLoginBranchRowId,
                1
            );
			end
 select @nGdmNewCounter = gdm_counter,     
  @sBranchId = (select branch_id from tbl_branch where row_id = @nLoginBranchRowId)    
 from s_gdm_num_scheme with (updlock, index(unique_gdm_num_scheme))    
 where branch_row_id = @nLoginBranchRowId;    
    
 update s_gdm_num_scheme     
 set gdm_counter = gdm_counter + 1     
 where branch_row_id = @nLoginBranchRowId;    
    
 set @sGdmNewCounter = format(@nGdmNewCounter, @sPadZeros);      
 set @sNewGdmId = concat(@sFinancialYear, @sBranchId, @sGdmNewCounter);     
end;


go

/*
	declare @sNewGdmId varchar(15) = '';
	exec lgt_sp_getNewGdmId 
		@nLoginBranchRowId = 268436378, @sFinancialYear = '23',
		@sNewGdmId = @sNewGdmId output

	select @sNewGdmId as NewGdmId;

	go
*/

