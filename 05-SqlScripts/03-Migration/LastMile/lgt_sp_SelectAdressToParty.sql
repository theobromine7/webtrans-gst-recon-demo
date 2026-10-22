  GO
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectAdressToParty') and type = 'P')
begin
   drop procedure lgt_sp_SelectAdressToParty;
end

go        
                                                                 
CREATE procedure [dbo].[lgt_sp_SelectAdressToParty]                                  
(                                     
@nTopRows int=200,                                                                                    
 @sUserSearchText varchar(30),                                                                                    
 @sUmbrellaSearchText varchar(30),                                                                                    
 @sExcludeRowIds varchar(2000),                                                                                    
 @sCustRowId varchar(15)     =''    
	
                                                                            
                                                                                     
)                                                                                     
as                                   
 
                  
if @sUserSearchText ='%' begin  set @nTopRows =10000 end                
SET NOCOUNT ON;                                 
begin                                                   
              set @sCustRowId=CAST(@sCustRowId as int)              
  declare                                            
  @nTopRows_Sniff int=@nTopRows,                                                                                    
  @sUserSearchText_Sniff varchar(30)=@sUserSearchText,                                                                                    
  @sUmbrellaSearchText_Sniff varchar(30)= @sUmbrellaSearchText,                                                                                    
  @sExcludeRowIds_Sniff varchar(2000)=@sExcludeRowIds,                                                                                    
  @sCustRowId_Sniff varchar(15)=@sCustRowId                                                              
         declare @Tablename varchar(max);
--select @Tablename=ISNULL(def_value,'TBL_ADDRESS') from TBL_APP_CONFIG_VAR where var_name='LGT_TAKE_ADRESS_TABLE_FOR_CR'
		 select 
		 md.row_id as Code,
		 isnull(md.line1,'')  as Text,
		 isnull(md.pincode,'')  as PinCode
		  ,st.row_id as SCode,
		 isnull(st.state_name,'')  as SText
		 from TBL_ADDRESS md 
		 inner join tbl_state st on st.row_id=md.address2state
		 where md.address2bus_cust=@sCustRowId
 end   
  
go