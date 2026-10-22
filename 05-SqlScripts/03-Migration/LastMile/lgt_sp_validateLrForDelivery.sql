if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_validateLrForDelivery' and type = 'P')
begin
   drop procedure lgt_sp_validateLrForDelivery;
end

go
-- declare @sInvalidLrId varchar(8000); exec lgt_sp_validateLrForDelivery 001,'3684377260,368438853',@sInvalidLrId OUTPUT; select @sInvalidLrId 

create procedure lgt_sp_validateLrForDelivery(
   @nDrsRowId int,
   @sAddedGcRowIds  varchar(8000),   
  @sInvalidLrId varchar(8000) OUTPUT
)   
as
begin 
	set @sInvalidLrId= '';
	declare @DELIVERY_PLANNED int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERY_PLANNED');	 
	declare @DELIVERED int=dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED');
 
--select top 10 * from tbl_lr_head where lr_ops_status2app_elm in (@DELIVERY_PLANNED, @DELIVERED)
	select	@sInvalidLrId =@sInvalidLrId + ',' +a.lr_id--, c.temposheet_no
	from tbl_lr_head a 
		left join tbl_temposheet_det b on a.row_id = b.ts_det2lr_head 
		left join tbl_temposheet_head c on b.ts_det2ts_head = c.row_id
	where 
		  isnull( c.row_id,0) <> @nDrsRowId and
		   a.lr_ops_status2app_elm in (@DELIVERY_PLANNED, @DELIVERED)
		and   a.row_id in  (select  val from dbo.fn_String_To_Table(@sAddedGcRowIds,',',1));

		if len(@sInvalidLrId) > 2
	set  @sInvalidLrId = SUBSTRING(@sInvalidLrId,2 , len(@sInvalidLrId)-1);

	 
END