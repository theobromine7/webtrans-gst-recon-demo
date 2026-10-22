--sp_helptext lgt_sp_getDistanceMasterEntityGraph

if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_getDistanceMasterEntityGraph') and type = 'P')
begin
   drop procedure lgt_sp_getDistanceMasterEntityGraph;
end

go
create PROCEDURE lgt_sp_getDistanceMasterEntityGraph    -- lgt_sp_getDistanceMasterEntityGraph 0, 2017  
    @Flag INT,             -- 0 for BranchToBranch, 1 for BranchToArea, 2 for PincodeToPincode    
    @nEntityRowId INT      -- Define the data type of @nEntityRowId    
AS    
BEGIN    
    SET NOCOUNT ON;    
    
    IF @Flag = 0    
    BEGIN    
        -- Fetch data from tbl_BranchToBranch    
        SELECT 
		    B2B.row_id,    
           B2B.From_branch2branch as FromBranch_Code,    
           fr.branch_name AS FromBranch_Text,    
           B2B.To_branch2branch as ToBranch_Code,    
           tb.branch_name AS ToBranch_Text,  
           B2B.Distance AS distance    
        FROM    
            tbl_BranchToBranch B2B
			 inner join tbl_branch fr with (nolock) on B2B.From_branch2branch=fr.row_id  
             inner join TBL_BRANCH tb with (nolock) on B2B.To_branch2branch =tb.row_id    
        WHERE     
           B2B.row_id = @nEntityRowId;    
     END    
    ELSE IF @Flag = 1    
     BEGIN    
        -- Fetch data from tbl_BranchToArea 
		SELECT 
		    B2A.row_id,    
           B2A.From_branch2branch as FromBranch_Code,    
           fr.branch_name AS FromBranch_Text,    
           B2A.To_area2area as ToArea_Code,    
           tb.[name] AS ToArea_Text,  
            B2A.Is_Oda AS is_Oda,  
           B2A.Distance AS distance    
        FROM    
            tbl_BranchToArea B2A
			 inner join tbl_branch fr with (nolock) on B2A.From_branch2branch= fr.row_id  
             inner join TBL_AREA tb with (nolock) on B2A.To_area2area = tb.row_id    
        WHERE     
           B2A.row_id = @nEntityRowId;   
     
    END    
    ELSE IF @Flag = 2    
    BEGIN   
	
	    SELECT 
		    P2P.row_id,    
           P2P.From_pincode2area as FromPincode_Code,    
           fr.[name] AS FromPincode_Text,    
           P2P.To_pincode2area as ToArea_Code,    
           tb.[name] AS ToArea_Text,  
            P2P.Is_Oda AS is_Oda , 
           P2P.Distance AS distance    
        FROM    
            tbl_PincodeToPincode P2P
			 inner join tbl_area fr with (nolock) on P2P.From_pincode2area= fr.row_id  
             inner join TBL_AREA tb with (nolock) on P2P.To_pincode2area = tb.row_id    
        WHERE     
           P2P.row_id = @nEntityRowId;   
     
    END     
         
    ELSE
    BEGIN    
        -- Handle invalid flag value    
        RAISERROR('Invalid flag value. Please use 0, 1, or 2.', 16, 1);    
        RETURN;    
    END   
END