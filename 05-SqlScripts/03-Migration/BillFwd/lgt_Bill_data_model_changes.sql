SET QUOTED_IDENTIFIER ON
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a, sys.objects b
    WHERE a.object_id = b.object_id
    AND   LOWER(b.name) = 'tbl_bill_forwarded_detail'
    AND   LOWER(a.name) = 'Forwardeddet2ds_head'
)
BEGIN
    ALTER TABLE TBL_BILL_FORWARDED_DETAIL ADD Forwardeddet2ds_head int NULL;
    PRINT 'new column Forwardeddet2ds_head added in table TBL_BILL_FORWARDED_DETAIL';
END ELSE
    PRINT 'new column Forwardeddet2ds_head already exists in table TBL_BILL_FORWARDED_DETAIL';
GO

SET QUOTED_IDENTIFIER ON
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a, sys.objects b
    WHERE a.object_id = b.object_id
    AND   LOWER(b.name) = 'tbl_bill_forwarded_detail'
    AND   LOWER(a.name) = 'bill2chall_head_sales'
)
BEGIN
    ALTER TABLE TBL_BILL_FORWARDED_DETAIL ADD bill2chall_head_sales int NULL;
    PRINT 'new column bill2chall_head_sales added in table TBL_BILL_FORWARDED_DETAIL';
END ELSE
    PRINT 'new column bill2chall_head_sales already exists in table TBL_BILL_FORWARDED_DETAIL';
GO

SET QUOTED_IDENTIFIER ON
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a, sys.objects b
    WHERE a.object_id = b.object_id
    AND   LOWER(b.name) = 'tbl_bill_forwarded_detail'
    AND   LOWER(a.name) = 'status2app_elm'
)
BEGIN
    ALTER TABLE TBL_BILL_FORWARDED_DETAIL ADD status2app_elm int NULL;
    PRINT 'new column status2app_elm added in table TBL_BILL_FORWARDED_DETAIL';
END ELSE
    PRINT 'new column status2app_elm already exists in table TBL_BILL_FORWARDED_DETAIL';
GO


SET QUOTED_IDENTIFIER ON
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a, sys.objects b
    WHERE a.object_id = b.object_id
    AND   LOWER(b.name) = 'tbl_bill_forwarded_head'
    AND   LOWER(a.name) = 'sender2contact'
)
BEGIN
    ALTER TABLE TBL_BILL_FORWARDED_HEAD ADD sender2contact int NULL;
    PRINT 'new column sender2contact added in table TBL_BILL_FORWARDED_HEAD';
END ELSE
    PRINT 'new column sender2contact already exists in table TBL_BILL_FORWARDED_HEAD';
GO

SET QUOTED_IDENTIFIER ON
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a, sys.objects b
    WHERE a.object_id = b.object_id
    AND   LOWER(b.name) = 'tbl_bill_forwarded_head'
    AND   LOWER(a.name) = 'receiver2contact'
)
BEGIN
    ALTER TABLE TBL_BILL_FORWARDED_HEAD ADD receiver2contact int NULL;
    PRINT 'new column receiver2contact added in table TBL_BILL_FORWARDED_HEAD';
END ELSE
    PRINT 'new column receiver2contact already exists in table TBL_BILL_FORWARDED_HEAD';
GO
