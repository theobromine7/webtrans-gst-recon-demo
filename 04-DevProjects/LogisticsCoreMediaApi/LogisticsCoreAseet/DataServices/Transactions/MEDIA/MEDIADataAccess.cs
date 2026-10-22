using Azure.Core;
using LogisticsCoreAseet.DataModel.RafaiWFOrm.Transactions.MEDIA;

using LogisticsCoreAseet.DataServices.Domain;
using LogisticsCoreAseet.DomainDesign;
using LogisticsCoreAseet.DataModel.RafaiWFOrm.Transactions.MEDIA;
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

using System.Drawing;
using System.Linq;
using System.Reflection;
using System.Text;
using System.Text.Json.Nodes;
using System.Threading.Tasks;
using System.Xml.Linq;
using static System.Net.Mime.MediaTypeNames;


namespace LogisticsCoreAseet.DataServices.Transactions.MEDIA
{
    public class MEDIADataAccess
    {



        public static ApiOutputWrap UploadImage(Dictionary<string, string> oPageDataSpec, HttpContext oHttpContext)
        {

            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();

            try
            {
                //var baseUrl =  AppDomain.CurrentDomain.GetData("BaseUrl").ToString();
                string folderpathGet = "";
                string FolderID = "";
                string FImageType = "";
                string RootFolderName = "";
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
                                var filePath = ConfigKey.LARIMGPATH;//Path.Combine(Directory.GetCurrentDirectory(), "wwwroot/images");

                                if (!Directory.Exists(filePath))
                                {
                                    Directory.CreateDirectory(filePath);
                                }

                                var path = filePath;
                                filePath = Path.Combine(path, oUploadImageList[i].RootFolderName!);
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
                                RootFolderName = oUploadImageList[i].RootFolderName!;
                                FImageType = oUploadImageList[i].ImgType!;
                                Guid GUID = Guid.NewGuid();
                                var uniqueFileName = $"{GUID.ToString()}_MEDIA" + Path.GetExtension(oUploadImageList[i].title);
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

                string AppURL = "";

                if (oHttpContext.Request.IsHttps)
                {
                    AppURL = "https://" + oHttpContext.Request.Host.Value;
                }
                else
                {
                    AppURL = "http://" + oHttpContext.Request.Host.Value;
                }

                DirectoryInfo d = new DirectoryInfo(folderpathGet);
                FileInfo[] Files = d.GetFiles();
                MEDIAUploadedImages oMEDIAUploadedImages = new MEDIAUploadedImages();
                oMEDIAUploadedImages.MEDIAImagesList = new List<MEDIAImagesList>();
                foreach (FileInfo file in Files)
                {

                    byte[] imageArray = System.IO.File.ReadAllBytes(ConfigKey.LARIMGPATH + Path.Combine("/" + RootFolderName + "/" + FolderID + "/" + FImageType + "/", file.Name));
                    string base64ImageRepresentation = Convert.ToBase64String(imageArray);

                    MEDIAImagesList oMEDIAImagesList = new MEDIAImagesList();
                    oMEDIAImagesList.Name = file.Name;
                    oMEDIAImagesList.URL = base64ImageRepresentation;//AppURL + Path.Combine("/images/" + RootFolderName + "/" + FolderID + "/" + FImageType + "/", file.Name);
                    oMEDIAUploadedImages.MEDIAImagesList.Add(oMEDIAImagesList);
                }

                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oMEDIAUploadedImages));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {

                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** UploadImage() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("UploadImage()", oException);
            }

            return oRetResponse;
        }

        public static ApiOutputWrap GetUploadImage(Dictionary<string, string> oPageDataSpec, HttpContext oHttpContext)
        {

            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();

            try
            {
                //var baseUrl =  AppDomain.CurrentDomain.GetData("BaseUrl").ToString();

                Dictionary<string, string> oRetValue = new Dictionary<string, string>();
                string UploadImagesfile = oPageDataSpec["FolderID"];
                string ImageType = oPageDataSpec["ImageType"];
                string RootFolderName = oPageDataSpec["RootFolderName"];
                //var filePath = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot/images");
                var filePath = ConfigKey.LARIMGPATH;//Path.Combine(Directory.GetCurrentDirectory(), "wwwroot/images");
                if (!Directory.Exists(filePath))
                {
                    Directory.CreateDirectory(filePath);
                }
                var path = filePath;
                filePath = Path.Combine(path, RootFolderName);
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


                string AppURL = "";

                if (oHttpContext.Request.IsHttps)
                {
                    AppURL = "https://" + oHttpContext.Request.Host.Value;
                }
                else
                {
                    AppURL = "http://" + oHttpContext.Request.Host.Value;
                }

                DirectoryInfo d = new DirectoryInfo(ActualFolderPath);
                FileInfo[] Files = d.GetFiles();
                MEDIAUploadedImages oMEDIAUploadedImages = new MEDIAUploadedImages();
                oMEDIAUploadedImages.MEDIAImagesList = new List<MEDIAImagesList>();

                foreach (FileInfo file in Files)
                {

                    byte[] imageArray = System.IO.File.ReadAllBytes(ConfigKey.LARIMGPATH + Path.Combine("/" + RootFolderName + "/" + UploadImagesfile + "/" + ImageType + "/", file.Name));
                    string base64ImageRepresentation = Convert.ToBase64String(imageArray);

                    MEDIAImagesList oMEDIAImagesList = new MEDIAImagesList();
                    oMEDIAImagesList.Name = file.Name;
                    oMEDIAImagesList.URL = base64ImageRepresentation;//AppURL + Path.Combine("/images/" + RootFolderName + "/" + FolderID + "/" + FImageType + "/", file.Name);
                    oMEDIAUploadedImages.MEDIAImagesList.Add(oMEDIAImagesList);
                }

                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oMEDIAUploadedImages));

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

        public static ApiOutputWrap DeleteUploadImage(Dictionary<string, string> oPageDataSpec, HttpContext oHttpContext)
        {

            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            string UploadImagesfile = oPageDataSpec["FolderID"];
            string ImageType = oPageDataSpec["ImageType"];
            string ImageName = oPageDataSpec["ImageName"];
            string RootFolderName = oPageDataSpec["RootFolderName"];
            try
            {
                //var baseUrl =  AppDomain.CurrentDomain.GetData("BaseUrl").ToString();

                // var filePath = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot/images");
                var filePath = ConfigKey.LARIMGPATH;
                var path = filePath;
                filePath = Path.Combine(path, RootFolderName);
                path = filePath;
                filePath = Path.Combine(filePath, UploadImagesfile!);
                var ActualFolderPath = Path.Combine(filePath, ImageType!);
                var dbPath = Path.Combine(ActualFolderPath, ImageName);
                if (File.Exists(dbPath))
                {
                    File.Delete(dbPath);
                }


                string AppURL = "";

                if (oHttpContext.Request.IsHttps)
                {
                    AppURL = "https://" + oHttpContext.Request.Host.Value;
                }
                else
                {
                    AppURL = "http://" + oHttpContext.Request.Host.Value;
                }

                DirectoryInfo d = new DirectoryInfo(ActualFolderPath);
                FileInfo[] Files = d.GetFiles();
                MEDIAUploadedImages oMEDIAUploadedImages = new MEDIAUploadedImages();
                oMEDIAUploadedImages.MEDIAImagesList = new List<MEDIAImagesList>();
               
                foreach (FileInfo file in Files)
                {

                    byte[] imageArray = System.IO.File.ReadAllBytes(ConfigKey.LARIMGPATH + Path.Combine("/" + RootFolderName + "/" + UploadImagesfile + "/" + ImageType + "/", file.Name));
                    string base64ImageRepresentation = Convert.ToBase64String(imageArray);

                    MEDIAImagesList oMEDIAImagesList = new MEDIAImagesList();
                    oMEDIAImagesList.Name = file.Name;
                    oMEDIAImagesList.URL = base64ImageRepresentation;//AppURL + Path.Combine("/images/" + RootFolderName + "/" + FolderID + "/" + FImageType + "/", file.Name);
                    oMEDIAUploadedImages.MEDIAImagesList.Add(oMEDIAImagesList);
                }



                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oMEDIAUploadedImages));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {

                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** DeleteUploadImage() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("DeleteUploadImage()", oException);
            }

            return oRetResponse;
        }



    }
}
