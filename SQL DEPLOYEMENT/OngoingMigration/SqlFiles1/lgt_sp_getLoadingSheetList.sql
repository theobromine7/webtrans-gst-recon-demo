if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getLoadingSheetList' and type = 'P')
begin
   drop procedure lgt_sp_getLoadingSheetList;
end

go
--  lgt_sp_getLoadingSheetList 268436325,'%%',-1,-1,1,null,null,null
CREATE procedure lgt_sp_getLoadingSheetList          
 --@FromDate DATE ,                                                                                                                          
 --   @ToDate DATE,     
 --@nLoginBranch INT = 0,     
 --@nLoginUser INT = 0,     
 --@sUmbrellaSearchText VARCHAR(30),      
 --@lIsShowOpenReceiptList BIT   
  @nLoginBranch INT,
    @sUmbrellaSearchText VARCHAR(MAX) = '%',
    @TransportMode INT = -1,
    @Vehicle INT = -1,
    @lIsShowOpenList BIT = 1,   
    @fromDate DATETIME = NULL,
    @toDate DATETIME = NULL,
    @nLoginUser INT = NULL
as          
begin     
 select top 200     
    a.row_id as RowId,       
    a.ls_no as [LS No],      
       ---a.ls_create_dt_time as [Create Date],
	  FORMAT(a.ls_create_dt_time, 'dd/MM/yyyy') AS  [Create Date]
	   , isnull(vm.rto_no,'') as [Vehicle No],
    isnull(fromBranch.branch_name ,'') as [From  Branch],    
    isnull(toBranch.branch_name,'') as [To Branch]    
   , isnull(c.salutation +c.fname,'') as [Executive]    
   
	   , isnull(a.ls_remarks,'') as [Remark]    

 from  TBL_LOADINGSHEET_HEAD    
  a     
 left join TBL_BRANCH fromBranch on a.ls_frmbr2branch = fromBranch.row_id    
 left join TBL_BRANCH toBranch on a.ls_tobranch2branch = toBranch.row_id    
 left join TBL_VEHICLE_MASTER vm on a.ls_vehicleno2vehicle = vm.row_id    
 left join TBL_CONTACT c on a.ls_executive2contact = c.row_id    
 where     
   (@sUmbrellaSearchText = '%' OR     
    a.ls_no like @sUmbrellaSearchText OR    
    fromBranch.branch_name like @sUmbrellaSearchText OR    
    toBranch.branch_name like @sUmbrellaSearchText     
     
 )    
 AND (
            @fromDate IS NULL
            OR a.ls_create_dt_time >= DATEADD(DAY, DATEDIFF(DAY, 0, @fromDate), 0)
        )
        AND (
            @toDate IS NULL
            OR a.ls_create_dt_time < DATEADD(DAY, DATEDIFF(DAY, 0, @toDate) + 1, 0)
        )
 and a.ls_frmbr2branch=@nLoginBranch
 AND (
            @Vehicle = -1
            OR a.ls_vehicleno2vehicle = @Vehicle
        )

 AND
(
    (@lIsShowOpenList = 1 AND ISNULL(a.is_gdm_create, 0) = 0)  
 OR (@lIsShowOpenList = 0 AND ISNULL(a.is_gdm_create, 0) = 1)  
)
 order by a.row_id desc;          
end;    
