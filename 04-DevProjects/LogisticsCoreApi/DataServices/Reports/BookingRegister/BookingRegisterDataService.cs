using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Http.Extensions;
using Microsoft.AspNetCore.Mvc;
using RafaiWFOrm;
using System.Linq.Expressions;
using RafaiWFCore.ApiLogger;
using Newtonsoft.Json;
using RafaiWFCore.Utility;
using LogisticsCoreApi.DataServices.Transactions.Lhs;
using Microsoft.AspNetCore.Mvc.Routing;
using System.Net.Http;
using Azure.Core;

namespace LogisticsCoreApi.DataServices.Reports.BookingRegister
{
    public class BookingRegisterDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            try
            {
                Console.WriteLine(String.Format("Reached landing point of Booking Register data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getBookingRegisterPageData":
                        oApiOutputWrap.DataOutPackets = BookingRegisterDataAccess.getBookingRegisterPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "getGridReportWrapperResult":
                        oApiOutputWrap = BookingRegisterDataAccess.getGridReportWrapperResult(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Booking Register API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }

            return oApiOutputWrap;
        }

    }
}
