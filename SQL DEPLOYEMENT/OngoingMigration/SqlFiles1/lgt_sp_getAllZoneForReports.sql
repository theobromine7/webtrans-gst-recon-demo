  

  if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getAllZoneForReports' and type = 'P')
begin
   drop procedure lgt_sp_getAllZoneForReports;
end

go
create procedure lgt_sp_getAllZoneForReports(  
 @nTopRows int,  
 @sUserSearchText varchar(30),  
 @sUmbrellaSearchText varchar(30),  
 @sExcludeRowIds varchar(2000),
  @sDivision varchar(2000)='0'
)     
as  
begin   

 


select DISTINCT   
       
		dept.row_id as DivisionCode,
		dept.name as DivisionText,
		reg.row_id as Code,
		reg.regionname as Text
  from TBL_BUS_DEPT  DEPT  INNER JOIN 
TBL_M2M_M2M_BRNCH2DEPT M2MD WITH (NOLOCK)  ON M2MD.row_id_102 = DEPT.row_id INNER JOIN 
tbl_branch cb WITH (NOLOCK) ON  CB.row_id = M2MD.row_id_12  inner join 

TBL_REGION Reg with (nolock) on Reg.row_id = cb.branch_region2region 
where    EXISTS (
            SELECT 1 FROM fn_String_To_Table(@sDivision, ',', 1)
            WHERE val = dept.row_id
        )
		or @sDivision='0'
 order by reg.regionname 

end;  
  