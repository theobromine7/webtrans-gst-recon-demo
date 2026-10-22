--sp_helptext lgt_sp_getDistanceViewList

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getDistanceViewList') and type = 'P')
begin
   drop procedure lgt_sp_getDistanceViewList;
end

go
create PROCEDURE lgt_sp_getDistanceViewList    
    @Flag INT, -- 0 for BranchToBranch, 1 for BranchToArea, 2 for PincodeToPincode    
   @sUmbrellaSearchText varchar(30) = '%'   
AS    
BEGIN    
    SET NOCOUNT ON;    
    
    IF @Flag = 0    
    BEGIN    
        -- Fetch data from tbl_BranchToBranch    
        SELECT    
             TBB.row_id,    
            FR.branch_name AS [From Branch] ,    
            TB.branch_name AS  [To Branch],  
            TBB.Distance AS Distance    
        FROM    
            tbl_BranchToBranch  TBB 
			INNER JOIN TBL_BRANCH FR on TBB.From_branch2branch = FR.row_id
			INNER JOIN TBL_BRANCH TB on TBB.To_branch2branch = TB.row_id
   where        
    (FR.branch_name LIKE '%' + @sUmbrellaSearchText + '%')  
  OR (TB.branch_name LIKE '%' + @sUmbrellaSearchText + '%') 
					         order by TBB.row_id desc;           
    END  
	      
    ELSE IF @Flag = 1    
    BEGIN    
        -- Fetch data from tbl_BranchToArea    
        SELECT    
             TBA.row_id,    
            FR.branch_name AS [From Branch] ,    
            TB.[name] AS  [To Area],  
            TBA.Distance AS Distance,
			TBA.Is_Oda AS [Is ODA]    
        FROM    
            tbl_BranchToArea  TBA 
			INNER JOIN TBL_BRANCH FR on TBA.From_branch2branch= FR.row_id
			INNER JOIN TBL_AREA TB on TBA.To_area2area = TB.row_id
   where        
    (FR.branch_name LIKE '%' + @sUmbrellaSearchText + '%')  
  OR (TB.[name] LIKE '%' + @sUmbrellaSearchText + '%') 
					         order by TBA.row_id desc; 
							 
  END    
    ELSE IF @Flag = 2    
    BEGIN    
        -- Fetch data from tbl_PincodeToPincode    
        SELECT    
             P2P.row_id,    
            FR.pincode AS [From Pincode] ,    
            TB.pincode AS  [To Pincode],  
            P2P.Distance AS Distance,
			P2P.Is_Oda AS [Is ODA]    
        FROM    
            tbl_PincodeToPincode  P2P 
			INNER JOIN TBL_AREA FR on P2P.From_pincode2area = FR.row_id
			INNER JOIN TBL_AREA TB on P2P.To_pincode2area = TB.row_id
   where        
    (FR.pincode LIKE '%' + @sUmbrellaSearchText + '%')  
  OR (TB.pincode LIKE '%' + @sUmbrellaSearchText + '%') 
					         order by P2P.row_id desc; 
							 
 END    
    ELSE    
    BEGIN    
        -- Handle invalid flag value    
        RAISERROR('Invalid flag value. Please use 0, 1, or 2.', 16, 1);    
        RETURN;    
    END    
END