import {App} from '@capacitor/app';
import {Capacitor} from '@capacitor/core';
import {AfterViewInit,Component,ElementRef,Inject,OnDestroy,ViewChild} from '@angular/core';
import {CommonModule} from '@angular/common';
import {MAT_DIALOG_DATA,MatDialogRef} from '@angular/material/dialog';
import {NativeSettings,AndroidSettings,IOSSettings} from 'capacitor-native-settings';
import {ScanFeedbackService} from './scan-feedback.service';
export interface HandheldScanData {
 scan:(barcode:string)=>Promise<{ok:boolean;message:string;counted?:boolean}>;
 packages:()=>string[];
}
@Component({selector:'fm-handheld-scanner',standalone:true,imports:[CommonModule],template:`
 <section class="fm-handheld">
 <header><h2>Handheld scanner</h2><button type="button" (click)="close()" aria-label="Close handheld scanner">×</button></header>
 <p>Pair your Bluetooth scanner in keyboard (HID) mode and set its suffix to Enter or Tab. Keep the barcode field selected.</p>
 <button type="button" (click)="pair()">Bluetooth settings</button>
 <label for="handheld-barcode">LR package barcode</label>
 <input #barcode id="handheld-barcode" inputmode="none" autocomplete="off" placeholder="Scan a package sticker" (keydown)="key($event)" (input)="capture()" (paste)="paste($event)">
 <button type="button" (click)="readInput()">Process QR / barcode</button><p role="status" aria-live="polite">{{message}}</p><p *ngIf="feedback.voiceError" role="alert">{{feedback.voiceError}}</p><div *ngIf="errorMessage" class="scan-error-modal" role="alertdialog" aria-modal="true" aria-label="Scan validation" (keydown)="modalKey($event)"><section><h2>Scan validation</h2><p>{{errorMessage}}</p><button #scanAck type="button" (click)="errorMessage = ''; focus()">OK — Continue scanning</button></section></div>
 <p *ngIf="pending.size">Checking {{pending.size}} barcode(s)… You can keep scanning.</p>
 <ul><li *ngFor="let row of data.packages()">{{row}}</li></ul>
 <button type="button" (click)="focus()">Focus scanner input</button>
 <button type="button" (click)="close()">Done scanning</button>
 </section>`,styles:[`
 :host{display:block;color:var(--ion-text-color,#172b3a);background:var(--ion-background-color,#fff)}
 .fm-handheld{padding:20px}header{display:flex;align-items:center;justify-content:space-between}h2{font-size:20px;margin:0}p{line-height:1.5}label{display:block;margin:16px 0 6px}input{width:100%;padding:12px;border:1px solid var(--fm-border,#91a7b7);border-radius:8px;color:inherit;background:transparent}button{padding:10px 14px;margin:4px;border-radius:8px;background:var(--ion-color-primary,#168ac0);color:var(--ion-color-primary-contrast,#fff)}ul{max-height:32vh;overflow:auto;padding-left:20px}li{padding:6px 0;overflow-wrap:anywhere}.scan-error-modal{position:absolute;inset:0;z-index:5;display:grid;place-items:center;padding:20px;background:rgba(0,0,0,.55)}.scan-error-modal section{width:100%;max-width:420px;padding:20px;background:var(--app-surface,#fff);border-radius:18px;box-shadow:0 12px 40px #0004}
 `]})
export class HandheldScannerComponent implements AfterViewInit,OnDestroy {
 @ViewChild('scanAck') ack?:ElementRef<HTMLButtonElement>;
 @ViewChild('barcode') input!:ElementRef<HTMLInputElement>;
 errorMessage='';private inputTimer?:ReturnType<typeof setTimeout>;
 pending=new Set<string>();message='Ready to scan.';private active=true;private appState:any;private visibility=()=>{if(document.hidden)this.close();};
 private refocus=()=>this.focus();
 constructor(@Inject(MAT_DIALOG_DATA) public data:HandheldScanData,private ref:MatDialogRef<HandheldScannerComponent>,public feedback:ScanFeedbackService){}
 ngAfterViewInit(){document.addEventListener('visibilitychange',this.visibility);void App.addListener('appStateChange',state=>{if(!state.isActive)this.close();}).then(listener=>{if(this.active)this.appState=listener;else void listener.remove();}).catch(()=>{});this.feedback.prepare();this.focus();window.addEventListener('focus',this.refocus);}
 focus(){if(this.active)this.input?.nativeElement.focus();}
 showError(message:string){this.errorMessage=message;setTimeout(()=>this.ack?.nativeElement.focus(),0);}
 modalKey(event:KeyboardEvent){if(event.key==='Tab'){event.preventDefault();this.ack?.nativeElement.focus();}}
 capture(){clearTimeout(this.inputTimer);this.inputTimer=setTimeout(()=>{const value=this.input.nativeElement.value.trim();if(/(?:\s+|-)[0-9]+\/[0-9]+#?$/.test(value))this.readInput();},350);}
 readInput(){clearTimeout(this.inputTimer);const value=this.input.nativeElement.value;this.input.nativeElement.value='';void this.submit(value);this.focus();}
 key(event:KeyboardEvent){if(event.key==='Enter'||event.key==='Tab'){event.preventDefault();this.readInput();}}
 paste(event:ClipboardEvent){const value=event.clipboardData?.getData('text');if(value){event.preventDefault();for(const line of value.split(/\r?\n/))void this.submit(line);}}
 async submit(value:string){const barcode=value.trim();if(!barcode||this.errorMessage)return;if(this.pending.has(barcode)){this.message='This package is already being checked.';this.feedback.error();return;}this.pending.add(barcode);
  try{const result=await this.data.scan(barcode);if(this.active){this.message=result.message;if(result.ok){if(result.counted!==false)this.feedback.success();}else {this.feedback.error(result.message);this.showError(result.message);}}}
  catch{if(this.active){this.message='Unable to process this scan. Check pending scans before saving.';this.feedback.error();this.showError(this.message);}}
  finally{this.pending.delete(barcode);}
 }
 async pair(){try{if(Capacitor.getPlatform()!=='android')throw new Error('Unsupported settings shortcut');await NativeSettings.openAndroid({option:AndroidSettings.Bluetooth});}catch{this.message='Open your device Bluetooth settings and pair the scanner in keyboard mode.';}this.focus();}
 close(){this.ref.close();}
 ngOnDestroy(){clearTimeout(this.inputTimer);document.removeEventListener('visibilitychange',this.visibility);void this.appState?.remove();this.active=false;window.removeEventListener('focus',this.refocus);this.feedback.stop();}
}


