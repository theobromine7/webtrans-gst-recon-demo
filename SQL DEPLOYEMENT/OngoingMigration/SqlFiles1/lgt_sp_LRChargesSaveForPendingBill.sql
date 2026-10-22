if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_LRChargesSaveForPendingBill') and type = 'P')
begin
   drop procedure lgt_sp_LRChargesSaveForPendingBill;
end

go


  
CREATE proc [dbo].[lgt_sp_LRChargesSaveForPendingBill]                                   
(@LRJson varchar(max),    
@LoginBranchId int)                                 
 as    
 begin    
		if(@LRJson <> '')                                        
			 begin                      
			  --  LR charges change start                                        
			DECLARE @nchrgCounts int = 0, @nchrgIndex int = 0 , @nLrRowId int, @nBpBooking int;              
			DECLARE @lr_data TABLE (     RowId int,LrRowId INT,     Amount float,     ChargeHeadRowID int,ChargeBpElmID int );                      
                      
			INSERT INTO @lr_data (RowId,LrRowId, Amount, ChargeHeadRowID,ChargeBpElmID) SELECT row_number() over(order by LrRowId asc) as row_num, LrRowId, Amount, ChargeHeadRowID,ChargeBpElmID FROM OPENJSON(@LRJson) WITH (     LrRowId INT '$.LrRowId',       
			Amount float '$.Amount',     ChargeHeadRowID int '$.ChargeHeadRowID',ChargeBpElmID int '$.ChargeBpElmID' );                      
			  
			  SELECT @nLrRowId=LrRowId, @nBpBooking =ChargeBpElmID FROM @lr_data;

			  set @nchrgCounts = @@rowcount;                                      
			   set @nchrgIndex = 1;                          
			  while (@nchrgIndex <= @nchrgCounts)                                     
						   begin                                      
                                  
							  declare @LRID int,@Amount float,@ChargeHeadRowID int,@ChargeBpElmID int;                              
							select top 1 @LRID=ISNULL(LrRowId,0),@Amount=ISNULL(Amount,0),@ChargeHeadRowID=ISNULL(ChargeHeadRowID,0),@ChargeBpElmID=ISNULL(ChargeBpElmID,0) from @lr_data where RowId=@nchrgIndex                                    
							 if not exists(select top 1 row_id from TBL_LR_CHARGES LC with(nolock) where lr_chrg_bp2app_elm=@ChargeBpElmID and lr_chrg_item2lr_head=@LRID and lr_chrg_hd2chrg_hd=@ChargeHeadRowID)                            
						  begin            
						  declare @TBL_LR_CHARGES_row_id bigint  
						  declare @aa table (id bigint );  
								insert into @aa  Exec [jwf_sp_getNewRowId] 'lr_charges'  
								SELECT @TBL_LR_CHARGES_row_id=id from @aa  
									 insert into TBL_LR_CHARGES (row_id,amount,billedas_type_id,billed_rowid,paid_status,foc_row_id,foc_obj_id,lr_chrg_hd2chrg_hd,lr_chrg_item2lr_head,lr_chrg_bp2app_elm,lr_chrg_bp_owner2branch,lr_against_bp2app_elm,createdate,updatedate)                   
                 
									 values (@TBL_LR_CHARGES_row_id,@Amount,1,0,1,@LRID,20,@ChargeHeadRowID,@LRID,@ChargeBpElmID,@LoginBranchId,@ChargeBpElmID,GETDATE(),GETDATE())                                    
                           
						  end     
						  else    
						  begin    
						  update TBL_LR_CHARGES set amount=@Amount,updatedate=GETDATE() where lr_chrg_bp2app_elm=@ChargeBpElmID and lr_chrg_item2lr_head=@LRID and lr_chrg_hd2chrg_hd=@ChargeHeadRowID    
						  end    
      
							set @nchrgIndex=@nchrgIndex+1;      
						   end     
                               
			 -- LR charges change End 
			 --Update Total amount to lr head
			 update tbl_lr_head set grand_total = (select sum(isnull(amount,0)) from tbl_lr_charges where lr_chrg_item2lr_head = @nLrRowId and lr_chrg_bp2app_elm=@nBpBooking) where row_id =@nLrRowId;
			 end      
 end