using System;
using System.Collections.Generic;
using System.Text.RegularExpressions;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;

namespace LogisticsCoreApi.DomainDesign
{
    /*==========================================================================
      One way to answer the client.

      THE PROBLEM THIS SOLVES
      -----------------------
      Every screen used to build its own reply, and most catch blocks did this:

          oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));

      which prints the message twice, and prints it raw - so the user was shown
      "RafaiOrm execSaveSql() Exception occured: SQL error in LHS Save Block :
      lgt_sp_post_voucher: line 2 points at ledger 268435491 ...".  A block name,
      a procedure name and a row id are meaningless to the person at the screen,
      and nothing in the reply said whether this was their mistake or ours.

      THE CONTRACT
      ------------
      Result   1  the thing was done
              -1  it was not done

      Result stays BINARY on purpose.  The web client tests "Result < 0" in 169
      places across 120 files and "Result > 0" in 70 more; a third value of 0
      would be read as success by the first group and as neither by the second,
      so a validation would be announced as a successful save.  The three-way
      distinction rides in MsgType instead, which old screens simply ignore.

      DataOutPackets carries the rest, because ApiOutputWrap lives in
      RafaiWFCore.dll and cannot gain fields here:

          MsgType    Success | Validation | Error
          StatusMsg  ONE sentence, written for the user.  Never a procedure
                     name, a block name, a row id or the word "Exception".
          Reference  errors only - the code that also went to the API log, so
                     support can find the detail from what the user read out.

      ErrorMsg repeats StatusMsg, because the unconverted web screens display
      ErrorMsg directly.  It never carries exception text; that goes to the log
      under the same Reference.

      HOW A VALIDATION GETS OUT OF SQL
      --------------------------------
      The ORM's save-block template catches everything and rethrows it as
      50001 with the original text, so the error NUMBER cannot tell a business
      rule from a deadlock by the time it arrives here.  A procedure therefore
      marks a message meant for the user by starting it with [USER]:

          THROW 51012, '[USER]Charge head DOOR DEL points at an expense ledger
                        that does not exist; set it in Master > Charge Head.', 1;

      Marked  -> Validation, the sentence is shown as written (marker stripped).
      Unmarked -> Error, the user gets a reference and the detail goes to the log.

      That default is deliberate: an unconverted procedure leaks nothing.
    ==========================================================================*/

    public enum UserMsgType { Success, Validation, Error }

    public static class ApiResult
    {
        public const string MSG_TYPE_KEY = "MsgType";
        public const string STATUS_MSG_KEY = "StatusMsg";
        public const string REFERENCE_KEY = "Reference";

        /* What a procedure puts in front of a message meant for the end user. */
        public const string USER_MSG_MARKER = "[USER]";

        private const string GENERIC_ERROR =
            "Something went wrong and the action was not completed. Nothing was saved. " +
            "Please try again, and quote reference {0} if it keeps happening.";

        /* The plumbing that wraps itself around a SQL message on the way up. */
        private static readonly Regex OrmPrefix =
            new Regex(@"^\s*RafaiOrm\s+\w+\(\)\s*Exception\s+occured\s*:\s*", RegexOptions.IgnoreCase);
        private static readonly Regex SaveBlockPrefix =
            new Regex(@"^\s*SQL error in\b[^:]*:\s*", RegexOptions.IgnoreCase);
        private static readonly Regex ProcNamePrefix =
            new Regex(@"^\s*(?:dbo\.)?(?:lgt|usp|sp|rwf)_\w+\s*:\s*", RegexOptions.IgnoreCase);

        /*---------------------------------------------------------------- Ok
          The overload without a message keeps the StatusMsg the caller has
          already put in the bag - most save paths build it from the document
          number as they go.                                                 */
        public static ApiOutputWrap Ok(Dictionary<string, string> oData)
        {
            oData = oData ?? new Dictionary<string, string>();
            return Ok(oData, oData.ContainsKey(STATUS_MSG_KEY) ? oData[STATUS_MSG_KEY] : "Done.");
        }

        public static ApiOutputWrap Ok(Dictionary<string, string> oData, string sUserMsg)
        {
            oData = oData ?? new Dictionary<string, string>();
            setMsg(oData, UserMsgType.Success, sUserMsg);
            return new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oData };
        }

        /*----------------------------------------------------------- Invalid
          The user's input or the data they picked is not acceptable.  The
          message is written here, by us, in their language.                 */
        public static ApiOutputWrap Invalid(string sUserMsg, Dictionary<string, string>? oData = null)
        {
            oData = oData ?? new Dictionary<string, string>();
            setMsg(oData, UserMsgType.Validation, sUserMsg);

            /* -1, not 0: see the note on Result above.  ErrorMsg gets the same
               sentence because the web screens display ErrorMsg directly, and
               they have not been converted yet. */
            return new ApiOutputWrap() { Result = -1, ErrorMsg = sUserMsg, DataOutPackets = oData };
        }

        /*------------------------------------------------------------ Failed
          Something threw.  Decide whether it was a business rule speaking
          through SQL, or a genuine fault.                                   */
        public static ApiOutputWrap Failed(Exception oException, string sContext,
                                           Dictionary<string, string>? oData = null)
        {
            oData = oData ?? new Dictionary<string, string>();

            string sUserText = extractUserMessage(oException);

            if (!String.IsNullOrEmpty(sUserText))
            {
                /* A rule the user can act on.  Log it as information - it is not a
                   fault, and treating it as one buries the real faults.          */
                ApiLogService.writeApiLog(LogType.Debug, sContext + " validation", sUserText);
                return Invalid(sUserText, oData);
            }

            string sReference = newReference();
            ApiLogService.writeApiLog(LogType.Debug, sContext + " error " + sReference, oException.Message);
            ApiLogService.writeExceptionApiLog(sContext + " " + sReference, oException);

            string sUserFacing = String.Format(GENERIC_ERROR, sReference);

            oData[REFERENCE_KEY] = sReference;
            setMsg(oData, UserMsgType.Error, sUserFacing);

            /* ErrorMsg carries the same sentence, NOT the exception: the web
               screens show ErrorMsg to the user as it is.  The exception text
               went to the log above, under the same reference. */
            return new ApiOutputWrap() { Result = -1, ErrorMsg = sUserFacing, DataOutPackets = oData };
        }

        /*-------------------------------------------------------------------
          Is there a message in here that was written for the user?  Walks the
          inner exceptions too: the ORM rethrows, so the SqlException is often
          not the outermost one.
        -------------------------------------------------------------------*/
        private static string extractUserMessage(Exception oException)
        {
            for (Exception? oWalk = oException; oWalk != null; oWalk = oWalk.InnerException)
            {
                int nMarker = oWalk.Message.IndexOf(USER_MSG_MARKER, StringComparison.OrdinalIgnoreCase);
                if (nMarker < 0) continue;

                string sText = oWalk.Message.Substring(nMarker + USER_MSG_MARKER.Length);

                /* A marked message can still arrive with the plumbing wrapped
                   around it, and the 196 duplicated catch blocks appended a
                   second copy in quotes - cut both off.  The second copy
                   carries its own marker, so drop every remaining one first:
                   otherwise the two halves no longer match and the duplicate
                   survives.                                                  */
                sText = sText.Replace(USER_MSG_MARKER, "", StringComparison.OrdinalIgnoreCase);
                sText = stripDuplicateTail(sText);
                sText = sText.Trim().Trim('\'', '"').Trim();

                return sText;
            }
            return "";
        }

        /*  "<message> '<message>'" -> "<message>".  The duplication came from
            String.Format(sErrorMsg + " '{0}'", oException.Message) and may still
            arrive from callers that have not been converted yet.             */
        private static string stripDuplicateTail(string sText)
        {
            int nQuote = sText.IndexOf(" '", StringComparison.Ordinal);
            if (nQuote <= 0) return sText;

            string sHead = sText.Substring(0, nQuote).Trim();
            string sTail = sText.Substring(nQuote + 2).TrimEnd('\'').Trim();

            return (sTail.Length > 0 && sHead.StartsWith(sTail, StringComparison.Ordinal)) ||
                   (sHead.Length > 0 && sTail.StartsWith(sHead, StringComparison.Ordinal))
                   ? sHead : sText;
        }

        /*  Left in place for procedures not yet carrying [USER]: it turns the
            raw text into something readable for the LOG, not for the user.   */
        public static string cleanTechnicalText(string sMessage)
        {
            /* Collapse the duplicate BEFORE stripping prefixes: both copies still
               carry the same plumbing at that point, so they match.  Strip first
               and only the head is cleaned, leaving the whole second copy behind. */
            string sText = stripDuplicateTail(sMessage ?? "");
            sText = OrmPrefix.Replace(sText, "");
            sText = SaveBlockPrefix.Replace(sText, "");
            sText = ProcNamePrefix.Replace(sText, "");
            return sText.Trim();
        }

        private static void setMsg(Dictionary<string, string> oData, UserMsgType oType, string sText)
        {
            oData[MSG_TYPE_KEY] = oType.ToString();
            oData[STATUS_MSG_KEY] = sText;
        }

        /*  Short, unambiguous when read aloud over the phone: no O/0, no I/1. */
        private static string newReference()
        {
            const string sAlphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
            char[] aCode = new char[6];
            Random oRandom = new Random(Guid.NewGuid().GetHashCode());

            for (int nAt = 0; nAt < aCode.Length; nAt++) aCode[nAt] = sAlphabet[oRandom.Next(sAlphabet.Length)];

            return new string(aCode);
        }
    }
}
