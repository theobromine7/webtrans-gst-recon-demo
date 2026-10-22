if exists(select 1 from sys.objects where lower(name) = lower('lgt_GCwise_CashinvoicePosting_bookingStock') and type = 'P')
begin
   drop procedure lgt_GCwise_CashinvoicePosting_bookingStock;
end

go         
       
 --update tbl_lr_head set lr_chrg2chrg_tmpl = 1 (for old lrs)
	  create proc [lgt_GCwise_CashinvoicePosting_bookingStock]
	  as  
	  begin 
			declare @PendData as table (lrrowid int,rowindx int identity(1,1))
			insert into @PendData select row_id from tbl_lr_head where lr_id ='222'
		
				   declare @cntlrc as int, @startcnt as int =1        
				   set @cntlrc = (select count(*) from @PendData)      
					declare @lrrowid int 
			  while @startcnt<= @cntlrc 
			  begin
				set @lrrowid = (select lrrowid from @PendData where rowindx = @startcnt)
				exec  [lgt_GCwise_CashinvoicePosting] @lrrowid
			  set @startcnt = @startcnt+1
			  end 
		  end
	  go