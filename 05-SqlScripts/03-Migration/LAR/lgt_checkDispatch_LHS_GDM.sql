if exists(select 1 from sys.objects where lower(name) = lower('lgt_checkDispatch_LHS_GDM') and type = 'P')
begin
   drop procedure lgt_checkDispatch_LHS_GDM;
end

go

          
      
                
----lgt_checkDispatch_LHS_GDM 268436304,807246890,0    
--DECLARE @get VARCHAR(20);        
        
--EXEC lgt_checkDispatch_LHS_GDM        
--  268436108,807246890,        
-- @get output        
        
--SELECT @get         
    
    
CREATE proc lgt_checkDispatch_LHS_GDM     
@LoginBranch int,    
@LHSId int,    
@IsOk int output    
as    
begin    
declare @IsOkK int    
set @IsOkK=0;      
 declare @countAddLHSBranch int,@countAddLHSBranchindex int;      
     declare @aBranchRowIds table (                                
      SeqIndexNo int,                            
   row_id int primary key,                                
      linked_dt datetime2,    
   seq_no int,    
   eta datetime2,    
   eta_hours_mins varchar(250),    
   lhs_route2lhs_head int,    
   RouteAddressBranch_Code int,    
   RouteAddressBranch_Text varchar(50),    
     RouteViaBranch_Code int,    
  RouteViaBranch_Text varchar(50),    
   RouteStatus_Code int,    
   RouteStatus_Text varchar(50),    
   parked_datetime datetime2, dispatched_datetime datetime2, actual_distance_traveled float, distance float, isfinalbr int    
    
   );                             
                            
    insert into @aBranchRowIds (SeqIndexNo ,                            
   row_id ,                                
      linked_dt ,    
   seq_no ,    
   eta ,    
   eta_hours_mins ,    
   lhs_route2lhs_head ,    
   RouteAddressBranch_Code ,    
   RouteAddressBranch_Text,    
     RouteViaBranch_Code ,    
  RouteViaBranch_Text ,    
   RouteStatus_Code ,    
   RouteStatus_Text ,    
   parked_datetime , dispatched_datetime , actual_distance_traveled , distance , isfinalbr )        
    
select     
                cast(row_number() over(order by a.seq_no) as int)-1 as SeqIndexNo,    
                a.row_id, a.linked_dt, a.seq_no, a.eta, a.eta_hours_mins, a.lhs_route2lhs_head,     
                a.lhs_route_add2branch as RouteAddressBranch_Code, (select branch_name from tbl_branch where row_id = a.lhs_route_add2branch) as RouteAddressBranch_Text,    
                a.lhs_via_br_2branches as RouteViaBranch_Code, (select branch_name from tbl_branch where row_id = a.lhs_via_br_2branches) as RouteViaBranch_Text,    
                a.lhs_route_status2app_list_elm as RouteStatus_Code, (select name from tbl_app_list_elm where row_id = a.lhs_route_status2app_list_elm) as RouteStatus_Text,    
                a.parked_datetime, a.dispatched_datetime, a.actual_distance_traveled, a.distance, a.isfinalbr     
        from tbl_lhs_route_seq a    
        where a.lhs_route2lhs_head = @LHSId;    
  set @countAddLHSBranch = @@rowcount;      
  declare @seqLBranch int,@originBranch int    
  select @seqLBranch=SeqIndexNo,@originBranch=RouteAddressBranch_Code from @aBranchRowIds where RouteViaBranch_Code=@LoginBranch    
  if @seqLBranch=1    
  begin    
   set @IsOkK=1;    
  end    
  else    
  begin    
   if not exists (select top 1 row_id from @aBranchRowIds where  dispatched_datetime is not null and SeqIndexNo < @seqLBranch)    
   begin    
    set @countAddLHSBranchindex = 1;      
   end    
   else    
   begin    
   select top 1 @countAddLHSBranchindex = SeqIndexNo from @aBranchRowIds where  dispatched_datetime is not null and SeqIndexNo <@seqLBranch order by SeqIndexNo desc    
    set @countAddLHSBranchindex=@countAddLHSBranchindex+1    
   end    
   declare @isloop bit    
   set @isloop=1;  
    if exists (select top 1 row_id from @aBranchRowIds where SeqIndexNo > @countAddLHSBranchindex and dispatched_datetime is not null)   
  begin  
  set @isloop=0;    
  end  
  else  
  begin  
    
 --set @countAddLHSBranchindex = @seqLBranch;                         
     while (@countAddLHSBranchindex < @seqLBranch)                          
     begin     
        if @isloop=1     
       begin    
          declare @lastsBranchID int;    
          select top 1 @lastsBranchID=RouteViaBranch_Code from @aBranchRowIds where SeqIndexNo=@countAddLHSBranchindex    
          if exists (select top 1 row_id from @aBranchRowIds where SeqIndexNo=@countAddLHSBranchindex and dispatched_datetime is null)    
         begin    
         if not exists(select top 1 GH.row_id from TBL_LHS_DET LD with(nolock) inner join TBL_GDM_HEAD GH with(nolock) on GH.row_id=LD.lhs_gdm2gdm_head    
         where LD.lhs_det2lhs_head=@LHSId and GH.gdm_to_br2branch =@lastsBranchID)    
         begin    
          --set @isloop=1;    
          print 'ok'    
         end    
         else    
         begin    
          set @isloop=0;    
         end    
         end    
         else    
         begin    
          set @isloop=0;    
         end    
       end    
      set @countAddLHSBranchindex=@countAddLHSBranchindex+1                        
      end     
  
  end  
    
      if @isloop=0    
      begin    
      set @IsOkK=0    
      end    
      else    
      begin    
      set @IsOkK=1    
      end    
    end    
    
      
  set @IsOk=@IsOkK    
    
  end    
