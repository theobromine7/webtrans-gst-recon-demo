   


   if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getMainGroupMasterList') and type = 'P')
   begin
    drop procedure lgt_sp_getMainGroupMasterList;
   end
   go
   
   --   lgt_sp_getMainGroupMasterList  '%%'  
       
     create PROCEDURE lgt_sp_getMainGroupMasterList (  
   
       @sUmbrellaSearchText varchar(100)  
     )  
     AS  
     BEGIN  
       SELECT TOP 1000   
       
      mg.row_id,   
     isnull(mg.groupname,'') AS GroupName,
     isnull(mg.pnature,'') AS Nature,
     isnull(mg.posted,'') AS Posted, 
     isnull(mg2.groupname,'') AS MainGroupName,
     isnull(ac.[name],'') AS Company 
         
       FROM TBL_MAINGROUP mg
   	
      left join TBL_BUS_ACC ac on ac.row_id = mg.maingroup2bus_acc   
      left join TBL_MAINGROUP mg2 on mg2.row_id = mg.maingroup2maingrp   
       
      WHERE   
       mg.groupname LIKE '%' + @sUmbrellaSearchText + '%'  
         
       ORDER BY mg.row_id DESC;  
     END;  
   
   





  
  
  
  
  
  
  
      
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  
  