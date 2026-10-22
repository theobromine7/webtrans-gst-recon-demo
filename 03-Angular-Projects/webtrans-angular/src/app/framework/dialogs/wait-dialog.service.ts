import { Injectable } from '@angular/core';
import { MatDialog, MatDialogRef, MatDialogConfig, MAT_DIALOG_DATA } from '@angular/material/dialog';
import { ModalDialogComponent } from './modal-dialog.component';
import { DialogModes } from './combo-dialog-model';

const sWaitMsgTmpl: string = 'Please wait ... while loading data from server ...';

let oThis: any = null;

@Injectable({
  providedIn: 'root'
})

export class WaitDialogService {
  constructor(
    private oMatDialog: MatDialog
  ) {}    

  public openWaitDialog(sUserWaitMsg?: string): any {
    let sWaitMsg: string = (sUserWaitMsg) ? sUserWaitMsg : sWaitMsgTmpl; 
    let oOptions: any = {
      DlgMode: DialogModes.WaitDialog,
      DlgData: {
        id: 'waitDlg',
        message: sWaitMsg,
        title: '',
        dialogActions: []
      }
    };

    return this.oMatDialog.open(ModalDialogComponent, { data: oOptions});
  }

  public closeModalDialog(oDialogRef: any): void {
    oDialogRef.close();
  }
}