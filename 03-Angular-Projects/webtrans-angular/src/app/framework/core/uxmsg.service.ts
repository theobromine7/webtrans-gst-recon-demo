import { Injectable } from '@angular/core';
import { MsgType } from 'src/app/framework/core/core-models';

@Injectable({
  providedIn: 'root'
})

export class UxMsgService {
  
	constructor() { }

	public showUxMessage(oMsgType: MsgType, sMsgText: string, oComponentRef: any) {
		oComponentRef.sUxMsg = sMsgText;

		if (oMsgType === MsgType.Error) {
			$('p.msg-panel i').removeClass("fa-info-circle");
			$('p.msg-panel i').removeClass("fa-exclamation-circle");

			$('p.msg-panel i').addClass("fa fa-times-circle");
			$('p.msg-panel i').css('color','#cc3300');
			$('p.msg-panel').css('color', '#cc3300');

		} else if (oMsgType === MsgType.Info) {
			$('p.msg-panel i').removeClass("fa-times-circle");
			$('p.msg-panel i').removeClass("fa-exclamation-circle");

			$('p.msg-panel i').addClass("fa fa-info-circle");
			$('p.msg-panel i').css('color','#4d4d4d');
			$('p.msg-panel').css('color', '#4d4d4d');
			
		} else if (oMsgType === MsgType.Warning) {
			$('p.msg-panel i').removeClass("fa-times-circle");
			$('p.msg-panel i').removeClass("fa-info-circle");

			$('p.msg-panel i').addClass("fa fa-exclamation-circle");
			$('p.msg-panel i').css('color','#0059b3');
			$('p.msg-panel').css('color', '#0059b3');
		}
	}
}