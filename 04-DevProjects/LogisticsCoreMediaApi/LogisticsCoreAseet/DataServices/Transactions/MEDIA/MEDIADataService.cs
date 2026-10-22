
using LogisticsCoreAseet.DataServices.Transactions.MEDIA;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreAseet.DataServices.Transactions.MEDIA
{
    public class MEDIADataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of CashMemo data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                   
                    case "UploadImage":

                        oApiOutputWrap = MEDIADataAccess.UploadImage(oPostData.DataInPackets!,oHttpContext);
                        break;
                    case "GetUploadImage":

                        oApiOutputWrap = MEDIADataAccess.GetUploadImage(oPostData.DataInPackets!,oHttpContext);
                        break;

                    case "DeleteUploadImage":

                        oApiOutputWrap = MEDIADataAccess.DeleteUploadImage(oPostData.DataInPackets!,oHttpContext);
                        break;

                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in CashMemo API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }

            return oApiOutputWrap;
        }
    }
}
