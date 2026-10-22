using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
//using JwfApiInfra.Models;
using LogisticsCoreApi.ExternalDataModel;
using Microsoft.AspNetCore.Mvc;

using System.Net;
using System.Net.Http;
//using System.Web.Http;
using System.Web.Http.Tracing;
using LogisticsCoreApi.DataServices.Transactions.Indent;
using RafaiWFCore.CoreDesign;
using Newtonsoft.Json;
using Microsoft.Extensions.Configuration;
using Microsoft.AspNetCore.Http;
using LogisticsCoreApi.DomainDesign;


namespace LogisticsCoreApi.ExternalDataServices
{
    public class JwfDataServices : Controller
    {

        public async Task<String> RequestExternolAPI(string actionName,string jsonBody,Dictionary<string, string> headers, Dictionary<string, string> queryParams)
        {
           
            var output = "";

            try
            {
                var configuration = new ConfigurationBuilder()
               .SetBasePath(Directory.GetCurrentDirectory())
               .AddJsonFile("appsettings.json").Build();

                string apiUrl = configuration["JWFFMLLEGACYURL"];

                var baseUrl = apiUrl;
                var queryString = string.Join("&", queryParams.Select(kvp =>
                    $"{Uri.EscapeDataString(kvp.Key)}={Uri.EscapeDataString(kvp.Value)}"));
                var fullUrl = $"{baseUrl}{actionName}";
                if (!string.IsNullOrWhiteSpace(queryString))
                    fullUrl += "?" + queryString;

                using var client = new HttpClient();
               var request=new HttpRequestMessage(HttpMethod.Post, fullUrl);
                if (Request is null || Request.Method == HttpMethods.Get || Request.Method == HttpMethods.Delete)
                {
                    // GET and DELETE normally don't send a body
                    request = new HttpRequestMessage(HttpMethod.Get, fullUrl);
                    jsonBody = "{}";
                }
               // else {  request = new HttpRequestMessage(HttpMethod.Post, fullUrl); }
                    
               // var request = new HttpRequestMessage(HttpMethod.Post, fullUrl);

                // Apply headers
                var headersToIgnore = new HashSet<string>(StringComparer.OrdinalIgnoreCase)
        {
            "Content-Length", "Content-Type", "Host"
        };

                foreach (var kvp in headers)
                {
                    if (!headersToIgnore.Contains(kvp.Key))
                    {
                        request.Headers.TryAddWithoutValidation(kvp.Key, kvp.Value);
                    }
                }

                // Add JSON body
                request.Content = new StringContent(jsonBody, Encoding.UTF8, "application/json");

                var response = await client.SendAsync(request);
                var responseString = await response.Content.ReadAsStringAsync();

                if (response.IsSuccessStatusCode)
                {

                    output = responseString;
                    //output.ErrorMsg = "API responded Successfuly parse response.";
                     //   output.DataOutPackets["Response"] = responseString;
                    
                }
                else
                {
                    output = responseString;
                  //  output.ErrorMsg = $"External API error: {response.StatusCode}";
                   // output.DataOutPackets["Response"] = responseString;
                }
            }
            catch (Exception ex)
            {
                output = $"Exception: {ex.Message}";
                // output.ErrorMsg = $"Exception: {ex.Message}";
            }

            return output;
        }

       

    }
}
