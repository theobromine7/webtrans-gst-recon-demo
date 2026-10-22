if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_generateCase') and type = 'P')
begin
   drop procedure lgt_sp_generateCase;
end

go

-- lgt_sp_generateCase 268718024, 'LAR', 'SHORT'
CREATE proc [dbo].[lgt_sp_generateCase]        
( @nDocRowId int,              
 @sDocType varchar(30),
 @sCaseType varchar(30)
 )            
        
as        
begin   
declare @sCaseTitle varchar(8000), @sCaseDescription varchar(8000),@nCaseDef int, 
		@nUser int, @nBranch int, @sBranch varchar(50),  @nObjId int, @sDocNo varchar(50);
if (@sDocType ='LAR' and @sCaseType='Short')
	declare @nShortQuantity int, @sLrId varchar(500), @nIsFinal int;
	select  @nCaseDef=24, @nObjId=119;

	select @sDocNo=lar_numer, @nBranch =lar_created2branch, @nUser= lar_created2user, @nIsFinal=is_edit from tbl_lar_head where row_id =@nDocRowId;
	select @nShortQuantity= sum(ShortQuantity) from tbl_lar_details where lar_details2lar_head= @nDocRowId;

	select caseId from [Cases] where case2casedefinition=@nCaseDef and doc_foc_row_id = @nDocRowId and doc_obj_id=@nObjId

	IF @nIsFinal>0 and @nShortQuantity >0 and not exists (select caseId from [Cases] where case2casedefinition=@nCaseDef and doc_foc_row_id = @nDocRowId and doc_obj_id=@nObjId)
	BEGIN 
		
		select @sBranch = branch_name from tbl_branch where row_id = @nBranch;

		set @sCaseTitle='Short Quantity Received Number: '+ cast (@nShortQuantity as varchar)+' in '+@sBranch+' and LAR NOs ' + @sDocNo;
		set @sCaseDescription= @sCaseTitle; --'against user name: anwar1	Short Quantity Received Number:  1   in branch: WALUJ ,  against user name: anwar1, against LAR no:  15WLJ000677 and LR No:  15250017447';
		
		insert into [cases] (Title,    [Description],     CategoryId, PriorityId, SLA,StatusId,  
							 CreateDate,CreatedBy,ActionRequired, ActionInput, LockType, DocType,
							 UserId, BranchId, case2casedefinition, doc_foc_row_id, doc_obj_id
							 )
					values(	@sCaseTitle ,@sCaseDescription	,2	,     2	,          2 ,    1	,
						getdate()	,@nUser  ,2	,2	,'Lock'	,'LAR'	,
						 @nUser	, @nBranch ,@nCaseDef	, @nDocRowId	,	@nObjId 
						)
		declare @nCaseRowId int = @@identity;
		insert into tbl_impacted_docs (foc_row_id,  foc_obj_id, impacteddoc2case,  doc_no)
								values(@nDocRowId, @nObjId,   @nCaseRowId,        @sDocNo )
	END
end    
  
go	


--select * from tbl_lar_head where lar_numer='75000023834'
--delete from cases where doc_foc_row_id = 268718024
--select * from tbl_impacted_docs where foc_row_id = 268718024