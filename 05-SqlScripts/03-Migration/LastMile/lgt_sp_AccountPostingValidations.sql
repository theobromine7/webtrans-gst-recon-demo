  if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_AccountPostingValidations') and type = 'P')
	drop procedure lgt_sp_AccountPostingValidations;

go	    
        
CREATE proc [dbo].[lgt_sp_AccountPostingValidations]                      
(@Vmaster_Row_id int  , @Rout varchar(150) output   )           
              
as          
        
Begin         
 -- set    @Vmaster_Row_id = 273467822      
   --check dr amount <> cr amount        
 set @Rout = ''        
 declare  @Dramount float,@Cramount float,@LedgerRowids varchar(max)        
    set @Dramount = isnull((select sum(amount) from tbl_voucher_detail s  with (nolock)        
       where voucherdetail2vmaster = @Vmaster_Row_id and vch_amt_type2app_elm=268435687 ),0)        
    set @Cramount =isnull( (select sum(amount) from tbl_voucher_detail s  with (nolock)        
       where voucherdetail2vmaster = @Vmaster_Row_id and vch_amt_type2app_elm =268435634 ),0)        
       
   --insert    into vmm1709   values( @Vmaster_Row_id  ,@Dramount  ,@cramount  )      
         
         
 if @Dramount <> @cramount     
 begin          
   set @Rout =' Dr CR amount not matching , save process aborted'         
   goto ExitProc           
 end--dr not equal to cR     
   
  
 --     declare @Ledgerchk int    
 --     set @Ledgerchk = isnull((select top 1 voucherdetail2ledgers from tbl_voucher_detail s  with (nolock)        
 --      where voucherdetail2vmaster = @Vmaster_Row_id  and  not exists         
 --      (select l.row_id from tbl_ledgers l   with (nolock)  where voucherdetail2ledgers = l.row_id)),0)        
         
        
 --if @Ledgerchk >=0         
 --   begin         
 -- set @Rout = ' Ledger not set Properly, save process aborted'        
 --       goto ExitProc           
 -- end -- ledger not found        
        
        
 ExitProc:        
       
           
End        
        
    go
