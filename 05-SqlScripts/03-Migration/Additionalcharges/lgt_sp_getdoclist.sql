 --exec lgt_sp_getDoc @nLoginBranch = 268436333, @sUmbrellaSearchText = '%%', @sDocType = 'LHS';

if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getDoc' and type = 'P')
begin
   drop procedure lgt_sp_getDoc;
end
go
-- lgt_sp_getDoc 268436333,'%%','LHS'
create procedure lgt_sp_getDoc
	@nLoginBranch int,
	@sUmbrellaSearchText varchar(30),
	--@lIsShowOpenDocList bit,
	@sDocType varchar(10) 
as
begin
  SET NOCOUNT ON;

   -- Normalize doc type
    DECLARE @tDocType VARCHAR(10) = UPPER(ISNULL(@sDocType, ''));

	if upper(@tDocType) = 'LHS'
	begin
		select  
		lhsh.row_id as Code,
		lhsh.lhs_no as DocNo,
		bcst.cust_name As VendorName,
		vmst.rto_no As VehicleNo,
		brnch.branch_name As BranchName
		from tbl_lhs_head lhsh
		left join TBL_BUS_CUST bcst On lhsh.lhs_veh_vendor2bus_cust = bcst.row_id
		left join TBL_VEHICLE_MASTER vmst On lhsh.veh_no2vehicle_master = vmst.row_id
		left join TBL_BRANCH brnch On lhsh.lhs_org_br2branch = brnch.row_id
		where lhs_org_br2branch = @nLoginBranch
		And (
                @sUmbrellaSearchText = '%'
                or lhsh.lhs_no LIKE @sUmbrellaSearchText
              )
			return;
        end

			  if (@tDocType) = 'DRS'
			begin 
			select 
			tsh.row_id as Code,
			tsh.temposheet_no as Text,
			isnull(bcst.cust_name,'') as VendorName,
			vmst.rto_no as VehicleNo,
			brnch.branch_name as BranchName
			from TBL_TEMPOSHEET_HEAD tsh
			left join TBL_BUS_CUST bcst On tsh.vendor2bus_Cust = bcst.row_id
			left join TBL_VEHICLE_MASTER vmst On tsh.ts_vehicle2vehicle = vmst.row_id
			left join TBL_BRANCH brnch On tsh.ts_from2branch = brnch.row_id 
			where ts_from2branch = @nLoginBranch
			AND (
                @sUmbrellaSearchText = '%'
                OR tsh.temposheet_no LIKE @sUmbrellaSearchText
              )
			return;
	end

	       if (@tDocType) = 'LR'
		   begin 
		   select 
		   lrh.row_id as Code,
		   lrh.lr_id as Text,
		   isnull(cust.cust_name,'') as VendorName,
		   isnull(vchmst.rto_no,'') as VehicleNo,
		   isnull(br.branch_name,'') as BranchName
		   from tbl_lr_head lrh
		   left join TBL_BUS_CUST cust  On lrh.transport_vendor2bus_cust = cust.row_id
		   left join TBL_VEHICLE_MASTER vchmst On lrh.lr_vehicle2vehicle = vchmst.row_id
		   left join TBL_BRANCH br On lrh.lr_created_at2branch = br.row_id
		   where lr_created_at2branch = @nLoginBranch 
		   and lrh.lr_billing_status2app_elm = 268435481
		   AND (
                @sUmbrellaSearchText = '%'
                OR lrh.lr_id LIKE @sUmbrellaSearchText
              )
		   return;
end

 SELECT
        CAST(NULL AS INT) AS Code,
        CAST('' AS VARCHAR(100)) AS DocNo,
        CAST('' AS VARCHAR(200)) AS VendorName,
        CAST('' AS VARCHAR(100)) AS VehicleNo,
        CAST('' AS VARCHAR(200)) AS BranchName
    WHERE 1 = 0;
END

go
