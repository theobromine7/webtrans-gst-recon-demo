using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Http.Extensions;
using Microsoft.AspNetCore.Mvc;
using System.Collections;
using System.Runtime.CompilerServices;
using RafaiWFCore.CoreDesign;
using LogisticsCoreApi;
using RafaiWFCore.ApiLogger;
//using LogisticsCoreApi.DataServices.Transactions;
using RafaiWFOrm;
using System.Text.Json;
using RafaiWFCore.Utility;
using LogisticsCoreApi.ExternalDataServices;
using System.Reflection;
using Microsoft.Extensions.DependencyInjection;
using System.Reflection.PortableExecutable;
using LogisticsCoreApi.ExternalDataModel;
using Microsoft.Extensions.Configuration;

namespace WebtransCoreWebApp.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class UiFlowDispatcherController : Controller
    {

        [HttpPost("/api/UiFlowDispatcher/Main")]
        public async Task<ApiOutputWrap> MainPost([FromBody] ApiInputWrap oPostData)
        {
            await LogRequestData(HttpContext, "UiFlowDispatcher/Main");

            UiApiService oService = AppGlobalConfigData.UI_API_SERVICE_CACHE[oPostData.ComponentId!];
            keepSessionBehaviorAlive(HttpContext);

            ApiOutputWrap oApiOutputWrap = (ApiOutputWrap)oService.UiServiceMethod!.Invoke(oService.UiServiceObject, new object[] { oPostData, HttpContext })!;

            return oApiOutputWrap;
        }


        [AcceptVerbs("GET", "POST", "PUT", "DELETE", "PATCH")]
        [Route("/api/jwfApiDataService/{actionName}")]
        public async Task<IActionResult> jwfApiDataService([FromRoute] string actionName)
        {
            await LogRequestData(HttpContext, $"jwfApiDataService/{actionName}");
            keepSessionBehaviorAlive(HttpContext);

            var controller = new JwfDataServices
            {
                ControllerContext = new ControllerContext
                {
                    HttpContext = HttpContext
                }
            };

            MethodInfo? method = typeof(JwfDataServices).GetMethods()
                .FirstOrDefault(m => m.GetCustomAttribute<ActionNameAttribute>()?.Name == actionName);

            if (method != null)
            {
                var parameterType = method.GetParameters().FirstOrDefault()?.ParameterType;

                if (parameterType == null)
                    return BadRequest("Invalid method parameters.");
                using var reader = new StreamReader(Request.Body);
                var bodyJson = await reader.ReadToEndAsync();
                if (string.IsNullOrWhiteSpace(bodyJson))
                    bodyJson = "{}";
                var deserializedObject = JsonSerializer.Deserialize(bodyJson, parameterType);

                if (deserializedObject == null)
                    return BadRequest("Failed to build request from input sources.");

                var result = method.Invoke(controller, new object[] { deserializedObject });

                return Ok(result);
            }
            else
            {  // Handle body for POST, PUT, PATCH
                using var reader = new StreamReader(Request.Body);
                var bodyJson = await reader.ReadToEndAsync();
                if (string.IsNullOrWhiteSpace(bodyJson))
                    bodyJson = "{}";
                // Collect query, headers, and body separately
                var headers = Request.Headers.ToDictionary(k => k.Key, v => v.Value.ToString(), StringComparer.OrdinalIgnoreCase);
                var queryParams = Request.Query.ToDictionary(k => k.Key, v => v.Value.ToString(), StringComparer.OrdinalIgnoreCase);
                // var bodyJson = oPostData?.GetRawText() ?? "{}";

                var output = await controller.RequestExternolAPI(actionName, bodyJson, headers, queryParams);

                return Ok(output);
            }
        }


        [AcceptVerbs("GET", "POST", "PUT", "DELETE", "PATCH")]
        [Route("/api/ExternalAPI/{actionName}")]
        public async Task<IActionResult> ExternolAPI([FromRoute] string actionName)
        {
            await LogRequestData(HttpContext, $"ExternolAPI/{actionName}");
            keepSessionBehaviorAlive(HttpContext);

            var controller = HttpContext.RequestServices.GetService<ExternalAPI>();
            controller.ControllerContext = new ControllerContext
            {
                HttpContext = HttpContext
            };


            MethodInfo? method = typeof(ExternalAPI).GetMethods().FirstOrDefault(m => m.GetCustomAttribute<ActionNameAttribute>()?.Name == actionName);
            if (method != null)
            {
                var parameterType = method.GetParameters().FirstOrDefault()?.ParameterType;

                if (parameterType == null)
                    return BadRequest("Invalid method parameters.");
                using var reader = new StreamReader(Request.Body);
                var bodyJson = await reader.ReadToEndAsync();
                if (string.IsNullOrWhiteSpace(bodyJson))
                    bodyJson = "{}";
                var deserializedObject = JsonSerializer.Deserialize(bodyJson, parameterType);

                if (deserializedObject == null)
                    return BadRequest("Failed to build request from input sources.");

                var result = method.Invoke(controller, new object[] { deserializedObject });

                return Ok(result);
            }
            else
            {
                return NotFound(new
                {
                    Status = 404,
                    Message = $"API endpoint '/api/ExternalAPI/{actionName}' not found or unsupported."
                });

            }

        }


        private async Task LogRequestData(HttpContext context, string actionName = "")
        {
            var request = context.Request;
            request.EnableBuffering();

            var headers = request.Headers.ToDictionary(h => h.Key, h => h.Value.ToString());
            var query = request.Query.ToDictionary(q => q.Key, q => q.Value.ToString());

            string bodyStr = "";
            using (var reader = new StreamReader(request.Body, leaveOpen: true))
            {
                bodyStr = await reader.ReadToEndAsync();
                request.Body.Position = 0;
            }

            var log = new
            {
                Timestamp = DateTime.Now,
                Method = request.Method,
                Url = request.GetDisplayUrl(),
                Action = actionName,
                Headers = headers,         // <-- Don't pre-serialize
                QueryParams = query,       // <-- Don't pre-serialize
                Body = bodyStr             // <-- Raw string, OK here
            };

            ApiLogService.writeApiLog(LogType.Debug, "RequestLog", JsonSerializer.Serialize(log, new JsonSerializerOptions
            {
                WriteIndented = false,
                Encoder = System.Text.Encodings.Web.JavaScriptEncoder.UnsafeRelaxedJsonEscaping // <- This is optional if you want pretty-printed double quotes
            }));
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



//using Microsoft.AspNetCore.Http;
//using Microsoft.AspNetCore.Http.Extensions;
//using Microsoft.AspNetCore.Mvc;
//using System.Collections;
//using System.Runtime.CompilerServices;
//using RafaiWFCore.CoreDesign;
//using LogisticsCoreApi;
//using RafaiWFCore.ApiLogger;
//using LogisticsCoreApi.DataServices.Transactions;
//using RafaiWFOrm;
//using System.Text.Json;
//using RafaiWFCore.Utility;

//namespace WebtransCoreWebApp.Controllers
//{
//    [Route("api/[controller]")]
//    [ApiController]
//    public class UiFlowDispatcherController : Controller
//    {       
//        [HttpPost("/api/UiFlowDispatcher/Main")]
//        public ApiOutputWrap MainPost(ApiInputWrap oPostData)
//        {
//            UiApiService oService = AppGlobalConfigData.UI_API_SERVICE_CACHE[oPostData.ComponentId!];
//            keepSessionBehaviorAlive(HttpContext);
//            ApiOutputWrap oApiOutputWrap = (ApiOutputWrap)oService.UiServiceMethod!.Invoke(oService.UiServiceObject, new object[] { oPostData, HttpContext })!;

//            return oApiOutputWrap;
//        }

//        private static void keepSessionBehaviorAlive(HttpContext oHttpContext)
//        {
//            string sSessionValue = "";
//            int nSessionKeys = oHttpContext.Session.Keys.ToArray().Length;

//            if (nSessionKeys < 1)
//            {
//                sSessionValue = DateTime.Now.ToString("yyyy-MM-dd T HH:mm:ss.fffffff");
//                oHttpContext.Session.SetString("SessionStartTime", sSessionValue);
//                Console.WriteLine(string.Format("Dot net core session started [Time, Session id, Session Keys Count, Session Data] ['{0}', '{1}', '{2}', '{3}']",
//                        DateTime.Now.ToString("yyyy-MM-dd T HH:mm:ss.fffffff"),
//                        oHttpContext.Session.Id, nSessionKeys, sSessionValue));
//            }
//            else
//            {
//                sSessionValue = oHttpContext.Session.GetString("SessionStartTime")!;
//                Console.WriteLine(string.Format("Dot net core session is ALREADY ACTIVE [Time, Session id, Session Keys Count, Session Data] ['{0}', '{1}', '{2}', '{3}']",
//                        DateTime.Now.ToString("yyyy-MM-dd T HH:mm:ss.fffffff"),
//                        oHttpContext.Session.Id, nSessionKeys, sSessionValue));

//            }
//        }
//    }
//}
