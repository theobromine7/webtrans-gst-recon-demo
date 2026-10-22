using System;
using System.Collections.Generic;
using System.Data.Entity.Core.Common.CommandTrees.ExpressionBuilder;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

using LogisticsCoreApi.DataServices.Tools;
using Newtonsoft.Json;
using RafaiWFCore.CoreDesign;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using Microsoft.Data.SqlClient;
using RafaiWFOrm.RafaiWFOrm.Configuration;

using LogisticsCoreApi.DataServices.Transactions.Lr;
using LogisticsCoreApi.DataServices.Domain;
using Microsoft.Extensions.Configuration;
using Microsoft.IdentityModel.Tokens;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;

namespace LogisticsCoreApi.ExternalDataServices
{
    public class EwayBill
    {
        // Store first-time GSTs here for cross-comparison
        private static string baseConsignorGst = null;
        private static string baseConsigneeGst = null;
        // Track when a new base (first record) should start
        private static string lastEwayBillNo = null;
        public static async Task<ApiOutputWrap> Get_EWaybillAsync(ApiInputWrap oPostData)
        {
            var configuration = new ConfigurationBuilder()
                .SetBasePath(Directory.GetCurrentDirectory())
                .AddJsonFile("appsettings.json").Build();

            string apiUrl = configuration["ConsolidateEwaybillApiUrl"];
            ApiOutputWrap oApiOutput = new ApiOutputWrap();
            LrEntity ulrEntity = new LrEntity();
            LrEntity splrEntity = new LrEntity();
            List<object> aDataObjects = new List<object>();

            DateTime now = DateTime.Now;
            try
            {
                var uDataEntity = oPostData.DataInPackets.ContainsKey("DataEntity") ? oPostData.DataInPackets["DataEntity"] : "";
                ulrEntity = JsonConvert.DeserializeObject<LrEntity>(uDataEntity) ?? new LrEntity();
                var ewayBillNo = oPostData.DataInPackets.ContainsKey("EwayBillNo") ? oPostData.DataInPackets["EwayBillNo"] : "";
                var stateRowId = oPostData.DataInPackets.ContainsKey("StateRowId") ? oPostData.DataInPackets["StateRowId"] : "";

                //string apiUrl = "http://37.27.143.246:8484/api/jwfApiDataService/GetEwayBillData";

                var requestBody = new
                {
                    EwayBillNo = ewayBillNo,
                    StateRowId = stateRowId
                };

                string json = JsonConvert.SerializeObject(requestBody);
                using var client = new HttpClient();
                var content = new StringContent(json, Encoding.UTF8, "application/json");

                var response = await client.PostAsync(apiUrl, content);

                Console.WriteLine($"Status: {(int)response.StatusCode} {response.StatusCode}");
                string result = await response.Content.ReadAsStringAsync();
                if (!response.IsSuccessStatusCode)
                {
                    oApiOutput.Result = -1;
                    oApiOutput.ErrorMsg = $"API Error: {response.StatusCode} - {result}";
                    return oApiOutput;
                }

                using (SqlConnection userSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand userSqlCmd = new SqlCommand("lgt_sp_GetEwayBillData", userSqlConn))
                    {
                        userSqlCmd.CommandType = CommandType.StoredProcedure;
                        userSqlCmd.Parameters.AddWithValue("@json", result);
                        userSqlCmd.CommandTimeout = 600;
                        userSqlConn.Open();

                        SqlDataReader reader = userSqlCmd.ExecuteReader();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrHead), typeof(LrHead).GetProperties(), reader);

                        splrEntity.lrHead = (LrHead)aDataObjects[0];

                        // Read 2nd result i.e. lrcharges
                        reader.NextResult();
                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrDetail), typeof(LrDetail).GetProperties(), reader);
                        splrEntity.lrDetails = aDataObjects.Cast<LrDetail>().ToList();
                    }
                }

                // Step 4: Logic — GST match / mismatch rules
                if (ulrEntity.lrHead != null &&
                    (!string.IsNullOrEmpty(ulrEntity.lrHead.ConsignorGstNo) || !string.IsNullOrEmpty(ulrEntity.lrHead.ConsigneeGstNo)))
                {
                    bool isSameConsignor = string.Equals(ulrEntity.lrHead.ConsignorGstNo, splrEntity.lrHead.ConsignorGstNo, StringComparison.OrdinalIgnoreCase);
                    bool isSameConsignee = string.Equals(ulrEntity.lrHead.ConsigneeGstNo, splrEntity.lrHead.ConsigneeGstNo, StringComparison.OrdinalIgnoreCase);

                    if (isSameConsignor && isSameConsignee)
                    {
                        // ✅ If GSTs match
                        bool hasExistingEwaybill = ulrEntity.lrDetails != null && ulrEntity.lrDetails.Any(d => !string.IsNullOrEmpty(d.EwayBillNumber));

                        if (hasExistingEwaybill)
                        {
                            // 🔹 Only update Detail part
                            if (splrEntity.lrDetails?.Any() == true)
                            {
                                splrEntity.lrDetails.ForEach(d => d.DataState.DBAction = DBActionState.Create);
                                ulrEntity.lrDetails ??= new List<LrDetail>();
                                ulrEntity.lrDetails.AddRange(splrEntity.lrDetails);
                            }
                        }
                        else
                        {
                            // 🔹 No existing EwayBillNo → update Head (Consignor/Consignee) + Detail      ulrEntity.LrHead.CollectionArea = splrEntity.LrHead.CollectionArea;
                            ulrEntity.lrHead.DeliveryArea = splrEntity.lrHead.DeliveryArea;
                            ulrEntity.lrHead.Consignor = splrEntity.lrHead.Consignor;
                            ulrEntity.lrHead.Consignee = splrEntity.lrHead.Consignee;
                            ulrEntity.lrHead.CollectionArea = splrEntity.lrHead.CollectionArea;
                            ulrEntity.lrHead.DeliveryArea = splrEntity.lrHead.DeliveryArea;
                            ulrEntity.lrHead.ConsignorGstNo = splrEntity.lrHead.ConsignorGstNo;
                            ulrEntity.lrHead.ConsigneeGstNo = splrEntity.lrHead.ConsigneeGstNo;

                            if (splrEntity.lrDetails?.Any() == true)
                            {
                                splrEntity.lrDetails.ForEach(d => d.DataState.DBAction = DBActionState.Create);
                                ulrEntity.lrDetails ??= new List<LrDetail>();
                                ulrEntity.lrDetails.AddRange(splrEntity.lrDetails);
                            }
                        }
                    }
                    else
                    {
                        // ❌ Same GSTs → Error
                        oApiOutput.Result = -1;
                        oApiOutput.ErrorMsg = "Consignor or Consignee GST Numbers are not same.";
                    }
                }
                else
                {
                    // 🔹 GSTs not provided → overwrite from SQL entity but preserve existing UI details
                    var existingCreationDate = ulrEntity.lrHead?.CreationDate;

                    ulrEntity.lrHead.CollectionArea = splrEntity.lrHead.CollectionArea;
                    ulrEntity.lrHead.DeliveryArea = splrEntity.lrHead.DeliveryArea;
                    ulrEntity.lrHead.CollectionAddress = ulrEntity.lrHead.CollectionArea;
                    ulrEntity.lrHead.DeliveryAddress = ulrEntity.lrHead.DeliveryArea;
                    ulrEntity.lrHead.Consignor = splrEntity.lrHead.Consignor;
                    ulrEntity.lrHead.Consignee = splrEntity.lrHead.Consignee;
                    ulrEntity.lrHead.ConsignorGstNo = splrEntity.lrHead.ConsignorGstNo;
                    ulrEntity.lrHead.ConsigneeGstNo = splrEntity.lrHead.ConsigneeGstNo;
                    if (splrEntity.lrDetails?.Any() == true)
                    {
                        // Only add SQL details (don’t remove existing ones)
                        splrEntity.lrDetails.ForEach(d => d.DataState.DBAction = DBActionState.Create);
                        ulrEntity.lrDetails ??= new List<LrDetail>();
                        ulrEntity.lrDetails.AddRange(splrEntity.lrDetails);
                    }

                    if (existingCreationDate.HasValue && existingCreationDate.Value != DateTime.MinValue)
                        ulrEntity.lrHead.CreationDate = existingCreationDate;
                }
                //  Step 4: Logic — First Entry vs Next Eway Bill
                //if (ulrEntity.LrHead != null && (!string.IsNullOrEmpty(ulrEntity.LrHead.ConsignorGstNo) || !string.IsNullOrEmpty(ulrEntity.LrHead.ConsigneeGstNo)))
                //{
                //    // Compare GST Numbers
                //    bool isSameConsignor = ulrEntity.LrHead.ConsignorGstNo == splrEntity.LrHead.ConsignorGstNo;
                //    bool isSameConsignee = ulrEntity.LrHead.ConsigneeGstNo == splrEntity.LrHead.ConsigneeGstNo;

                //    if (isSameConsignor && isSameConsignee)
                //    {
                //        // ✅ Different GSTs → Add new detail
                //        if (splrEntity.LrDetails?.Any() == true)
                //        {
                //            splrEntity.LrDetails.ForEach(d => d.DataState.DBAction = DBActionState.Create);
                //            ulrEntity.LrDetails ??= new List<LrDetail>();
                //            ulrEntity.LrDetails.AddRange(splrEntity.LrDetails);
                //        }
                //       /* splrEntity.LrHead.CreationDate = ulrEntity.LrHead.CreationDate*/;

                //    }
                //    else
                //    {

                //        // ❌ Same GSTs → Error
                //        oApiOutput.Result = -1;
                //        oApiOutput.ErrorMsg = "Duplicate Entry! Consignor or Consignee GST Numbers are not same.";



                //    }
                //}
                //else
                //{
                //    //  Preserve existing CreationDate BEFORE overwriting
                //    var existingCreationDate = ulrEntity.LrHead?.CreationDate;

                //    //  First time → Assign header + details

                //    // ulrEntity.LrHead = splrEntity.LrHead;
                //    ulrEntity.LrHead.CollectionArea = splrEntity.LrHead.CollectionArea;
                //     ulrEntity.LrHead.DeliveryArea = splrEntity.LrHead.DeliveryArea;
                //    ulrEntity.LrHead.Consignor = splrEntity.LrHead.Consignor;
                //    ulrEntity.LrHead.Consignee = splrEntity.LrHead.Consignee;

                //    if (splrEntity.LrDetails?.Any() == true)
                //    {
                //        splrEntity.LrDetails.ForEach(d => d.DataState.DBAction = DBActionState.Create);
                //        ulrEntity.LrDetails ??= new List<LrDetail>();
                //        ulrEntity.LrDetails.AddRange(splrEntity.LrDetails);
                //    }

                //    //  Restore CreationDate if it was set
                //    if (existingCreationDate.HasValue && existingCreationDate.Value != DateTime.MinValue)
                //        ulrEntity.LrHead.CreationDate = existingCreationDate;

                //    //  Direct CN Creation (no indent): assign from Eway Bill SP
                //    if (ulrEntity.LrHead.CollectionArea == null || string.IsNullOrEmpty(ulrEntity.LrHead.CollectionArea.Code))
                //        ulrEntity.LrHead.CollectionArea = splrEntity.LrHead.CollectionArea;

                //    if (ulrEntity.LrHead.DeliveryArea == null || string.IsNullOrEmpty(ulrEntity.LrHead.DeliveryArea.Code))
                //        ulrEntity.LrHead.DeliveryArea = splrEntity.LrHead.DeliveryArea;

                //    if (ulrEntity.LrHead.Consignor == null || string.IsNullOrEmpty(ulrEntity.LrHead.Consignor.Code))
                //        ulrEntity.LrHead.Consignor = splrEntity.LrHead.Consignor;

                //    if (ulrEntity.LrHead.Consignee == null || string.IsNullOrEmpty(ulrEntity.LrHead.Consignee.Code))
                //        ulrEntity.LrHead.Consignee = splrEntity.LrHead.Consignee;


                //}

                Dictionary<string, string> oRetValue = new Dictionary<string, string>();
                oRetValue.Add("DataEntity", JsonConvert.SerializeObject(ulrEntity));
                if (oApiOutput.Result == -1 && !string.IsNullOrEmpty(oApiOutput.ErrorMsg))
                {
                    oRetValue.Add("StatusMsg", oApiOutput.ErrorMsg);
                }

                oApiOutput.DataOutPackets = oRetValue;
                //oApiOutput.DataOutPackets.Add("DataEntity", JsonConvert.SerializeObject(ulrEntity));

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
