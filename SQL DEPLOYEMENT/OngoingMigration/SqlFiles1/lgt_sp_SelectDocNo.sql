if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_sp_SelectDoc') and type = 'P')
	drop procedure lgt_sp_SelectDoc;	
	
go


-- lgt_sp_SelectDoc 2000,'%','%%','',268436333,'LHS'
create procedure lgt_sp_SelectDoc(
    @nTopRows INT,
	@sUserSearchText VARCHAR(30),
	@sUmbrellaSearchText VARCHAR(30),
	@sExcludeRowIds VARCHAR(2000),
	@nLoginBranch INT,
	@sDocType VARCHAR(10)
)
as  
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
begin try    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';

	IF OBJECT_ID('tempdb..#DocList') IS NOT NULL
            DROP TABLE #DocList;

			CREATE TABLE #DocList
        (
            RowId INT NOT NULL,
            DocNo VARCHAR(100) NULL,
            VendorName VARCHAR(200) NULL,
            VehicleNo VARCHAR(100) NULL,
            BranchName VARCHAR(200) NULL
        );

		INSERT INTO #DocList (RowId, DocNo, VendorName, VehicleNo, BranchName)
		EXEC lgt_sp_getDoc 
            @nLoginBranch = @nLoginBranch,
            @sUmbrellaSearchText = @sUmbrellaSearchText,
            @sDocType = @sDocType;
			
			CREATE NONCLUSTERED INDEX IX_DocList_DocNo ON #DocList(DocNo);

	SELECT TOP (@nTopRows)
	 RowId as Code,
       DocNo as Text,
	   VendorName,
    VehicleNo,
    BranchName
     --ISNULL(VendorName, '') + ' - ' + ISNULL(VehicleNo, '') + ' - ' + ISNULL(BranchName, '')
    FROM #DocList
    WHERE @sUserSearchText = '%' OR DocNo LIKE @sUserSearchText
    ORDER BY DocNo;

	IF OBJECT_ID('tempdb..#DocList') IS NOT NULL
            DROP TABLE #DocList;

Custom_Error_Exit:
	raiserror (@sCustomErrMsg, 0, 0) with nowait;

Normal_Exit:
end try    
begin catch  
	select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
	raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;

go