using Azure.Core;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.LAR;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Poc;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Settlement;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc.ViewEngines;
using Microsoft.Data.SqlClient;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using System;
using System.Buffers.Text;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Data.Entity.ModelConfiguration.Configuration;
using System.Drawing;
using System.Linq;
using System.Reflection;
using System.Text;
using System.Text.Json.Nodes;
using System.Threading.Tasks;
using System.Xml.Linq;


namespace LogisticsCoreApi.DataServices.Transactions.LAR
{
    public class LARDataAccess
    {



        public static ApiOutputWrap UploadImage(Dictionary<string, string> oPageDataSpec)
        {

            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();

            try
            {
                //var baseUrl =  AppDomain.CurrentDomain.GetData("BaseUrl").ToString();
                string folderpathGet = "";
                string FolderID = "";
                string FImageType = "";
                Dictionary<string, string> oRetValue = new Dictionary<string, string>();
                string UploadImagesfile = oPageDataSpec["UploadImages"];
                List<UploadImage> oUploadImageList = Newtonsoft.Json.JsonConvert.DeserializeObject<List<UploadImage>>(UploadImagesfile)!;
                // LARImages oLARImages = Newtonsoft.Json.JsonConvert.DeserializeObject<LARImages>(UploadImagesfile)!;
                if (oUploadImageList != null)
                {
                    if (oUploadImageList != null)
                    {
                        if (oUploadImageList.Count > 0)
                        {
                            for (int i = 0; i < oUploadImageList.Count; i++)
                            {
                                var filePath = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot/angular/assets/images");

                                if (!Directory.Exists(filePath))
                                {
                                    Directory.CreateDirectory(filePath);
                                }

                                var path = filePath;
                                filePath = Path.Combine(path, "LAR");
                                if (!Directory.Exists(filePath))
                                {
                                    Directory.CreateDirectory(filePath);
                                }
                                path = filePath;

                                filePath = Path.Combine(filePath, oUploadImageList[i].FolderID!);
                                if (!Directory.Exists(filePath))
                                {
                                    Directory.CreateDirectory(filePath);
                                }

                                var ActualFolderPath = Path.Combine(filePath, oUploadImageList[i].ImgType!);
                                if (!Directory.Exists(ActualFolderPath))
                                {
                                    Directory.CreateDirectory(ActualFolderPath);

                                }
                                folderpathGet = ActualFolderPath;
                                FolderID = oUploadImageList[i].FolderID!;
                                FImageType = oUploadImageList[i].ImgType!;
                                Guid GUID = Guid.NewGuid();
                                var uniqueFileName = $"{GUID.ToString()}_LAR" + Path.GetExtension(oUploadImageList[i].title);
                                var dbPath = Path.Combine(ActualFolderPath, uniqueFileName);
                                if (!File.Exists(dbPath))
                                {
                                    byte[] bytes = Convert.FromBase64String(oUploadImageList[i].ImageData!);
                                    //File.SetAttributes(ActualFolderPath, FileAttributes.Normal);
                                    File.WriteAllBytes(dbPath, bytes);
                                }



                            }
                        }
                    }
                }

                DirectoryInfo d = new DirectoryInfo(folderpathGet);
                FileInfo[] Files = d.GetFiles();
                LARUploadedImages oLARUploadedImages = new LARUploadedImages();
                oLARUploadedImages.LARImagesList = new List<LARImagesList>();
                foreach (FileInfo file in Files)
                {

                    LARImagesList oLARImagesList = new LARImagesList();
                    oLARImagesList.Name = file.Name;
                    oLARImagesList.URL = Path.Combine("/assets/images/LAR/" + FolderID + "/" + FImageType + "/", file.Name);
                    oLARUploadedImages.LARImagesList.Add(oLARImagesList);
                }

                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oLARUploadedImages));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {

                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** saveLAREntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("saveLAREntityGraphMain()", oException);
            }

            return oRetResponse;
        }

        public static ApiOutputWrap GetUploadImage(Dictionary<string, string> oPageDataSpec)
        {

            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();

            try
            {
                //var baseUrl =  AppDomain.CurrentDomain.GetData("BaseUrl").ToString();

                Dictionary<string, string> oRetValue = new Dictionary<string, string>();
                string UploadImagesfile = oPageDataSpec["FolderID"];
                string ImageType = oPageDataSpec["ImageType"];
                var filePath = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot/angular/assets/images");

                if (!Directory.Exists(filePath))
                {
                    Directory.CreateDirectory(filePath);
                }
                var path = filePath;
                filePath = Path.Combine(path, "LAR");
                if (!Directory.Exists(filePath))
                {
                    Directory.CreateDirectory(filePath);
                }
                path = filePath;

                filePath = Path.Combine(filePath, UploadImagesfile!);
                if (!Directory.Exists(filePath))
                {
                    Directory.CreateDirectory(filePath);
                }

                var ActualFolderPath = Path.Combine(filePath, ImageType!);
                if (!Directory.Exists(ActualFolderPath))
                {
                    Directory.CreateDirectory(ActualFolderPath);

                }

                DirectoryInfo d = new DirectoryInfo(ActualFolderPath);
                FileInfo[] Files = d.GetFiles();
                LARUploadedImages oLARUploadedImages = new LARUploadedImages();
                oLARUploadedImages.LARImagesList = new List<LARImagesList>();
                foreach (FileInfo file in Files)
                {

                    LARImagesList oLARImagesList = new LARImagesList();
                    oLARImagesList.Name = file.Name;
                    oLARImagesList.URL = Path.Combine("/assets/images/LAR/" + UploadImagesfile + "/" + ImageType + "/", file.Name);
                    oLARUploadedImages.LARImagesList.Add(oLARImagesList);
                }

                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oLARUploadedImages));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {

                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** GetUploadImage() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("GetUploadImage()", oException);
            }

            return oRetResponse;
        }

        public static ApiOutputWrap DeleteUploadImage(Dictionary<string, string> oPageDataSpec)
        {

            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            string UploadImagesfile = oPageDataSpec["FolderID"];
            string ImageType = oPageDataSpec["ImageType"];
            string ImageName = oPageDataSpec["ImageName"];
            try
            {
                //var baseUrl =  AppDomain.CurrentDomain.GetData("BaseUrl").ToString();

                var filePath = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot/angular/assets/images");
                var path = filePath;
                filePath = Path.Combine(path, "LAR");
                path = filePath;
                filePath = Path.Combine(filePath, UploadImagesfile!);
                var ActualFolderPath = Path.Combine(filePath, ImageType!);
                var dbPath = Path.Combine(ActualFolderPath, ImageName);
                if (File.Exists(dbPath))
                {
                    File.Delete(dbPath);
                }

                DirectoryInfo d = new DirectoryInfo(ActualFolderPath);
                FileInfo[] Files = d.GetFiles();
                LARUploadedImages oLARUploadedImages = new LARUploadedImages();
                oLARUploadedImages.LARImagesList = new List<LARImagesList>();
                foreach (FileInfo file in Files)
                {

                    LARImagesList oLARImagesList = new LARImagesList();
                    oLARImagesList.Name = file.Name;
                    oLARImagesList.URL = Path.Combine("/assets/images/LAR/" + UploadImagesfile + "/" + ImageType + "/", file.Name);
                    oLARUploadedImages.LARImagesList.Add(oLARImagesList);
                }

                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oLARUploadedImages));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {

                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** saveLAREntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("saveLAREntityGraphMain()", oException);
            }

            return oRetResponse;
        }

        public static Dictionary<string, string> getLAREntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
            string nGDMId = Convert.ToString(oPageDataSpec["GDMID"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            LARDataEntity oLAREntity = new LARDataEntity();
            LARDataEntity oLAREmptyEntity = new LARDataEntity();

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);


            oLAREntity = getLAREntityGraph(nGDMId);


            oLAREmptyEntity.larhead = (LarHead)RafaiWFOrmImplementation.getNewDataObject(typeof(LarHead));

            DateTime ent = DateTime.Now;
            oLAREmptyEntity.larhead.CreateDate = ent;
            ObjectDateTime oDate = new ObjectDateTime();


            oLAREmptyEntity.larhead.UnloadDate = ent;
            oLAREmptyEntity.larhead.UnloadingComplete = ent;
            AppDropdownListElement oAppDropdownList1 = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData1 = new Dictionary<string, List<AppDropdownListElement>>();

            oDropdownListData1 = UtilityDataAccess.getPageDropdownLists("LAR_STATUS");
            oAppDropdownList1 = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData1, "LAR_STATUS", "UNLOADING_STARTED");
            oLAREmptyEntity.larhead.lar_status2app_elm.Code = oAppDropdownList1.Code;
            oLAREmptyEntity.larhead.lar_status2app_elm.Text = oAppDropdownList1.Text;


            oLAREmptyEntity.lardetails = new List<LarDetail>();
            oLAREmptyEntity.larextradetails = new List<LarExtraDetail>();

            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DropdownCaseList", JsonConvert.SerializeObject(getPageCaseDropdownLists()));
            oRetValue.Add("LARDataEntity", JsonConvert.SerializeObject(oLAREntity));
            oRetValue.Add("LAREmptyEntity", JsonConvert.SerializeObject(oLAREmptyEntity));
            oRetValue.Add("LARDetailEmptyRecord", JsonConvert.SerializeObject(getLARDetailEmptyRecord()));
            oRetValue.Add("LARExtraEmptyRecord", JsonConvert.SerializeObject(getLARExtraEmptyRecord()));
            oRetValue.Add("LARUploadImageEmptyRecord", JsonConvert.SerializeObject(getLARUploadImageEmptyRecord()));
            oRetValue.Add("LARImagesListEmptyRecord", JsonConvert.SerializeObject(getLARImagesListEmptyRecord()));
            oRetValue.Add("LARListUploadImageEmptyRecord", JsonConvert.SerializeObject(getLARListUploadImageEmptyRecord()));


            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }

        private static LarExtraDetail getLARExtraEmptyRecord()
        {
            LarExtraDetail oRetValue = new LarExtraDetail();
            ApiLogService.writeApiLog(LogType.Debug, "getLARExtraEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        private static LarDetail getLARDetailEmptyRecord()
        {
            LarDetail oRetValue = new LarDetail();
            ApiLogService.writeApiLog(LogType.Debug, "getLARDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static UploadImage getLARUploadImageEmptyRecord()
        {
            UploadImage oRetValue = new UploadImage();
            ApiLogService.writeApiLog(LogType.Debug, "getLARUploadImageEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static List<UploadImage> getLARListUploadImageEmptyRecord()
        {
            List<UploadImage> oRetValue = new List<UploadImage>();
            ApiLogService.writeApiLog(LogType.Debug, "getLARUploadImageEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static LARImagesList getLARImagesListEmptyRecord()
        {
            LARImagesList oRetValue = new LARImagesList();
            ApiLogService.writeApiLog(LogType.Debug, "getLARImagesListEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static LARDataEntity getLAREntityGraph(string GDMID)
        {
            LARDataEntity oLAREntity = new LARDataEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownList = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();
            int isExist = 0; int DBGDMRowID = 0; int LHSID = 0; int LARID = 0;
            int nEntityRowId = -1;
            try
            {
                if (GDMID != "")
                {

                    CHeckGDMID(GDMID, out isExist, out DBGDMRowID, out LHSID, out LARID);


                    if (isExist == 0)
                    {
                        nEntityRowId = -1;
                    }
                    else
                    {
                        nEntityRowId = LARID;
                    }
                }


                if (nEntityRowId < 0)
                {
                    oLAREntity.larhead = (LarHead)RafaiWFOrmImplementation.getNewDataObject(typeof(LarHead));

                    DateTime ent = DateTime.Now;

                    oLAREntity.larhead.CreateDate = ent;
                    oLAREntity.larhead.UnloadDate = ent;
                    oLAREntity.larhead.UnloadingComplete = ent;

                    //DateTime dt = new DateTime(DateTime.Now.Year, DateTime.Now.Month, DateTime.Now.Day);
                    //oLAREntity.LARHead.tdate = ent;
                    //oLAREntity.LARHead.ttime = dt;

                    oDropdownListData = UtilityDataAccess.getPageDropdownLists("LAR_STATUS");
                    oAppDropdownList = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "LAR_STATUS", "UNLOADING_STARTED");
                    oLAREntity.larhead.lar_status2app_elm.Code = oAppDropdownList.Code;
                    oLAREntity.larhead.lar_status2app_elm.Text = oAppDropdownList.Text;
                    if (GDMID != "")
                    {
                        oLAREntity.larhead.Lar_gdm2gdm.Code = DBGDMRowID.ToString();
                        oLAREntity.larhead.Lar_gdm2gdm.Text = GDMID;

                        oLAREntity.larhead.lar_lhs2lhs_head = LHSID;


                    }

                    oLAREntity.lardetails = new List<LarDetail>();
                    oLAREntity.larextradetails = new List<LarExtraDetail>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getLAREntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@LARID", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LarHead), typeof(LarHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oLAREntity.larhead = (LarHead)aDataObjects[0];
                                //oCashEntity.CashHead.LhsNoToLink.Code = null;

                                // Read 2nd result i.e. LARDetails
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LarDetail), typeof(LarDetail).GetProperties(), oSqlReader);
                                oLAREntity.lardetails = aDataObjects.Cast<LarDetail>().ToList();

                                // Read 3rd result i.e. LarExtraDetail

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LarExtraDetail), typeof(LarExtraDetail).GetProperties(), oSqlReader);
                                oLAREntity.larextradetails = aDataObjects.Cast<LarExtraDetail>().ToList();

                            }


                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getLAREntityGraph()", oException);
            }

            return oLAREntity;
        }

        public static List<CaseEntity> getPageCaseDropdownLists()
        {
            Dictionary<string, List<AppDropdownListElement>> dictionary = new Dictionary<string, List<AppDropdownListElement>>();
            //string[] array = sAppListRefNames.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
            List<object> list = new List<object>();
            List<CaseEntity> list2 = new List<CaseEntity>();
            List<CaseEntity> list3 = new List<CaseEntity>();
            SqlDataReader sqlDataReader = null;
            try
            {
                using SqlConnection sqlConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
                using SqlCommand sqlCommand = new SqlCommand("lgt_sp_getCaseStatus", sqlConnection);
                sqlCommand.CommandType = CommandType.StoredProcedure;

                sqlConnection.Open();
                sqlDataReader = sqlCommand.ExecuteReader();
                list = RafaiWFOrmImplementation.getSqlToObject(typeof(CaseEntity), typeof(CaseEntity).GetProperties(), sqlDataReader);
                sqlDataReader.Close();
                list2 = list.Cast<CaseEntity>().ToList();

                list3.Add(new CaseEntity
                {
                    Code = -1,
                    Text = "Please Select",
                    RefText = "Please Select",

                });

                for (int j = 0; j < list2.Count; j++)
                {
                    CaseEntity item = new CaseEntity
                    {
                        Code = list2[j].Code,
                        Text = list2[j].Text,
                        RefText = list2[j].Text,

                    };
                    list3.Add(item);
                }


            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getPageCaseDropdownLists()", oException);
            }

            return list3;
        }
        public static Dictionary<string, string> GetGDMData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            List<GDMDtData> oLRData = new List<GDMDtData>();

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            try
            {


                int GDMID = Int32.Parse(oPageDataSpec["GDMID"]);

                if (GDMID != 0)
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_get_Gdm_Details", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@GDM_ROW_ID", GDMID);



                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(GDMDtData), typeof(GDMDtData).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                if (aDataObjects.Count > 0)
                                {
                                    oLRData = aDataObjects.Cast<GDMDtData>().ToList(); ;


                                }

                            }
                        }
                    }
                }

                oRetValue.Add("GDMData", JsonConvert.SerializeObject(oLRData));
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in GetLRData()", oException);
            }

            return oRetValue;
        }


        public static void CHeckGDMID(string GDMID, out int isExist, out int DBGDMRowID, out int LHSID, out int LARID)
        {
            isExist = 0;
            DBGDMRowID = 0;
            LHSID = 0;
            LARID = 0;
            List<GDMData> oLRData = new List<GDMData>();

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            try
            {




                if (GDMID != "")
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getGDMLARData", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@GDMID", GDMID);
                            oSqlCmd.Parameters.Add("@isExist", SqlDbType.Int).Direction = ParameterDirection.Output;
                            oSqlCmd.Parameters.Add("@DBGDMRowID", SqlDbType.Int).Direction = ParameterDirection.Output;
                            oSqlCmd.Parameters.Add("@LHSID", SqlDbType.Int).Direction = ParameterDirection.Output;
                            oSqlCmd.Parameters.Add("@LARID", SqlDbType.Int).Direction = ParameterDirection.Output;




                            oSqlConn.Open();
                            oSqlCmd.ExecuteNonQuery();
                            isExist = Convert.ToInt32(oSqlCmd.Parameters["@isExist"].Value);
                            DBGDMRowID = Convert.ToInt32(oSqlCmd.Parameters["@DBGDMRowID"].Value);
                            LHSID = Convert.ToInt32(oSqlCmd.Parameters["@LHSID"].Value);
                            LARID = Convert.ToInt32(oSqlCmd.Parameters["@LARID"].Value);


                        }
                    }
                }


            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in GetLRData()", oException);
            }


        }


        public static Dictionary<string, string> CheckGDMLAR(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            string GDMID = Convert.ToString(oPageDataSpec["GDMID"]);
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            int isExist = 0; int DBGDMRowID = 0; int LHSID = 0; int LARID = 0;
            try
            {



                if (GDMID != "")
                {

                    CHeckGDMID(GDMID, out isExist, out DBGDMRowID, out LHSID, out LARID);



                }

                oRetValue.Add("isExist", isExist.ToString());

            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in CheckGDMLAR()", oException);
            }

            return oRetValue;

        }

        public static void CHeckLRExist(string LRID, string Invoice, out int isExist)
        {
            isExist = 0;

            List<GDMData> oLRData = new List<GDMData>();

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            try
            {




                if (LRID != "" || Invoice != "")
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_check_lr_valid", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@lrID", LRID);
                            oSqlCmd.Parameters.AddWithValue("@invoiceNo", Invoice);
                            oSqlCmd.Parameters.Add("@isExist", SqlDbType.Int).Direction = ParameterDirection.Output;





                            oSqlConn.Open();
                            oSqlCmd.ExecuteNonQuery();
                            isExist = Convert.ToInt32(oSqlCmd.Parameters["@isExist"].Value);



                        }
                    }
                }


            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in GetLRData()", oException);
            }


        }



        public static Dictionary<string, string> CheckLRData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            List<LRData> oLRData = new List<LRData>();

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            try
            {


                string LRID = Convert.ToString(oPageDataSpec["LRID"]);
                string InvoiceNO = Convert.ToString(oPageDataSpec["InvoiceNO"]);

                if (LRID != "" || InvoiceNO != "")
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_check_lr_valid", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@lrID", LRID);
                            oSqlCmd.Parameters.AddWithValue("@invoiceNo", InvoiceNO);



                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LRData), typeof(LRData).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                if (aDataObjects.Count > 0)
                                {
                                    oLRData = aDataObjects.Cast<LRData>().ToList(); ;


                                }

                            }
                        }
                    }
                }

                oRetValue.Add("LRData", JsonConvert.SerializeObject(oLRData));
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in GetLRData()", oException);
            }

            return oRetValue;
        }


        private static Dictionary<string, string> managePreSaveLARData(LARDataEntity oUserEntryLAREntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            LarHead oLARHead = oUserEntryLAREntity.larhead!;



            //ApiLogService.writeApiLog(LogType.Debug, "managePreSaveLARData() 01",


            // LAR can be added to LHS only during new LAR save else ignore value from UI by sending Lhs head row id = -1
            // Update manual fields 1st create specific 
            if (oLARHead.DataState.DBAction == DBActionState.Create)
            {
                // Pradeep 12-Jan-2024 Now one time script will migrate all branches at go live
                // migrateBranchToNewLARIdScheme(oLogisticSessionData); 

                oLARHead.CreatedByBranch.Code = oLogisticSessionData.LoginBranch.Code;
                oLARHead.lar_unloaded2branch.Code = oLogisticSessionData.LoginBranch.Code;
                //oCashHea. = oLogisticSessionData.LoginBranch.Code;
                oLARHead.CreatedByUser.Code = oLogisticSessionData.LoginUser.Code;
                oLARHead.CreatedForAccount.Code = oLogisticSessionData.LoginAccount.Code;
                oLARHead.CreatedByDept.Code = oLogisticSessionData.LoginDept.Code;



            }


            oLARHead.DataState.DBAction = (oLARHead.DataState.DBAction == DBActionState.Create) ? oLARHead.DataState.DBAction : DBActionState.Update;

            string sDeletedGcRowIds = "", sAddedGCRowIds = "", sDeletedExtraGcRowIds = "", sAddedExtraGCRowIds = "";
            // get added and deleted GC nos as comma seprated list
            List<string> aDeletedGcRowIds = new List<string>();
            List<string> aAddedGCRowIds = new List<string>();
            List<string> aDeletedGcExtraRowIds = new List<string>();
            List<string> aAddedGCExtraRowIds = new List<string>();


            foreach (LarDetail oLARDetails in oUserEntryLAREntity.lardetails)
            {
                if (oLARDetails.DataState.DBAction == DBActionState.Delete)
                {

                    aDeletedGcRowIds.Add(oLARDetails.lar_details2gdm_details.ToString()!);

                }
                if (oLARDetails.DataState.DBAction == DBActionState.Create)
                {

                    aAddedGCRowIds.Add(oLARDetails.lar_details2gdm_details.ToString()!);

                }
                if (oLARDetails.DataState.DBAction == DBActionState.Read)
                {

                    oLARDetails.DataState.DBAction = DBActionState.Update;

                }
            }

            foreach (LarExtraDetail oLARDetails in oUserEntryLAREntity.larextradetails)
            {
                if (oLARDetails.DataState.DBAction == DBActionState.Delete)
                {

                    aDeletedGcExtraRowIds.Add(oLARDetails.lar_extra2lr_head.ToString()!);

                }
                if (oLARDetails.DataState.DBAction == DBActionState.Create)
                {

                    aAddedGCExtraRowIds.Add(oLARDetails.lar_extra2lr_head.ToString()!);
                    string LRID = oLARDetails.LRNO.ToString();
                    string Invoice = oLARDetails.invoice_no.ToString();
                    int isExist = 0;



                }
                if (oLARDetails.DataState.DBAction == DBActionState.Read)
                {

                    oLARDetails.DataState.DBAction = DBActionState.Update;

                }
            }



            sDeletedExtraGcRowIds = string.Join(",", aDeletedGcExtraRowIds.ToArray());
            sDeletedGcRowIds = string.Join(",", aDeletedGcRowIds.ToArray());

            sAddedGCRowIds = string.Join(",", aAddedGCRowIds.ToArray());
            sAddedExtraGCRowIds = string.Join(",", aDeletedGcExtraRowIds.ToArray());


            oRetValues.Add("DeletedGcRowIds", sDeletedGcRowIds);
            oRetValues.Add("AddedGCRowIds", sAddedGCRowIds);

            oRetValues.Add("DeletedExtraGcRowIds", sDeletedExtraGcRowIds);
            oRetValues.Add("AddedExtraGCRowIds", sAddedExtraGCRowIds);

            //oRetValues.Add("DeletedChargesRowIds", sDeletedChargesRowIds);

            return oRetValues;

        }

        public static ApiOutputWrap saveLAREntityGraphMain(string sUserEntryLAREntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveLARData = new Dictionary<string, string>();

            LARDataEntity? oUserEntryLAREntity = null;
            LARDataEntity? oSavedLAREntity = null;
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewCashEntry = false;
            Boolean lIsEwayBillApplicable = Int32.Parse(AppGlobalConfigData.CATCHED_APP_VAR_DATA["UPDATETRANSPORTER_EWAYBILLUTILITY"]) > 0 ? true : false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryLAREntity = JsonConvert.DeserializeObject<LARDataEntity>(sUserEntryLAREntityGraph);
                lIsNewCashEntry = (oUserEntryLAREntity.larhead.DataState.DBAction == DBActionState.Create) ? true : false;
                int isExist = 0; int DBGDMRowID = 0; int LHSID = 0; int LARID = 0;
                bool isSave = true;
                if (lIsNewCashEntry)
                {

                    CHeckGDMID(oUserEntryLAREntity.larhead.Lar_gdm2gdm.Text!, out isExist, out DBGDMRowID, out LHSID, out LARID);
                    if (isExist == 1)
                    {
                        isSave = false;
                    }

                }

                if (isSave)
                {


                    //Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  

                    sStatusMsg = (oUserEntryLAREntity.larhead.DataState.DBAction == DBActionState.Create) ?
                        "New LAR  Entry created successfully with LAR Invoice as '{0}'." : "Existing LAR  Entry with Id '{0}' saved successfully.";

                    oPreSaveLARData = managePreSaveLARData(oUserEntryLAREntity!, oLogisticSessionData);
                    oSavedLAREntity = saveLAREntityGraphByOrm(oUserEntryLAREntity!, oPreSaveLARData, oLogisticSessionData);
                    if (lIsEwayBillApplicable)
                        UpdateEwaybillTransporter(oSavedLAREntity.larhead.RowId.ToString(), oLogisticSessionData.LoginBranch.Code, "LAR");

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedLAREntity.larhead.RowId));
                    oRetData.Add("DocEntityId", String.Format("{0}", oSavedLAREntity.larhead.LARNo));
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedLAREntity.larhead.LARNo!));

                    //if (lIsNewCashEntry)
                    //{
                    //    oRetData.Add("DataEntity", JsonConvert.SerializeObject(getLAREntityGraph("")));
                    //}
                    //else
                    //{
                    oRetData.Add("DataEntity", JsonConvert.SerializeObject(getLAREntityGraph(oSavedLAREntity.larhead.Lar_gdm2gdm.Text!)));
                    //}
                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
                }
                else
                {
                    oRetData.Add("StatusMsg", "GDMID {" + oUserEntryLAREntity.larhead.Lar_gdm2gdm.Text + "} Already assign to LAR.");
                    oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = "GDMID {" + oUserEntryLAREntity.larhead.Lar_gdm2gdm.Text + "} Already assign to LAR", DataOutPackets = oRetData };
                }

            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** saveLAREntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("saveLAREntityGraphMain()", oException);
            }
            return oRetResponse;
        }

        private static LARDataEntity saveLAREntityGraphByOrm(LARDataEntity oPreProcessedLAREntity, Dictionary<string, string> oPreSaveLARData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewLAREntry = (oPreProcessedLAREntity.larhead.DataState.DBAction == DBActionState.Create) ? true : false;
            // string sFinancialYear = oLogisticSessionData.FinancialYear.Text.Substring(oLogisticSessionData.FinancialYear.Text.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "LAR Save Block");

            object[] aTableObjects = { };
            LARDataEntity oRetValue = new LARDataEntity();

            ApiLogService.writeApiLog(LogType.Debug, "saveLAREntityGraphByOrm() 01", String.Format("Saved Begin. LAR Entry mode is '{0}'", oPreProcessedLAREntity.larhead.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in LAR */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "LAR Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
            exec lgt_sp_postSaveLAREntity 
                @LARHeadID = {0},
                @LoginBranchID = {1},
                @LoginAccountID = {2},
                @LoginUserID = '{3}',   
                @LoginDeptID = '{4}', 
                @isNew = '{5}'";

            if (lIsNewLAREntry)
            {
                oPreProcessedLAREntity.larhead.LARNo = Path.GetRandomFileName().Replace(".", "");//GetTemposheetNumber(Convert.ToString(oLogisticSessionData.LoginBranch.Code!));
            }

            aTableObjects = new List<LarHead>() { oPreProcessedLAREntity.larhead! }.ToArray();
            oSaveSqls.Add("LarHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(LarHead)),
                        aTableObjects,
                        typeof(LarHead).GetProperties(), -1)
                    );


            aTableObjects = oPreProcessedLAREntity.lardetails.ToArray();
            oSaveSqls.Add("LarDetail",
                          RafaiWFOrmImplementation.getSaveSql(
                          RafaiWFOrmImplementation.getObjectInfo(typeof(LarDetail)),
                          aTableObjects,
                          typeof(LarDetail).GetProperties(), oPreProcessedLAREntity.larhead.RowId)
                      );




            aTableObjects = oPreProcessedLAREntity.larextradetails.ToArray();
            oSaveSqls.Add("LarExtraDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(LarExtraDetail)),
                        aTableObjects,
                        typeof(LarExtraDetail).GetProperties(), oPreProcessedLAREntity.larhead.RowId)
                    );



            sSaveSql = sSaveSql + oSaveSqls["LarHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LarHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LarHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["LarDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LarDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LarDetail"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["LarExtraDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LarExtraDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LarExtraDetail"].UpdateSql;


            sPostSaveSql = String.Format(sPostSaveSql, oPreProcessedLAREntity.larhead.RowId,
                  oLogisticSessionData.LoginBranch.Code, oLogisticSessionData.LoginAccount.Code,
                  oLogisticSessionData.LoginUser.Code, oLogisticSessionData.LoginDept.Code,
                  (@lIsNewLAREntry ? "1" : "0")
             );


            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveLAREntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            //oRetValue = getCashEntityGraph(oPreProcessedCashEntity.CashHead.RowId);

            //ApiLogService.writeApiLog(LogType.Debug, "saveLAREntityGraphByOrm() 03", String.Format("Save Done. Row Id, LAR Id are {0} {1}", oRetValue.LARHead.RowId, oRetValue.LARHead.LARId));

            oRetValue = getLAREntityGraph(oPreProcessedLAREntity.larhead.Lar_gdm2gdm.Text!);
            return oRetValue;
        }

        private static string UpdateEwaybillTransporter(string LarRowId, string sLoginBranchRowid, string DocType)
        {
            ApiLogService.writeApiLog(LogType.Debug, "UpdateEwaybillTransporter() 01", String.Format("UpdateEwaybillTransporter Ewb Start. LAR Row Id - {0}, Branch - {1} , DocType {2}", LarRowId, sLoginBranchRowid, DocType));

            ConsolidateEwaybillRequest oRequest = new ConsolidateEwaybillRequest();
            oRequest.DocRowId = LarRowId;
            oRequest.LoginBranchRowId = sLoginBranchRowid;
            oRequest.DocType = DocType;
            string sResult = "";
            //string apiUrl = AppConfig.ConsolidateEwaybillApiUrl;
            string apiUrl = AppGlobalConfigData.JWFApiUrl + "/UpdateEwaybillTransporter";

            // JSON payload to send in the request body (replace with your actual payload)
            string jsonPayload = JsonConvert.SerializeObject(oRequest);// "{ \"key\": \"value\" }";

            // Create an instance of HttpClient
            using (HttpClient client = new HttpClient())
            {
                try
                {
                    // Set the content type of the request
                    client.DefaultRequestHeaders.Accept.Add(new System.Net.Http.Headers.MediaTypeWithQualityHeaderValue("application/json"));

                    // Create the HTTP content with JSON payload
                    HttpContent content = new StringContent(jsonPayload, Encoding.UTF8, "application/json");

                    // Make the POST request and get the Task
                    Task<HttpResponseMessage> task = client.PostAsync(apiUrl, content);

                    // Block and get the result synchronously
                    HttpResponseMessage response = task.Result;

                    // Check if the request was successful (status code 2xx)
                    if (response.IsSuccessStatusCode)
                    {
                        // Read and print the response content
                        sResult = response.Content.ReadAsStringAsync().Result;
                    }
                    else
                    {
                        sResult = response.StatusCode.ToString();
                        // Print the error status code
                        //Console.WriteLine("Error: " + response.StatusCode);
                    }
                }
                catch (Exception ex)
                {
                    sResult = "Exception: " + ex.Message;
                    ApiLogService.writeExceptionApiLog("Exception UpdateEwaybillTransporter()", ex);
                }
            }
            ApiLogService.writeApiLog(LogType.Debug, "UpdateEwaybillTransporter() 02", String.Format("UpdateEwaybillTransporter Ewb Done. LAR Row Id - {0}, Branch - {1} , DocType {2}, Resut = {3}", LarRowId, sLoginBranchRowid, DocType, sResult));

            return sResult;
        }
    }

}
