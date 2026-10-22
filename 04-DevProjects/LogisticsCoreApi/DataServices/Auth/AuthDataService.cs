using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DataServices.Transactions;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;

namespace LogisticsCoreApi.DataServices.Auth
{
    internal class AuthDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of Auth data service with context '{0}'", oPostData.FlowContext));
                //GdmDataAccess.populateGdmDetailPocoList(new GdmEntity(),new Dictionary<string, string>());
                switch (oPostData.FlowContext)
                {
                    case "login":
                        //oApiOutputWrap.DataOutPackets = AuthDataAccess.ValidateUser(oPostData.DataInPackets!);
                        oApiOutputWrap = AuthDataAccess.ValidateUser(oPostData.DataInPackets!);
                        break;
                    case "changepassword":
                        oApiOutputWrap.DataOutPackets = AuthDataAccess.ChangePassword(oPostData.DataInPackets!);
                        break;
                    case "SaveLegacySession":
                        oApiOutputWrap = AppDataAccess.getSessionData(oPostData.DataInPackets!);
                        break;

                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in App Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }

            return oApiOutputWrap;
        }
    }
}
