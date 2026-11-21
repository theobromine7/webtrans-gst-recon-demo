import { Injectable } from '@angular/core';
import { AlertController, ToastController } from '@ionic/angular';

/*==============================================================================
  How an API reply is shown to the user.

  The API side of this contract is ApiResult.cs. A reply carries, inside
  DataOutPackets:

      MsgType    Success | Validation | Error
      StatusMsg  one sentence, written for the user
      Reference  errors only - the code that is also in the API log

  Success     the thing was done            -> toast, no interruption
  Validation  the user can fix it           -> plain alert, no alarm
  Error       we broke                      -> alert carrying the reference

  Endpoints that have not been converted yet send no MsgType. For those the
  type is inferred from Result, and the text is scrubbed of the plumbing the
  old code leaked - "RafaiOrm execSaveSql() Exception occured: SQL error in
  LHS Save Block : lgt_sp_post_voucher: ..." and the duplicated tail that
  String.Format(msg + " '{0}'", msg) produced. So a screen gains most of the
  benefit the moment it calls this, before its endpoint is touched.
==============================================================================*/

export type ApiMsgType = 'Success' | 'Validation' | 'Error';

export interface ApiMessage {
  type: ApiMsgType;
  /** What to show. Never contains a procedure name, a block name or a row id. */
  text: string;
  /** Support code, errors only; '' otherwise. */
  reference: string;
}

/* The plumbing the old pipeline wrapped around a SQL message. Kept in step
   with the equivalents in ApiResult.cs. */
const ORM_PREFIX = /^\s*RafaiOrm\s+\w+\(\)\s*Exception\s+occured\s*:\s*/i;
const SAVE_BLOCK_PREFIX = /^\s*SQL error in\b[^:]*:\s*/i;
const PROC_NAME_PREFIX = /^\s*(?:dbo\.)?(?:lgt|usp|sp|rwf)_\w+\s*:\s*/i;
const USER_MARKER = '[USER]';

const GENERIC_ERROR =
  'Something went wrong and the action was not completed. Please try again.';

@Injectable({ providedIn: 'root' })
export class ApiMessageService {

  constructor(private alerts: AlertController, private toasts: ToastController) { }

  /*------------------------------------------------------------------ read
    Turn a raw API reply into something presentable. Never throws: a reply
    that is missing, malformed or empty still yields a usable message.     */
  read(response: any, fallbackText: string = ''): ApiMessage {
    const packets = response?.DataOutPackets ?? {};
    const declared = String(packets.MsgType ?? '').trim();
    const reference = String(packets.Reference ?? '').trim();

    let text = String(packets.StatusMsg ?? '').trim();

    if (declared === 'Success' || declared === 'Validation' || declared === 'Error') {
      return { type: declared as ApiMsgType, text: text || fallbackText, reference };
    }

    /* Not converted yet - work it out and clean up after it. */
    if (!response) { return { type: 'Error', text: GENERIC_ERROR, reference: '' }; }

    const succeeded = Number(response.Result) === 1;
    text = this.scrub(text);

    if (succeeded) { return { type: 'Success', text: text || fallbackText || 'Done.', reference: '' }; }

    /* An unconverted failure cannot say whether the user can act on it. If
       what is left after scrubbing still reads like plumbing, do not show it. */
    return this.looksTechnical(text)
      ? { type: 'Error', text: GENERIC_ERROR, reference: '' }
      : { type: 'Validation', text: text || fallbackText || GENERIC_ERROR, reference: '' };
  }

  /*------------------------------------------------------------------ show
    Read the reply and present it. Returns what was shown, so the caller can
    branch on the type instead of re-reading Result.                       */
  async show(response: any, title: string, fallbackText: string = ''): Promise<ApiMessage> {
    const message = this.read(response, fallbackText);
    await this.present(message, title);
    return message;
  }

  /** Present a message the screen produced itself, in the same style. */
  async showText(type: ApiMsgType, text: string, title: string): Promise<void> {
    await this.present({ type, text, reference: '' }, title);
  }

  private async present(message: ApiMessage, title: string): Promise<void> {
    if (message.type === 'Success') {
      const toast = await this.toasts.create({
        message: message.text, duration: 2500, position: 'bottom', color: 'success',
      });
      await toast.present();
      return;
    }

    const body = message.type === 'Error' && message.reference &&
                 message.text.indexOf(message.reference) < 0
      ? `${message.text}<br><br>Reference: <strong>${message.reference}</strong>`
      : message.text;

    const alert = await this.alerts.create({
      header: title,
      subHeader: message.type === 'Error' ? 'Could not complete' : undefined,
      message: body,
      buttons: ['OK'],
    });
    await alert.present();
  }

  /** Strip the layers the old pipeline added. Same rules as ApiResult.cs. */
  private scrub(text: string): string {
    let out = String(text ?? '');

    const marker = out.toUpperCase().indexOf(USER_MARKER);
    if (marker >= 0) {
      out = out.substring(marker + USER_MARKER.length);
      /* The duplicated second copy carries its own marker; leaving it in place
         stops the two halves matching below, so the duplicate would survive. */
      out = out.split(USER_MARKER).join('');
    }

    /* "<message> '<message>'" -> "<message>". Done before the prefixes are
       stripped, so both copies still look alike and compare equal. */
    const quoted = out.indexOf(" '");
    if (quoted > 0) {
      const head = out.substring(0, quoted).trim();
      const tail = out.substring(quoted + 2).replace(/'+$/, '').trim();
      if ((tail && head.startsWith(tail)) || (head && tail.startsWith(head))) { out = head; }
    }

    out = out.replace(ORM_PREFIX, '').replace(SAVE_BLOCK_PREFIX, '').replace(PROC_NAME_PREFIX, '');

    return out.trim();
  }

  /** Would this still confuse the person reading it? */
  private looksTechnical(text: string): boolean {
    if (!text) { return true; }
    return /\btbl_\w+|\brow_id\b|\bException\b|\bSQL\b|\bLine \d+|\bprocedure\b|\bstack trace\b/i.test(text);
  }
}
