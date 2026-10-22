

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getIndendInfoForRFQ') and type = 'P')

begin
   drop procedure lgt_sp_getIndendInfoForRFQ;
end
  
go
--   lgt_sp_getIndendInfoForRFQ 2627  select * from TBL_INDENT_HEAD
CREATE procedure lgt_sp_getIndendInfoForRFQ  
@nIndentRowId int
 
as  
Begin 

  Select 
  ih.row_id,   
ih.row_id  IndentHead_Code,ih.lr_id  IndentHead_Text,
CRARE.area_belongs2city  FromCity_Code,(select city_name from tbl_city where CRARE.area_belongs2city  = row_id) FromCity_Text,
ConARE.area_belongs2city   ToCity_Code,(select city_name from tbl_city where  ConARE.area_belongs2city   = row_id) ToCity_Text,
ih.lr_vehicle_type2app_elm  VehicleType_Code,(select type_id from tbl_vehicle_type where ih.lr_vehicle_type2app_elm  = row_id) as VehicleType_Text,
ih.lr_type2app_elm  ServiceType_Code,(select name from tbl_app_list_elm where  ih.lr_type2app_elm = row_id) as ServiceType_Text,  
  ih.TotalPlanned_CBM  cargo_diamention,
  Convert(float,0) cargo_diamention,

 ih.lr_total_weight cargo_weight 
  from TBL_INDENT_HEAD ih                                             
  LEFT JOIN TBL_BUS_CUST bc with(nolock) ON ih.lr_cor2bc_cust = bc.row_id --Consinor                                                                                
  LEFT JOIN TBL_BUS_CUST bc2 with(nolock) ON ih.lr_con2bc_cust = bc2.row_id --Consinee                                       
  LEFT JOIN TBL_ADDRESS CRADD WITH (NOLOCK) ON  CRADD.row_id = BC.bc2primary_addr                                                                                      
  LEFT JOIN TBL_AREA CRARE WITH (NOLOCK) ON CRARE.ROW_ID = CRADD.ADDRESS2AREA                   
  LEFT JOIN TBL_ADDRESS ConADD WITH (NOLOCK) ON  ConADD.row_id = BC2.bc2primary_addr                                                                                                
  LEFT JOIN TBL_AREA ConARE WITH (NOLOCK) ON ConARE.ROW_ID = ConADD.ADDRESS2AREA                                  
 Where ih.row_id= @nIndentRowId 

 end