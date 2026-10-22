    
  if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getEntityGraph_MainGroupMaster') and type = 'P')
  begin
   drop procedure lgt_sp_getEntityGraph_MainGroupMaster;
  end
  go
  
  --    lgt_sp_getEntityGraph_MainGroupMaster 268435418 
    
  CREATE PROCEDURE lgt_sp_getEntityGraph_MainGroupMaster  
  (  
      @nEntityRowId INT   
  )  
  AS  
  BEGIN  
      SELECT TOP 1  
          mg.row_id,   
		  mg.groupname,
		  mg.pnature,
		  mg.posted,
		  mg.maingroup2maingrp AS MainGroupToMainGroup_Code,
		  main_gp.groupname AS MainGroupToMainGroup_Text,
		  mg.maingroup2bus_acc AS CompanyName_Code,
		  ba.[name] AS CompanyName_Text,
		  mg.isedit,
		  mg.grp_ref

          
      FROM  
          tbl_maingroup mg WITH (NOLOCK)   
		  LEFT JOIN TBL_BUS_ACC ba on ba.row_id = mg.maingroup2bus_acc
		  LEFT JOIN tbl_maingroup main_gp on main_gp.row_id = mg.maingroup2maingrp

      WHERE  
          mg.row_id = @nEntityRowId;  
  END



--           select * from tbl_maingroup
--           select * from tbl_bus_acc







