-- Run in SSMS against WEBTRANS_API. Safe to re-run (idempotent).
-- 1) Optional square launcher icon URL. Nullable, so the old API and Sp_GetCompanyUrl (SELECT *) are unaffected.
-- 2) Two test clients for the Ionic app registration. select * from TBL_CLIENT where ClientCode like '%A3@27%'; 
BEGIN TRAN;

IF COL_LENGTH('dbo.TBL_CLIENT', 'IconUrl') IS NULL
    ALTER TABLE dbo.TBL_CLIENT ADD IconUrl varchar(255) NULL;
GO

---migrattion test clients
IF NOT EXISTS (SELECT 1 FROM dbo.TBL_CLIENT WHERE ClientCode = 'MIGRATIONLOCAL')
    INSERT dbo.TBL_CLIENT (ClientCode, ClientName, ServiceUrl, LogoImage, PodUrl, GAPI_PodUrl, AppVersion, ForceUpdate)
    VALUES ('MIGRATIONLOCAL', 'Rafai',  'http://localhost:54992',
            'http://www.webtransmobileapp.in/IONIC/assets/Webtrans_logo_.png',
            'http://37.27.143.246:4040/api/UiFlowDispatcher/Main',
            'https://webtranspod.in/GoogleDrivePodApi/Api/Drive/FileUploadInFolder?ClientCode=RAFAITECH%26FolderName=PODFolder',
            '11', 0);

IF NOT EXISTS (SELECT 1 FROM dbo.TBL_CLIENT WHERE ClientCode = 'MIGRATIONTEST')
    INSERT dbo.TBL_CLIENT (ClientCode, ClientName, ServiceUrl, LogoImage, PodUrl, GAPI_PodUrl, AppVersion, ForceUpdate)
    VALUES ('MIGRATIONTEST', 'Rafai', 'http://178.63.40.241:8989/NG',
            'http://www.webtransmobileapp.in/IONIC/assets/Webtrans_logo_.png',
            'http://37.27.143.246:4040/api/UiFlowDispatcher/Main',
            'https://webtranspod.in/GoogleDrivePodApi/Api/Drive/FileUploadInFolder?ClientCode=RAFAITECH%26FolderName=PODFolder',
            '11', 0);

---migration test clients

---NCCGROUP test clients
IF NOT EXISTS (SELECT 1 FROM dbo.TBL_CLIENT WHERE ClientCode = 'NCCGRPLOCAL')
    INSERT dbo.TBL_CLIENT (ClientCode, ClientName, ServiceUrl, LogoImage, PodUrl, GAPI_PodUrl, AppVersion, ForceUpdate)
    VALUES ('NCCGRPLOCAL', 'NCCGROUP', 'http://localhost:54992',
            'http://www.webtransmobileapp.in/IONIC/assets/NCCGROUP.png',
            'http://37.27.143.246:4040/api/UiFlowDispatcher/Main',
            'https://webtranspod.in/GoogleDrivePodApi/Api/Drive/FileUploadInFolder?ClientCode=RAFAITECH%26FolderName=PODFolder',
            '11', 0);
IF NOT EXISTS (SELECT 1 FROM dbo.TBL_CLIENT WHERE ClientCode = 'NCCGRPTEST')
    INSERT dbo.TBL_CLIENT (ClientCode, ClientName, ServiceUrl, LogoImage, PodUrl, GAPI_PodUrl, AppVersion, ForceUpdate)
    VALUES ('NCCGRPTEST', 'NCCGROUP', 'https://webtransuat.in/NCCGroupAngular/NG',
            'http://www.webtransmobileapp.in/IONIC/assets/NCCGROUP.png',
            'http://37.27.143.246:4040/api/UiFlowDispatcher/Main',
            'https://webtranspod.in/GoogleDrivePodApi/Api/Drive/FileUploadInFolder?ClientCode=RAFAITECH%26FolderName=PODFolder',
            '11', 0);
---NCCGROUP test clients

---A3 Logistics test clients
 IF NOT EXISTS (SELECT 1 FROM dbo.TBL_CLIENT WHERE ClientCode = 'A3LOCAL')
    INSERT dbo.TBL_CLIENT (ClientCode, ClientName, ServiceUrl, LogoImage, PodUrl, GAPI_PodUrl, AppVersion, ForceUpdate)
    VALUES ('A3LOCAL', 'A3 Logistics', 'http://localhost:54992',
            'http://www.webtransmobileapp.in/IONIC/assets/Webtrans_logo_.png',
            'http://37.27.143.246:4040/api/UiFlowDispatcher/Main',
            'https://webtranspod.in/GoogleDrivePodApi/Api/Drive/FileUploadInFolder?ClientCode=RAFAITECH%26FolderName=PODFolder',
            '11', 0);
  IF NOT EXISTS (SELECT 1 FROM dbo.TBL_CLIENT WHERE ClientCode = 'A3uat')
    INSERT dbo.TBL_CLIENT (ClientCode, ClientName, ServiceUrl, LogoImage, PodUrl, GAPI_PodUrl, AppVersion, ForceUpdate)
    VALUES ('A3uat', 'A3 Logistics', 'http://178.63.40.241:5040/NG',
            'http://www.webtransmobileapp.in/IONIC/assets/Webtrans_logo_.png',
            'http://37.27.143.246:4040/api/UiFlowDispatcher/Main',
            'https://webtranspod.in/GoogleDrivePodApi/Api/Drive/FileUploadInFolder?ClientCode=RAFAITECH%26FolderName=PODFolder',
            '11', 0);

 IF NOT EXISTS (SELECT 1 FROM dbo.TBL_CLIENT WHERE ClientCode = 'A3@27')
    INSERT dbo.TBL_CLIENT (ClientCode, ClientName, ServiceUrl, LogoImage, PodUrl, GAPI_PodUrl, AppVersion, ForceUpdate)
    VALUES ('A3@27', 'A3 Logistics', 'https://www.webtranserp.in/A3/NG',
            'http://www.webtransmobileapp.in/IONIC/assets/A3logo.png',
            'http://37.27.143.246:4040/api/UiFlowDispatcher/Main',
            'https://webtranspod.in/GoogleDrivePodApi/Api/Drive/FileUploadInFolder?ClientCode=RAFAITECH%26FolderName=PODFolder',
            '11', 0);
---A3 Logistics test clients
---Swayambhu test clients
 IF NOT EXISTS (SELECT 1 FROM dbo.TBL_CLIENT WHERE ClientCode = 'SWAYAMBHULOCAL')
    INSERT dbo.TBL_CLIENT (ClientCode, ClientName, ServiceUrl, LogoImage, PodUrl, GAPI_PodUrl, AppVersion, ForceUpdate)
    VALUES ('SWAYAMBHULOCAL', 'Swayambhu', 'http://localhost:54992',
            'http://www.webtransmobileapp.in/IONIC/assets/Webtrans_logo_.png',
            'http://37.27.143.246:4040/api/UiFlowDispatcher/Main',
            'https://webtranspod.in/GoogleDrivePodApi/Api/Drive/FileUploadInFolder?ClientCode=RAFAITECH%26FolderName=PODFolder',
            '11', 0);

 IF NOT EXISTS (SELECT 1 FROM dbo.TBL_CLIENT WHERE ClientCode = 'SWAYAMBHUUAT')
    INSERT dbo.TBL_CLIENT (ClientCode, ClientName, ServiceUrl, LogoImage, PodUrl, GAPI_PodUrl, AppVersion, ForceUpdate)
    VALUES ('SWAYAMBHUUAT', 'Swayambhu', 'http://178.63.40.241:6960/NG',
            'http://www.webtransmobileapp.in/IONIC/assets/Webtrans_logo_.png',
            'http://37.27.143.246:4040/api/UiFlowDispatcher/Main',
            'https://webtranspod.in/GoogleDrivePodApi/Api/Drive/FileUploadInFolder?ClientCode=RAFAITECH%26FolderName=PODFolder',
            '11', 0);
 IF NOT EXISTS (SELECT 1 FROM dbo.TBL_CLIENT WHERE ClientCode = 'SWAYAMBHU@LIVE')
    INSERT dbo.TBL_CLIENT (ClientCode, ClientName, ServiceUrl, LogoImage, PodUrl, GAPI_PodUrl, AppVersion, ForceUpdate)
    VALUES ('SWAYAMBHU@LIVE', 'Swayambhu', 'http://178.63.40.241:6960/NG',
            'http://www.webtransmobileapp.in/IONIC/assets/Webtrans_logo_.png',
            'http://37.27.143.246:4040/api/UiFlowDispatcher/Main',
            'https://webtranspod.in/GoogleDrivePodApi/Api/Drive/FileUploadInFolder?ClientCode=RAFAITECH%26FolderName=PODFolder',
            '11', 0);
 IF NOT EXISTS (SELECT 1 FROM dbo.TBL_CLIENT WHERE ClientCode = 'SWAYAMBHU@26')
    INSERT dbo.TBL_CLIENT (ClientCode, ClientName, ServiceUrl, LogoImage, PodUrl, GAPI_PodUrl, AppVersion, ForceUpdate)
    VALUES ('SWAYAMBHU@26', 'Swayambhu', 'https://rafaiwebtrans.in/SWAYAMBHU/NG',
            'http://www.webtransmobileapp.in/IONIC/assets/Webtrans_logo_.png',
            'http://37.27.143.246:4040/api/UiFlowDispatcher/Main',
            'https://webtranspod.in/GoogleDrivePodApi/Api/Drive/FileUploadInFolder?ClientCode=RAFAITECH%26FolderName=PODFolder',
            '11', 0);

---Swayambhu test clients
---Onkar Roadways test clients
 IF NOT EXISTS (SELECT 1 FROM dbo.TBL_CLIENT WHERE ClientCode = 'ONKARNGLOCAL')
    INSERT dbo.TBL_CLIENT (ClientCode, ClientName, ServiceUrl, LogoImage, PodUrl, GAPI_PodUrl, AppVersion, ForceUpdate)
    VALUES ('ONKARNGLOCAL', 'ONKAR ROADWAYS PVT. LTD', 'http://localhost:54992',
            'http://www.webtransmobileapp.in/IONIC/assets/Webtrans_logo_.png',
            'http://37.27.143.246:4040/api/UiFlowDispatcher/Main',
            'https://webtranspod.in/GoogleDrivePodApi/Api/Drive/FileUploadInFolder?ClientCode=RAFAITECH%26FolderName=PODFolder',
            '11', 0);
 IF NOT EXISTS (SELECT 1 FROM dbo.TBL_CLIENT WHERE ClientCode = 'ONKARNGTEST')
    INSERT dbo.TBL_CLIENT (ClientCode, ClientName, ServiceUrl, LogoImage, PodUrl, GAPI_PodUrl, AppVersion, ForceUpdate)
    VALUES ('ONKARNGTEST', 'ONKAR ROADWAYS PVT. LTD', 'http://178.63.40.238:7050/ONKARROADWAYS/NG',
            'http://www.webtransmobileapp.in/IONIC/assets/Webtrans_logo_.png',
            'http://37.27.143.246:4040/api/UiFlowDispatcher/Main',
            'https://webtranspod.in/GoogleDrivePodApi/Api/Drive/FileUploadInFolder?ClientCode=RAFAITECH%26FolderName=PODFolder',
            '11', 0);
---Onkar Roadways test clients
---PRCM test clients
 IF NOT EXISTS (SELECT 1 FROM dbo.TBL_CLIENT WHERE ClientCode = 'PRCMLOCAL')
    INSERT dbo.TBL_CLIENT (ClientCode, ClientName, ServiceUrl, LogoImage, PodUrl, GAPI_PodUrl, AppVersion, ForceUpdate)
    VALUES ('PRCMLOCAL', 'PRCM', 'http://localhost:54992',
            'http://www.webtransmobileapp.in/IONIC/assets/Webtrans_logo_.png',
            'http://37.27.143.246:4040/api/UiFlowDispatcher/Main',
            'https://webtranspod.in/GoogleDrivePodApi/Api/Drive/FileUploadInFolder?ClientCode=RAFAITECH%26FolderName=PODFolder',
            '11', 0);
 IF NOT EXISTS (SELECT 1 FROM dbo.TBL_CLIENT WHERE ClientCode = 'PRCMNGTEST')
    INSERT dbo.TBL_CLIENT (ClientCode, ClientName, ServiceUrl, LogoImage, PodUrl, GAPI_PodUrl, AppVersion, ForceUpdate)
    VALUES ('PRCMNGTEST', 'PRCM', 'http://178.63.40.241:8001/PoonaRachi/ng',
            'http://www.webtransmobileapp.in/IONIC/assets/Webtrans_logo_.png',
            'http://37.27.143.246:4040/api/UiFlowDispatcher/Main',
            'https://webtranspod.in/GoogleDrivePodApi/Api/Drive/FileUploadInFolder?ClientCode=RAFAITECH%26FolderName=PODFolder',
            '11', 0);   
        
        IF NOT EXISTS (SELECT 1 FROM dbo.TBL_CLIENT WHERE ClientCode = 'PRCMUAT')
    INSERT dbo.TBL_CLIENT (ClientCode, ClientName, ServiceUrl, LogoImage, PodUrl, GAPI_PodUrl, AppVersion, ForceUpdate)
    VALUES ('PRCMUAT', 'PRCM UAT', 'https://webtransuat.in/PoonaRachi/NGapi',
            'http://www.webtransmobileapp.in/IONIC/assets/Webtrans_logo_.png',
            'http://37.27.143.246:4040/api/UiFlowDispatcher/Main',
            'https://webtranspod.in/GoogleDrivePodApi/Api/Drive/FileUploadInFolder?ClientCode=RAFAITECH%26FolderName=PODFolder',
            '11', 0);

---PRCM test clients     

COMMIT;
GO

EXEC dbo.Sp_GetCompanyUrl 'MIGRATIONLOCAL';
EXEC dbo.Sp_GetCompanyUrl 'MIGRATIONTEST';

EXEC dbo.Sp_GetCompanyUrl 'NCCGRPLOCAL';
EXEC dbo.Sp_GetCompanyUrl 'NCCGRPTEST';

EXEC dbo.Sp_GetCompanyUrl 'A3LOCAL';
EXEC dbo.Sp_GetCompanyUrl 'A3uat';

EXEC dbo.Sp_GetCompanyUrl 'SWAYAMBHULOCAL';
EXEC dbo.Sp_GetCompanyUrl 'SWAYAMBHUUAT';
EXEC dbo.Sp_GetCompanyUrl 'SWAYAMBHU@LIVE';
EXEC dbo.Sp_GetCompanyUrl 'SWAYAMBHU@26';

EXEC dbo.Sp_GetCompanyUrl 'ONKARNGLOCAL';
EXEC dbo.Sp_GetCompanyUrl 'ONKARNGTEST';

 
-- testing
--  update dbo.TBL_CLIENT set ServiceUrl = 'https://webtransuat.in/NCCGroupAngular/NG' where ClientCode = 'NCCGRPTEST';
--  update dbo.TBL_CLIENT set ServiceUrl = 'http://178.63.40.238:7050/ONKARROADWAYS/NG' where ClientCode = 'ONKARNGTEST';
--  update dbo.TBL_CLIENT set ServiceUrl = 'http://localhost:5633' where ClientCode = 'SWAYAMBHULOCAL';
--  update dbo.TBL_CLIENT set ServiceUrl = 'http://178.63.40.241:5040/NG' where ClientCode = 'A3uat';

 