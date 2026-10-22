
--lgt_sp_SelectIndentForRFQ 50,'%','%','',0
  
  --select lr_type2app_elm,lr_vehicle_type2app_elm,* from TBL_INDENT_HEAD where lr_id='IP00000033'
  --select * from TBL_APP_LIST_ELM where row_id=268635542
IF EXISTS (SELECT 1 FROM sys.objects WHERE LOWER(name) = LOWER('lgt_sp_SelectIndentForRFQ') AND type = 'P')
BEGIN
    DROP PROCEDURE lgt_sp_SelectIndentForRFQ;
END
GO

CREATE procedure [dbo].[lgt_sp_SelectIndentForRFQ] (                        
 @nTopRows int,                        
 @sUserSearchText varchar(30),                        
 @sUmbrellaSearchText varchar(30),                        
 @sExcludeRowIds varchar(2000)                    
 ,@sLoginBranchRowId int   =0                 
)                        
as                            
begin try        
                     
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                        
      
  if @sUmbrellaSearchText = '' set @sUmbrellaSearchText = '%';
 --SELECT top (@nTopRows)   ih.row_id Code,ih.lr_id as Text                                   
 --    FROM TBL_INDENT_HEAD ih   
  
 Select top (@nTopRows)  ih.row_id Code,ih.lr_id as Text  ,    
ih.row_id  IndentHead_Code,ih.lr_id  IndentHead_Text,  
CRARE.area_belongs2city  FromCity_Code,(select city_name from tbl_city where CRARE.area_belongs2city  = row_id) FromCity_Text,  
ConARE.area_belongs2city   ToCity_Code,(select city_name from tbl_city where  ConARE.area_belongs2city   = row_id) ToCity_Text,  
ih.lr_vehicle_type2app_elm  VehicleType_Code,(select type_id from tbl_vehicle_type where ih.lr_vehicle_type2app_elm  = row_id) as VehicleType_Text,  
ih.lr_type2app_elm  ServiceType_Code,(select name from tbl_app_list_elm where  ih.lr_type2app_elm = row_id) as ServiceType_Text,    
  ih.TotalPlanned_CBM  cargo_diamention, ih.lr_total_weight cargo_weight   
  from TBL_INDENT_HEAD ih                                               
  LEFT JOIN TBL_BUS_CUST bc with(nolock) ON ih.lr_cor2bc_cust = bc.row_id --Consinor                                                                                  
  LEFT JOIN TBL_BUS_CUST bc2 with(nolock) ON ih.lr_con2bc_cust = bc2.row_id --Consinee                                         
  LEFT JOIN TBL_ADDRESS CRADD WITH (NOLOCK) ON  CRADD.row_id = BC.bc2primary_addr                                                                                        
  LEFT JOIN TBL_AREA CRARE WITH (NOLOCK) ON CRARE.ROW_ID = CRADD.ADDRESS2AREA                     
  LEFT JOIN TBL_ADDRESS ConADD WITH (NOLOCK) ON  ConADD.row_id = BC2.bc2primary_addr                                                                                                  
  LEFT JOIN TBL_AREA ConARE WITH (NOLOCK) ON ConARE.ROW_ID = ConADD.ADDRESS2AREA    
 where 
 lr_id like @sUmbrellaSearchText  
 and  ih.lr_type2app_elm=268635542
     and ih.row_id not in (select row_id2indent_head from tbl_rfq_head)

     order by ih.creation_dt desc;    
goto Normal_Exit;                        
                        
Custom_Error_Exit:                        
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                        
                        
Normal_Exit:                        
                        
end try                            
begin catch                             
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                        
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                        
end catch; 
