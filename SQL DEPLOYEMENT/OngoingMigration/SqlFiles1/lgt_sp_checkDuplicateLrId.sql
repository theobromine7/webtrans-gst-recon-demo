if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_checkDuplicateLrId') and type = 'P')
begin
   drop procedure lgt_sp_checkDuplicateLrId;
end

go  
    -- lgt_sp_checkDuplicateLrId "808363473,268793384" ,''
CREATE PROCEDURE lgt_sp_checkDuplicateLrId
    @sAddedGCRowIds VARCHAR(MAX)
	,@outputparameter varchar(max) output
   -- ,@ChHDID INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @presentlrrowid INT;
    DECLARE @lr_id VARCHAR(50);

    -- Check if any of the added LR row_ids are already present in TBL_CHALLEN_DETAILS_SALES
    IF EXISTS (
        SELECT 1
        FROM dbo.SplitString(@sAddedGCRowIds, ',') AS LRS
        CROSS APPLY (
            SELECT TRY_CAST(LRS.item AS INT) AS row_id
        ) AS Casted
        WHERE EXISTS (
            SELECT 1
            FROM TBL_CHALLEN_DETAILS_SALES CDS
            WHERE CDS.chal_for2challr_head = Casted.row_id
             -- AND CDS.chal_for2chal_head != @ChHDID
              AND CDS._f_obj_id = 1002
        )
    )
    BEGIN
        
        SELECT TOP 1 @presentlrrowid = CDS.chal_for2challr_head
        FROM TBL_CHALLEN_DETAILS_SALES CDS
        INNER JOIN dbo.SplitString(@sAddedGCRowIds, ',') AS LRS
            ON TRY_CAST(LRS.item AS INT) = CDS.chal_for2challr_head
        WHERE
		--CDS.chal_for2chal_head != @ChHDID
         -- AND 
		  CDS._f_obj_id = 1002;

        SELECT @lr_id = lr_id 
        FROM tbl_lr_head 
        WHERE row_id = @presentlrrowid;
		print 'ot1'
        SET @outputparameter = 
            'Cash Invoice Already Created for LR lr_id: ' + ISNULL(@lr_id, 'UNKNOWN');

            
		print 'ot2'
       
        

        RETURN ;
    END
END;