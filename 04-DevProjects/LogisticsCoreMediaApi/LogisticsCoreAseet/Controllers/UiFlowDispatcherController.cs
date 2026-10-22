using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Http.Extensions;
using Microsoft.AspNetCore.Mvc;
using System.Collections;
using System.Runtime.CompilerServices;
using RafaiWFCore.CoreDesign;
using LogisticsCoreAseet;
using RafaiWFCore.ApiLogger;
using LogisticsCoreAseet.DataServices.Transactions;
using RafaiWFOrm;
using System.Text.Json;
using RafaiWFCore.Utility;



namespace LogisticsCoreAseet.Controllers
{
    [ApiController]
     [Route("api/[controller]")]
    public class UiFlowDispatcherController : Controller
    {
       
        [HttpPost("/api/UiFlowDispatcher/Main")]
        public ApiOutputWrap MainPost(ApiInputWrap oPostData)
        {
            UiApiService oService = AppGlobalConfigData.UI_API_SERVICE_CACHE[oPostData.ComponentId!];
            keepSessionBehaviorAlive(HttpContext);
            ApiOutputWrap oApiOutputWrap = (ApiOutputWrap)oService.UiServiceMethod!.Invoke(oService.UiServiceObject, new object[] { oPostData, HttpContext })!;

            return oApiOutputWrap;
        }

        private static void keepSessionBehaviorAlive(HttpContext oHttpContext)
        {
            string sSessionValue = "";
            int nSessionKeys = oHttpContext.Session.Keys.ToArray().Length;

            if (nSessionKeys < 1)
            {
                sSessionValue = DateTime.Now.ToString("yyyy-MM-dd T HH:mm:ss.fffffff");
                oHttpContext.Session.SetString("SessionStartTime", sSessionValue);
                Console.WriteLine(string.Format("Dot net core session started [Time, Session id, Session Keys Count, Session Data] ['{0}', '{1}', '{2}', '{3}']",
                        DateTime.Now.ToString("yyyy-MM-dd T HH:mm:ss.fffffff"),
                        oHttpContext.Session.Id, nSessionKeys, sSessionValue));
            }
            else
            {
                sSessionValue = oHttpContext.Session.GetString("SessionStartTime")!;
                Console.WriteLine(string.Format("Dot net core session is ALREADY ACTIVE [Time, Session id, Session Keys Count, Session Data] ['{0}', '{1}', '{2}', '{3}']",
                        DateTime.Now.ToString("yyyy-MM-dd T HH:mm:ss.fffffff"),
                        oHttpContext.Session.Id, nSessionKeys, sSessionValue));

            }
        }
        
    }
}
