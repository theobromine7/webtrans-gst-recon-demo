
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_GetBranchDistance' and type = 'P')
begin
   drop procedure lgt_sp_GetBranchDistance;
end

go 



--      lgt_sp_GetBranchDistance 268436373  ,   268436490  

CREATE PROCEDURE lgt_sp_GetBranchDistance
    @nFromBranchID INT,
    @nToBranchID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 	
 Distance as DistanceValue

    FROM tbl_BranchToBranch
    WHERE From_branch2branch = @nFromBranchID
      AND To_branch2branch = @nToBranchID;
END
GO








