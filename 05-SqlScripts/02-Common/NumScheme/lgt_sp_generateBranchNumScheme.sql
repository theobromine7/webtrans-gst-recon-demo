if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_generateBranchNumScheme') and type = 'P')
begin
   drop procedure lgt_sp_generateBranchNumScheme;
end

go
                
                  
CREATE procedure [dbo].lgt_sp_generateBranchNumScheme(                        
 @Branch_rowid int                        
)                         
as                        
begin
		declare @NewBr int  
		set @NewBr =0  
		select @NewBr =   branch_row_id  from s_gdm_num_scheme WITH (NOLOCK) where branch_row_id =@Branch_rowid  
		if @NewBr = 0     
		begin  
		insert into s_gdm_num_scheme values ( @Branch_rowid ,1 )  
		end  
  
		set @NewBr =0  
		select @NewBr =   branch_row_id  from s_lhs_num_scheme WITH (NOLOCK) where branch_row_id =@Branch_rowid  
		if @NewBr = 0     
		begin  
		insert into s_lhs_num_scheme values ( @Branch_rowid ,1 )  
		end  
 END