import { Injectable } from '@angular/core';
import { MsgType } from 'src/app/framework/core/core-models';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';

/*==============================================================================
  How an API reply is shown to the user - web side.

  The API side of this contract is ApiResult.cs; the phone side is the service
  of the same name in the Ionic app. A reply carries, inside DataOutPackets:

      MsgType    Success | Validation | Error
      StatusMsg  one sentence, written for the user
      Reference  errors only - the code that is also in the API log

  WHAT THIS CHANGES HERE
  ----------------------
  The screens call showUxMessage(MsgType.Error, oApiResponse.ErrorMsg, this)
  for every kind of failure, so a thing the user typed wrong looks exactly like
  the server falling over. Routing replies through here splits them:

      Success     -> Info     (the quiet grey line)
      Validation  -> Warning  (the user can fix it; no alarm)
      Error       -> Error    (red, and it carries the reference code)

  Replies from endpoints that are not converted yet carry no MsgType. For those
  the type is inferred from Result and the text is scrubbed of the plumbing the
  old pipeline leaked - "RafaiOrm execSaveSql() Exception occured: SQL error in
  LHS Save Block : lgt_sp_post_voucher: ..." and the duplicated tail that
  String.Format(msg + " '{0}'", msg) produced. So a screen gains most of the
  benefit the moment it calls this, before its endpoint is touched.

  Result stays binary - 1 done, -1 not done - because 169 places in this app
  test "Result < 0" and 70 test "Result > 0". MsgType carries the third state.
==============================================================================*/

export type ApiMsgType = 'Success' | 'Validation' | 'Error';

export interface ApiMessage {
  type: ApiMsgType;
  /** What to show. Never contains a procedure name, a block name or a row id. */
  text: string;
  /** Support code, errors only; '' otherwise. */
  reference: string;
}

/* Kept in step with the equivalents in ApiResult.cs. */
const ORM_PREFIX = /^\s*RafaiOrm\s+\w+\(\)\s*Exception\s+occured\s*:\s*/i;
const SAVE_BLOCK_PREFIX = /^\s*SQL error in\b[^:]*:\s*/i;
const PROC_NAME_PREFIX = /^\s*(?:dbo\.)?(?:lgt|usp|sp|rwf)_\w+\s*:\s*/i;
const USER_MARKER = '[USER]';

const GENERIC_ERROR =
  'Something went wrong and the action was not completed. Please try again.';

@Injectable({ providedIn: 'root' })
export class ApiMessageService {

  constructor(private oUxMsgService: UxMsgService) { }

  /*------------------------------------------------------------------ read
    Turn a raw API reply into something presentable. Never throws: a reply
    that is missing, malformed or empty still yields a usable message.     */
  public read(oApiResponse: any, sFallbackText: string = ''): ApiMessage {
    const oPackets: any = oApiResponse?.DataOutPackets ?? {};
    const sDeclared: string = String(oPackets.MsgType ?? '').trim();
    const sReference: string = String(oPackets.Reference ?? '').trim();

    let sText: string = String(oPackets.StatusMsg ?? '').trim();

    if (sDeclared === 'Success' || sDeclared === 'Validation' || sDeclared === 'Error') {
      return { type: sDeclared as ApiMsgType, text: sText || sFallbackText, reference: sReference };
    }

    /* Not converted yet - work it out, and clean up after it. */
    if (!oApiResponse) { return { type: 'Error', text: GENERIC_ERROR, reference: '' }; }

    /* An unconverted endpoint often puts its text in ErrorMsg, not StatusMsg. */
    if (!sText) { sText = String(oApiResponse.ErrorMsg ?? '').trim(); }

    const lSucceeded: boolean = Number(oApiResponse.Result) > 0;
    sText = this.scrub(sText);

    if (lSucceeded) { return { type: 'Success', text: sText || sFallbackText || 'Done.', reference: '' }; }

    /* An unconverted failure cannot say whether the user can act on it. If
       what is left after scrubbing still reads like plumbing, do not show it. */
    return this.looksTechnical(sText)
      ? { type: 'Error', text: GENERIC_ERROR, reference: '' }
      : { type: 'Validation', text: sText || sFallbackText || GENERIC_ERROR, reference: '' };
  }

  /*------------------------------------------------------------------ show
    Read the reply and put it on the screen's message panel. Returns what was
    shown, so the caller can branch on the type instead of re-reading Result. */
  public show(oApiResponse: any, oComponentRef: any, sFallbackText: string = ''): ApiMessage {
    const oMessage: ApiMessage = this.read(oApiResponse, sFallbackText);
    this.present(oMessage, oComponentRef);
    return oMessage;
  }

  /** Present a message the screen produced itself, in the same style. */
  public showText(oType: ApiMsgType, sText: string, oComponentRef: any): void {
    this.present({ type: oType, text: sText, reference: '' }, oComponentRef);
  }

  public present(oMessage: ApiMessage, oComponentRef: any): void {
    const sText: string = oMessage.type === 'Error' && oMessage.reference &&
                          oMessage.text.indexOf(oMessage.reference) < 0
      ? `${oMessage.text} (reference ${oMessage.reference})`
      : oMessage.text;

    this.oUxMsgService.showUxMessage(this.toUxType(oMessage.type), sText, oComponentRef);
  }

  /** Success is not an error, and neither is a thing the user can correct. */
  private toUxType(oType: ApiMsgType): MsgType {
    if (oType === 'Success') { return MsgType.Info; }
    if (oType === 'Validation') { return MsgType.Warning; }
    return MsgType.Error;
  }

  /** Strip the layers the old pipeline added. Same rules as ApiResult.cs. */
  private scrub(sMessage: string): string {
    let sOut: string = String(sMessage ?? '');

    const nMarker: number = sOut.toUpperCase().indexOf(USER_MARKER);
    if (nMarker >= 0) {
      sOut = sOut.substring(nMarker + USER_MARKER.length);
      /* The duplicated second copy carries its own marker; leaving it in place
         stops the two halves matching below, so the duplicate would survive. */
      sOut = sOut.split(USER_MARKER).join('');
    }

    /* "<message> '<message>'" -> "<message>". Done before the prefixes are
       stripped, so both copies still look alike and compare equal. */
    const nQuoted: number = sOut.indexOf(" '");
    if (nQuoted > 0) {
      const sHead: string = sOut.substring(0, nQuoted).trim();
      const sTail: string = sOut.substring(nQuoted + 2).replace(/'+$/, '').trim();
      if ((sTail && sHead.startsWith(sTail)) || (sHead && sTail.startsWith(sHead))) { sOut = sHead; }
    }

    sOut = sOut.replace(ORM_PREFIX, '').replace(SAVE_BLOCK_PREFIX, '').replace(PROC_NAME_PREFIX, '');

    return sOut.trim();
  }

  /** Would this still confuse the person reading it? */
  private looksTechnical(sText: string): boolean {
    if (!sText) { return true; }
    return /\btbl_\w+|\brow_id\b|\bException\b|\bSQL\b|\bLine \d+|\bprocedure\b|\bstack trace\b/i.test(sText);
  }
}
