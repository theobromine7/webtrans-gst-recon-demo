using LogisticsCoreApi.DataServices.Transactions.CashMemo;
using LogisticsCoreApi.DataServices.Transactions.DRS;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

using LogisticsCoreApi.DomainDesign;
namespace LogisticsCoreApi.DataServices.Transactions.LAR
{
    public class LARDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of CashMemo data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getLAREntryPageData":
                        oApiOutputWrap.DataOutPackets = LARDataAccess.getLAREntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "saveLAREntityGraphMain":
                        oApiOutputWrap = LARDataAccess.saveLAREntityGraphMain(oPostData.DataInPackets["saveLAREntityGraphMain"], oPostData.CoreSessionData!);
                        break;

                    case "GetLARList":
                        oApiOutputWrap = LARListDataAccess.GetLARList(oPostData.DataInPackets["LARViewListSearchParms"], oPostData.CoreSessionData!);
                        break;
                    case "UploadImage":

                        oApiOutputWrap = LARDataAccess.UploadImage(oPostData.DataInPackets!);
                        break;
                    case "GetUploadImage":

                        oApiOutputWrap = LARDataAccess.GetUploadImage(oPostData.DataInPackets!);
                        break;

                    case "DeleteUploadImage":

                        oApiOutputWrap = LARDataAccess.DeleteUploadImage(oPostData.DataInPackets!);
                        break;
                    case "GetGDMData":

                        oApiOutputWrap.DataOutPackets = LARDataAccess.GetGDMData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "CheckLRData":

                        oApiOutputWrap.DataOutPackets = LARDataAccess.CheckLRData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "CheckGDMLAR":

                        oApiOutputWrap.DataOutPackets = LARDataAccess.CheckGDMLAR(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                oApiOutputWrap = ApiResult.Failed(oException, "Error in CashMemo API Service Handler", new Dictionary<string, string>());
                oApiOutputWrap.DataOutPackets[oPostData.FlowContext!] = oApiOutputWrap.ErrorMsg;
            }

            return oApiOutputWrap;
        }
    }
}
