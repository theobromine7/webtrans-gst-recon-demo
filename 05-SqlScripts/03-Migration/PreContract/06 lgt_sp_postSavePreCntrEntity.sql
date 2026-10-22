  

Alter procedure lgt_sp_postSavePreCntrEntity(  
   @nPreCntrHeadRowId int,  
   @lIsNewPreCntrEntry bit,     
   @nLoginBranchRowId int,    
   @sFinancialYear varchar(4),     
   @sAddedRowIds varchar(max),    
   @sDeletedRowIds varchar(max) 
)     
as  
begin   
   declare @sCustomErrMsg varchar(500) = '', @Maxpre_contract_no varchar(20) = ''; 

     

      Set @Maxpre_contract_no=(Select  Max(pre_contract_no) from tbl_pre_Contract_head Where Convert(nvarchar(10),Format(created_date,'yyMM'))=Convert(nvarchar(10),Format(Getdate(),'yyMM')) )

	  if isnull(@Maxpre_contract_no,'') =''
		 begin
		 Set @Maxpre_contract_no=  Convert(nvarchar(10),Format(Getdate(),'yyMM')+'0001')
		 end
		 else
		 begin
		 set @Maxpre_contract_no=@Maxpre_contract_no+1
		 end

        Update  tbl_pre_Contract_head Set pre_contract_no =  @Maxpre_contract_no Where Row_Id=@nPreCntrHeadRowId And isnull(pre_contract_no,0)=0
		Update tbl_pre_Contract_head Set cntr_status2app_elm=( Case When Isnull(IsApproved,0)=1 then 268435662 else 268435661 end) Where Row_Id=@nPreCntrHeadRowId 
		
		 goto Normal_Exit;  

		  
  
  --If(Select Count(*) from  tbl_pre_Contract_head Where row_id=2010 And Isnull(IsApproved,0)=1 ) >0
  --begin
  --Exec Sp_CreateCntrFromPreCntr  @nPreCntrHeadRowId
  --end
   --print 'Updated GC counts - Added, Updated = ' + cast(@nAddedGcUpdated as varchar) + ' , ' + cast(@nDeletedGcUpdated as varchar);  
  
Custom_Error_Exit:  
   throw 50001, @sCustomErrMsg, 0;  
  
Normal_Exit:  
  
end;  
  