
--  change data type  int to bit 

ALTER TABLE TBL_BRANCH ALTER column hub_status bit 
ALTER TABLE TBL_BRANCH ALTER column [offline] bit 
ALTER TABLE TBL_BRANCH ALTER column franchiselock bit 
ALTER TABLE TBL_BRANCH ALTER column isfmbranch bit 

--  add new column

ALTER TABLE TBL_BRANCH ADD is_online_print bit 
ALTER TABLE TBL_BRANCH ADD branches2ledgersBank int 








   

  
  
  


