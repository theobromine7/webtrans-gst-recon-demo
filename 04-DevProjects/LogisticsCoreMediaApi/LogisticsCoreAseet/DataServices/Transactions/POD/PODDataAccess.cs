

using Azure.Core;

using LogisticsCoreAseet.DataModel.RafaiWFOrm.Transactions.POD;

using LogisticsCoreAseet.DataServices.Domain;
using LogisticsCoreAseet.DomainDesign;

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
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Xml.Linq;


namespace LogisticsCoreAseet.DataServices.Transactions.POD
{
    public class PODDataAccess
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
                                // var filePath = Path.Combine(Directory.GetCurrentDirectory(), "wwwroot/images");
                                var filePath = ConfigKey.PODIMGPATH;
                                if (!Directory.Exists(filePath))
                                {
                                    Directory.CreateDirectory(filePath);
                                }

                                var paths = filePath;
                                filePath = Path.Combine(paths, oUploadImageList[i].RootFolderName!);
                                if (!Directory.Exists(filePath))
                                {
                                    Directory.CreateDirectory(filePath);
                                }
                                //path = filePath;

                                //filePath = Path.Combine(filePath, oUploadImageList[i].FolderID!);
                                //if (!Directory.Exists(filePath))
                                //{
                                //    Directory.CreateDirectory(filePath);
                                //}
                                var ActualFolderPath = filePath;
                                //var ActualFolderPath = Path.Combine(filePath, oUploadImageList[i].ImgType!);
                                //if (!Directory.Exists(ActualFolderPath))
                                //{
                                //    Directory.CreateDirectory(ActualFolderPath);

                                //}
                                folderpathGet = ActualFolderPath;
                                FolderID = oUploadImageList[i].FolderID!;
                                RootFolderName = oUploadImageList[i].RootFolderName!;

                                DirectoryInfo dir = new DirectoryInfo(folderpathGet);
                                FileInfo[] Filess = dir.GetFiles();


                                bool ISMainFile = false;
                                string MatchNn = FolderID.ToString();
                                foreach (FileInfo file in Filess)
                                {
                                    string fname = Path.GetFileNameWithoutExtension(file.Name);
                                    if (fname.ToLower()== MatchNn.ToLower())
                                    {
                                        ISMainFile = true;
                                     
                                    }
                                   
                                }

                                if(ISMainFile)
                                {
                                    Guid GUID = Guid.NewGuid();
                                    long millisecond = DateTimeOffset.Now.ToUnixTimeMilliseconds();
                                    var uniqueFileName = FolderID.ToString() + "_POD_" + millisecond.ToString() + Path.GetExtension(oUploadImageList[i].title);

                                    var dbPath = Path.Combine(folderpathGet, uniqueFileName);
                                    Regex regex = new Regex(@"^[\w/\:.-]+;base64,");
                                    string base64File = oUploadImageList[i].ImageData!;
                                    base64File = regex.Replace(base64File, string.Empty);
                                    byte[] bytes = Convert.FromBase64String(base64File);

                                    //byte[] bytes = Convert.FromBase64String(oUploadImageList[i].ImageData!);
                                        //File.SetAttributes(ActualFolderPath, FileAttributes.Normal);
                                        File.WriteAllBytes(dbPath, bytes);
                                    

                                }
                                else
                                {
                                  
                                    var uniqueFileName = FolderID.ToString() + Path.GetExtension(oUploadImageList[i].title);

                                    var dbPath = Path.Combine(folderpathGet, uniqueFileName);
                                    Regex regex = new Regex(@"^[\w/\:.-]+;base64,");
                                    string base64File = oUploadImageList[i].ImageData!;
                                     base64File = regex.Replace(base64File, string.Empty);
                                    byte[] bytes = Convert.FromBase64String(base64File);
                                    File.WriteAllBytes(dbPath, bytes);
                                    
                                }
                                // FImageType = oUploadImageList[i].ImgType!;
                      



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
                PODUploadedImages oPODUploadedImages = new PODUploadedImages();
                oPODUploadedImages.PODImagesList = new List<PODImagesList>();
               

                string MatchName = FolderID.ToString();
                foreach (FileInfo file in Files)
                {
                    if (file.Name.ToLower().StartsWith(MatchName.ToLower()))
                    {
                        byte[] imageArray = System.IO.File.ReadAllBytes(Path.Combine(folderpathGet, file.Name));
                        string base64ImageRepresentation = Convert.ToBase64String(imageArray);
                        PODImagesList oPODImagesList = new PODImagesList();
                        oPODImagesList.Name = file.Name;
                        oPODImagesList.URL = base64ImageRepresentation;
                        oPODUploadedImages.PODImagesList.Add(oPODImagesList);




                    }
                }

                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oPODUploadedImages));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {

                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** POD UploadImage() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("POD UploadImage()", oException);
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
                var filePath = ConfigKey.PODIMGPATH;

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
                //path = filePath;

                //filePath = Path.Combine(filePath, UploadImagesfile!);
                //if (!Directory.Exists(filePath))
                //{
                //    Directory.CreateDirectory(filePath);
                //}

                var ActualFolderPath = filePath;//Path.Combine(filePath, ImageType!);
                //if (!Directory.Exists(ActualFolderPath))
                //{
                //    Directory.CreateDirectory(ActualFolderPath);

                //}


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
                PODUploadedImages oPODUploadedImages = new PODUploadedImages();
                oPODUploadedImages.PODImagesList = new List<PODImagesList>();
                string MatchName = UploadImagesfile.ToString();
                foreach (FileInfo file in Files)
                {
                    if (file.Name.ToLower().StartsWith(MatchName.ToLower()))
                    {
                        byte[] imageArray = System.IO.File.ReadAllBytes(Path.Combine(ActualFolderPath, file.Name));
                        string base64ImageRepresentation = Convert.ToBase64String(imageArray);
                        PODImagesList oPODImagesList = new PODImagesList();
                        oPODImagesList.Name = file.Name;
                        oPODImagesList.URL = base64ImageRepresentation;
                        oPODUploadedImages.PODImagesList.Add(oPODImagesList);

                       

                        
                    }
                }

                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oPODUploadedImages));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {

                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** POD GetUploadImage() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("POD GetUploadImage()", oException);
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

                var filePath = ConfigKey.PODIMGPATH;
                var path = filePath;
                filePath = Path.Combine(path, RootFolderName);
                //path = filePath;
                //filePath = Path.Combine(filePath, UploadImagesfile!);
                var ActualFolderPath = filePath;// Path.Combine(filePath, ImageType!);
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
                PODUploadedImages oPODUploadedImages = new PODUploadedImages();
                oPODUploadedImages.PODImagesList = new List<PODImagesList>();
                foreach (FileInfo file in Files)
                {

                    
                    if (file.Name.ToLower().StartsWith(UploadImagesfile.ToLower()))
                    {
                        byte[] imageArray = System.IO.File.ReadAllBytes(Path.Combine(ActualFolderPath, file.Name));
                        string base64ImageRepresentation = Convert.ToBase64String(imageArray);
                        PODImagesList oPODImagesList = new PODImagesList();
                        oPODImagesList.Name = file.Name;
                        oPODImagesList.URL = base64ImageRepresentation;
                        oPODUploadedImages.PODImagesList.Add(oPODImagesList);




                    }
                }


                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oPODUploadedImages));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {

                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** POD DeleteUploadImage() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("POD DeleteUploadImage()", oException);
            }

            return oRetResponse;
        }



    }
}

