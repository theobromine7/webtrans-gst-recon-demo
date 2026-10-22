using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using RafaiWFCore.CoreDesign;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.ExternalDataServices
{
    public class PartyDetails
    {
        public static async Task<ApiOutputWrap> Get_PartyDetailsByGstNoAsync(ApiInputWrap oPostData)
        {
            var configuration = new ConfigurationBuilder()
                .SetBasePath(Directory.GetCurrentDirectory())
                .AddJsonFile("appsettings.json").Build();

            string apiUrl = configuration["GetPartyDetailsApiUrl"];

            ApiOutputWrap oApiOutput = new ApiOutputWrap();

            try
            {
                var gstNo = oPostData.DataInPackets.ContainsKey("PartyGstNo")
                    ? oPostData.DataInPackets["PartyGstNo"]
                    : "";

                var stateRowId = oPostData.DataInPackets.ContainsKey("StateRowId")
                    ? oPostData.DataInPackets["StateRowId"]
                    : "";

                var requestBody = new
                {
                    PartyGstNo = gstNo,
                    AddressStateRowId = stateRowId
                };

                string json = JsonConvert.SerializeObject(requestBody);

                using var client = new HttpClient();
                var content = new StringContent(json, Encoding.UTF8, "application/json");

                var response = await client.PostAsync(apiUrl, content);
                string result = await response.Content.ReadAsStringAsync();

                if (!response.IsSuccessStatusCode)
                {
                    oApiOutput.Result = -1;
                    oApiOutput.ErrorMsg = "API Error : " + result;
                    return oApiOutput;
                }

               
                var outerObj = JObject.Parse(result);

                if (outerObj["Result"]?.ToString() != "1")
                {
                    oApiOutput.Result = -1;
                    oApiOutput.ErrorMsg = "Party not found.";
                    return oApiOutput;
                }

                string innerJson = outerObj["dataOutPacket"]?[0]?.ToString();

                var finalObj = JObject.Parse(innerJson);
                

                if (finalObj["FoundStatus"]?.ToString() != "1")
                {
                    oApiOutput.Result = -1;
                    oApiOutput.ErrorMsg = "GST Not Found.";
                    return oApiOutput;
                }

                var partyJson = finalObj.ToString();
                DataTable dt = new DataTable();

                using (SqlConnection con = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand cmd = new SqlCommand("lgt_sp_GetPartyDetailsByGst", con))
                    {
                        cmd.CommandType = CommandType.StoredProcedure;
                        cmd.Parameters.AddWithValue("@json", partyJson);

                        using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                        {
                            da.Fill(dt);
                        }
                    }
                }

                if (dt.Rows.Count > 0)
                {
                    var row = dt.Rows[0];

                    var mappedData = new
                    {
                        GstCustWise = row["GstCustWise"]?.ToString(),
                        CustName = row["CustName"]?.ToString(),
                        Line1 = row["Line1"]?.ToString(),
                        Line2 = row["Line2"]?.ToString(),
                        PinCode = row["PinCode"]?.ToString(),
                        StateCode = row["StateCode"]?.ToString(),
                        TaxType = row["TaxType"]?.ToString()
                    };

                    Dictionary<string, string> oRetValue = new Dictionary<string, string>();
                    oRetValue.Add("PartyDetails", JsonConvert.SerializeObject(mappedData));
                    oApiOutput.DataOutPackets = oRetValue;
                }
            }
            catch (Exception ex)
            {
                oApiOutput.Result = -1;
                oApiOutput.ErrorMsg = "Exception: " + ex.Message;
            }

            return oApiOutput;
        }

        public static async Task<ApiOutputWrap> Get_AreaDetailsByPincodeAsync(ApiInputWrap oPostData)
        {
            ApiOutputWrap oApiOutput = new ApiOutputWrap();

            try
            {
                string pincode = oPostData.DataInPackets.ContainsKey("Pincode")
                    ? oPostData.DataInPackets["Pincode"]
                    : "";

                if (string.IsNullOrEmpty(pincode))
                {
                    oApiOutput.Result = -1;
                    oApiOutput.ErrorMsg = "Pincode is required.";
                    return oApiOutput;
                }

                DataTable dt = new DataTable();

                using (SqlConnection con = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand cmd = new SqlCommand("lgt_sp_GetAreaDetailsByPincode", con))
                    {
                        cmd.CommandType = CommandType.StoredProcedure;
                        cmd.Parameters.AddWithValue("@Pincode", pincode);

                        using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                        {
                            da.Fill(dt);
                        }
                    }
                }

                if (dt.Rows.Count > 0)
                {
                    var row = dt.Rows[0];

                    var mappedData = new
                    {
                        AreaCode = row["AreaCode"]?.ToString(),
                        AreaName = row["AreaName"]?.ToString(),
                        CityCode = row["CityCode"]?.ToString(),
                        CityName = row["CityName"]?.ToString(),
                        DistrictCode = row["DistrictCode"]?.ToString(),
                        DistrictName = row["DistrictName"]?.ToString(),
                        StateCode = row["StateCode"]?.ToString(),
                        StateName = row["StateName"]?.ToString(),
                        CountryCode = row["CountryCode"]?.ToString(),
                        CountryName = row["CountryName"]?.ToString()
                    };

                    Dictionary<string, string> oRetValue = new Dictionary<string, string>();
                    oRetValue.Add("AreaDetails", JsonConvert.SerializeObject(mappedData));
                    oApiOutput.DataOutPackets = oRetValue;
                    oApiOutput.Result = 1;
                }
                else
                {
                    oApiOutput.Result = -1;
                    oApiOutput.ErrorMsg = "Area not found for this Pincode.";
                }
            }
            catch (Exception ex)
            {
                oApiOutput.Result = -1;
                oApiOutput.ErrorMsg = "Exception: " + ex.Message;
            }

            return oApiOutput;
        }
    }
}
