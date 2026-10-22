  GO
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectStateToParty') and type = 'P')
begin
   drop procedure lgt_sp_SelectStateToParty;
end

go        
                                                                 
CREATE procedure [dbo].[lgt_sp_SelectStateToParty]                                  
(                                     
@nTopRows int=200,                                                                                    
 @sUserSearchText varchar(30),                                                                                    
 @sUmbrellaSearchText varchar(30),                                                                                    
 @sExcludeRowIds varchar(2000),                                                                                    
 @AdressRowId varchar(15)     =''    
	
                                                                            
                                                                                     
)                                                                                     
as                                   
 
                  
if @sUserSearchText ='%' begin  set @nTopRows =10000 end                
SET NOCOUNT ON;                                 
begin                                                   
        set @AdressRowId=CAST(@AdressRowId as int)              
                                                              
         
		 select top (@nTopRows)
		 st.row_id as Code,
		 isnull(st.state_name,'')  as Text
		 ,isnull(md.gst_no,'')  as GSTNO
		
		 from TBL_ADDRESS md 
		 inner join tbl_state st on st.row_id=md.address2state
		 where md.row_id=@AdressRowId
 end   
  
go