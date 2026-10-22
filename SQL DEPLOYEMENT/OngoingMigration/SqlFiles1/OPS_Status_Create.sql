IF NOT EXISTS ( SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'PARTS_REQUIRED' )
    BEGIN
INSERT INTO TBL_APP_LIST
(   row_id,
    name,
    list_ref,
    createdate,
    updatedate
)
VALUES
( (select max(row_id)+1 from TBL_APP_LIST ),
    'Parts_Required',
    'PARTS_REQUIRED',
    GETDATE(),
    GETDATE()
);
END

DECLARE @PartsRequiredListId INT;

SELECT @PartsRequiredListId = row_id
FROM TBL_APP_LIST
WHERE list_ref = 'PARTS_REQUIRED';

IF NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM
    WHERE elm_ref = 'INITIATED'
      AND list_elm2app_list = @PartsRequiredListId
)
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
    (row_id,name,pos,elm_ref,is_default,active,list_elm2app_list,createdate,updatedate)
    VALUES
    (
        (SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM),
        'Initiated',1,'INITIATED',1,1,@PartsRequiredListId,GETDATE(),GETDATE()
    );
END
/* Requested */
IF NOT EXISTS (
    SELECT 1 
    FROM TBL_APP_LIST_ELM
    WHERE elm_ref = 'REQUESTED'
      AND list_elm2app_list = @PartsRequiredListId
)
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate)
    VALUES
    (
        (SELECT ISNULL(MAX(row_id),0) + 1 FROM TBL_APP_LIST_ELM),
        'Requested', 2, 'REQUESTED', 1, 1,
        @PartsRequiredListId,
        GETDATE(), GETDATE()
    );
END

/* Issued */
IF NOT EXISTS (
    SELECT 1 
    FROM TBL_APP_LIST_ELM
    WHERE elm_ref = 'ISSUE_INITIATED'
      AND list_elm2app_list = @PartsRequiredListId
)
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate)
    VALUES
    (
        (SELECT ISNULL(MAX(row_id),0) + 1 FROM TBL_APP_LIST_ELM),
        'IssueInitiated', 3, 'ISSUE_INITIATED', 1, 1,
        @PartsRequiredListId,
        GETDATE(), GETDATE()
    );
END 
/* Issued */
IF NOT EXISTS (
    SELECT 1 
    FROM TBL_APP_LIST_ELM
    WHERE elm_ref = 'ISSUED'
      AND list_elm2app_list = @PartsRequiredListId
)
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate)
    VALUES
    (
        (SELECT ISNULL(MAX(row_id),0) + 1 FROM TBL_APP_LIST_ELM),
        'Issued', 4, 'ISSUED', 1, 1,
        @PartsRequiredListId,
        GETDATE(), GETDATE()
    );
END


/* Ordered */
IF NOT EXISTS (
    SELECT 1 
    FROM TBL_APP_LIST_ELM
    WHERE elm_ref = 'ORDERED'
      AND list_elm2app_list = @PartsRequiredListId
)
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate)
    VALUES
    (
        (SELECT ISNULL(MAX(row_id),0) + 1 FROM TBL_APP_LIST_ELM),
        'Ordered', 5, 'ORDERED', 1, 1,
        @PartsRequiredListId,
        GETDATE(), GETDATE()
    );
END


/* =========================
   APP LIST
   ========================= */
IF NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'REQUISION_STATUS'
)
BEGIN
    INSERT INTO TBL_APP_LIST
    (row_id, name, list_ref, createdate, updatedate)
    VALUES
    (
        (SELECT ISNULL(MAX(row_id),0) + 1 FROM TBL_APP_LIST),
        'RequisionStatus',
        'REQUISION_STATUS',
        GETDATE(),
        GETDATE()
    );
END

DECLARE @RequisitionStatusListId INT;

SELECT @RequisitionStatusListId = row_id
FROM TBL_APP_LIST
WHERE list_ref = 'REQUISION_STATUS';


/* =========================
   LIST ELEMENTS
   ========================= */

/* Initiated */
IF NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM
    WHERE elm_ref = 'INITIATED'
      AND list_elm2app_list = @RequisitionStatusListId
)
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
    (row_id,name,pos,elm_ref,is_default,active,list_elm2app_list,createdate,updatedate)
    VALUES
    (
        (SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM),
        'Initiated',1,'INITIATED',1,1,@RequisitionStatusListId,GETDATE(),GETDATE()
    );
END
IF NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM
    WHERE elm_ref = 'CLOSE'
      AND list_elm2app_list = @RequisitionStatusListId
)
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
    (row_id,name,pos,elm_ref,is_default,active,list_elm2app_list,createdate,updatedate)
    VALUES
    (
        (SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM),
        'Close',1,'CLOSE',1,1,@RequisitionStatusListId,GETDATE(),GETDATE()
    );
END

/* Approved */
IF NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM
    WHERE elm_ref = 'APPROVED'
      AND list_elm2app_list = @RequisitionStatusListId
)
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
	(row_id,name,pos,elm_ref,is_default,active,list_elm2app_list,createdate,updatedate)
    VALUES
    (
        (SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM),
        'Approved',2,'APPROVED',1,1,@RequisitionStatusListId,GETDATE(),GETDATE()
    );
END


/* Rejected */
--IF NOT EXISTS (
--    SELECT 1 FROM TBL_APP_LIST_ELM
--    WHERE elm_ref = 'REJECTED'
--      AND list_elm2app_list = @RequisitionStatusListId
--)
--BEGIN
--    INSERT INTO TBL_APP_LIST_ELM
--	 (row_id,name,pos,elm_ref,is_default,active,list_elm2app_list,createdate,updatedate,IsNOnGSTItem)
--    VALUES
--    (
--        (SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM),
--        'Rejected',3,'REJECTED',1,1,@RequisitionStatusListId,GETDATE(),GETDATE(),0
--    );
--END


/* Approval Pending */
--IF NOT EXISTS (
--    SELECT 1 FROM TBL_APP_LIST_ELM
--    WHERE elm_ref = 'APPROVAL_PENDING'
--      AND list_elm2app_list = @RequisitionStatusListId
--)
--BEGIN
--    INSERT INTO TBL_APP_LIST_ELM
--	 (row_id,name,pos,elm_ref,is_default,active,list_elm2app_list,createdate,updatedate,IsNOnGSTItem)
--    VALUES
--    (
--        (SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM),
--        'Approval Pending',4,'APPROVAL_PENDING',1,1,@RequisitionStatusListId,GETDATE(),GETDATE(),0
--    );
--END


/* Issued */
IF NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM
    WHERE elm_ref = 'ISSUED'
      AND list_elm2app_list = @RequisitionStatusListId
)
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
	 (row_id,name,pos,elm_ref,is_default,active,list_elm2app_list,createdate,updatedate)
    VALUES
    (
        (SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM),
        'Issued',5,'ISSUED',1,1,@RequisitionStatusListId,GETDATE(),GETDATE()
    );
END


/* Ordered */
IF NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM
    WHERE elm_ref = 'ORDERED'
      AND list_elm2app_list = @RequisitionStatusListId
)
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
	 (row_id,name,pos,elm_ref,is_default,active,list_elm2app_list,createdate,updatedate)
    VALUES
    (
        (SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM),
        'Ordered',6,'ORDERED',1,1,@RequisitionStatusListId,GETDATE(),GETDATE()
    );
END


/* Requested */
IF NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM
    WHERE elm_ref = 'REQUESTED'
      AND list_elm2app_list = @RequisitionStatusListId
)
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
	 (row_id,name,pos,elm_ref,is_default,active,list_elm2app_list,createdate,updatedate)
    VALUES
    (
        (SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM),
        'Requested',7,'REQUESTED',1,1,@RequisitionStatusListId,GETDATE(),GETDATE()
    );
END

IF NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM
    WHERE elm_ref = 'ISSUE_INITIATED'
      AND list_elm2app_list = @RequisitionStatusListId
)
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
	 (row_id,name,pos,elm_ref,is_default,active,list_elm2app_list,createdate,updatedate)
    VALUES
    (
        (SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM),
        'IssueInitiated',8,'ISSUE_INITIATED',1,1,@RequisitionStatusListId,GETDATE(),GETDATE()
    );
END
