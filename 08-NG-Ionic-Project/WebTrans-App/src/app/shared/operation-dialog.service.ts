import {Component,Inject,Injectable} from '@angular/core';
import {CommonModule} from '@angular/common';
import {MAT_DIALOG_DATA,MatDialog,MatDialogRef} from '@angular/material/dialog';

export interface OperationDialogButton {
 text:string;role?:string;handler?:(value?:any)=>any;icon?:string;
}
export interface OperationDialogOptions {
 header?:string;title?:string;message?:string;subHeader?:string;
 tone?:'info'|'success'|'warning'|'error'|'confirm';
 buttons?:(string|OperationDialogButton)[];confirm?:boolean;
}
export function operationDialogTone(options:OperationDialogOptions):string {
 if(options.tone)return options.tone;
 const title=(options.header||options.title||'').toLowerCase();
 if(/error|failed|invalid/.test(title))return 'error';
 if(/validation|duplicate|already|check|warning/.test(title))return 'warning';
 if(/confirm|discard|resume|delete|remove/.test(title)||options.confirm)return 'confirm';
 if(/success|saved|save status|update status|update successful/.test(title))return 'success';
 return 'info';
}

@Component({standalone:true,imports:[CommonModule],template:`
<section class="operation-dialog" [attr.data-tone]="tone" role="alertdialog" aria-modal="true" aria-labelledby="operation-dialog-title">
 <div class="operation-dialog__accent"></div>
 <header><div class="operation-dialog__symbol" aria-hidden="true">{{symbol}}</div>
  <button type="button" class="operation-dialog__close" [disabled]="working" (click)="cancel()" aria-label="Close dialog">×</button></header>
 <span class="operation-dialog__eyebrow">{{eyebrow}}</span>
 <h2 id="operation-dialog-title">{{data.header || data.title || 'Notice'}}</h2>
 <p *ngIf="data.subHeader" class="operation-dialog__subtitle">{{data.subHeader}}</p>
 <div class="operation-dialog__body">{{message}}</div>
 <p *ngIf="handlerError" class="operation-dialog__error" role="alert">{{handlerError}}</p>
 <footer><button *ngFor="let button of buttons" type="button" [disabled]="working" [class.secondary]="button.role==='cancel'" (click)="choose(button)">{{button.text}}</button></footer>
</section>`,styleUrls:['./operation-dialog.scss']})
export class OperationMessageComponent {
 working=false;handlerError='';
 readonly tone:string;readonly buttons:OperationDialogButton[];readonly message:string;
 get symbol(){return ({success:'✓',warning:'!',error:'×',confirm:'?',info:'i'} as any)[this.tone];}
 get eyebrow(){return ({success:'Completed',warning:'Please review',error:'Action required',confirm:'Confirm action',info:'Information'} as any)[this.tone];}
 constructor(@Inject(MAT_DIALOG_DATA)public data:OperationDialogOptions,private ref:MatDialogRef<OperationMessageComponent>){
  this.tone=operationDialogTone(data);
  this.message=String(data.message||'').replace(/<br\s*\/?\s*>/gi,'\n').replace(/<[^>]+>/g,'');
  this.buttons=(data.buttons||(data.confirm?[{text:'Cancel',role:'cancel'},{text:'Confirm'}]:['OK']))
   .map(button=>typeof button==='string'?{text:button}:button);
 }
 async choose(button:OperationDialogButton){
  if(this.working)return;this.working=true;this.handlerError='';
  try{const result=await button.handler?.();if(result!==false)this.ref.close({role:button.role||'confirm',data:result,text:button.text});}
  catch(error:any){this.handlerError=error?.message||'Unable to complete this action. Please try again.';}
  finally{this.working=false;}
 }
 cancel(){if(this.working)return;const button=this.buttons.find(b=>b.role==='cancel');if(button)void this.choose(button);else this.ref.close({role:'cancel'});}
}

/** Preserves the existing create/present/dismiss contract while using one custom modal. */
@Injectable({providedIn:'root'})
export class OperationDialogService {
 constructor(private dialog:MatDialog){}
 open(options:OperationDialogOptions){return this.dialog.open(OperationMessageComponent,{data:options,width:'480px',maxWidth:'calc(100vw - 28px)',maxHeight:'90vh',panelClass:'operation-message-overlay',disableClose:true,autoFocus:'first-tabbable',restoreFocus:true});}
 async create(options:OperationDialogOptions):Promise<any>{
  let ref:MatDialogRef<OperationMessageComponent>|undefined;
  let resolve!:(result:any)=>void;const dismissed=new Promise<any>(done=>resolve=done);
  return {
   present:async()=>{if(ref)return;ref=this.open(options);ref.afterClosed().subscribe(result=>resolve(result||{role:'cancel'}));},
   dismiss:async(data?:any,role?:string)=>{ref?.close({data,role});return true;},
   onDidDismiss:()=>dismissed,onWillDismiss:()=>dismissed
  };
 }
 async confirm(title:string,message:string):Promise<boolean>{return new Promise(resolve=>this.open({header:title,message,tone:'confirm',buttons:[{text:'Cancel',role:'cancel'},'Confirm']}).afterClosed().subscribe(result=>resolve(result?.role==='confirm')));}
}
