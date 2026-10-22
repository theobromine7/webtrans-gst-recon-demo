import {Component,Inject} from '@angular/core';
import {CommonModule} from '@angular/common';
import {MAT_DIALOG_DATA,MatDialogRef} from '@angular/material/dialog';
import {parsePackageHistory} from './package-scan';

@Component({standalone:true,imports:[CommonModule],template:`
<section class="operation-dialog" data-tone="warning" role="dialog" aria-modal="true" aria-labelledby="history-title">
 <div class="operation-dialog__accent"></div>
 <header><div class="operation-dialog__symbol" aria-hidden="true">!</div><button type="button" class="operation-dialog__close" (click)="cancel()" aria-label="Close dialog">×</button></header>
 <span class="operation-dialog__eyebrow">Restore package history</span>
 <h2 id="history-title">{{data.cn}}</h2>
 <div class="operation-dialog__body">Saved scanned QTY: {{data.count}} / {{data.total}}.
 This device does not know every saved package number. Enter the packages already scanned, using your stickers or scan record. The saved quantity will stay the same.</div>
 <label for="saved-package-numbers">Previously scanned package numbers</label>
 <input id="saved-package-numbers" autocomplete="off" placeholder="For example: 1, 3" [value]="numbers" (input)="numbers=$any($event.target).value" (keydown.enter)="confirm()" aria-describedby="history-help" />
 <p id="history-help" class="operation-dialog__subtitle">Enter exactly {{data.count}} number(s), separated by commas. Do not include the package you are scanning now.</p>
 <p *ngIf="error" class="operation-dialog__error" role="alert">{{error}}</p>
 <footer><button type="button" class="secondary" (click)="cancel()">Cancel</button><button type="button" (click)="confirm()">Confirm history</button></footer>
</section>`,styleUrls:['../../app/shared/operation-dialog.scss'],styles:[`
 label{display:block;margin:20px 0 8px;font-weight:600;color:var(--ion-text-color,#17253b)}
 input{box-sizing:border-box;width:100%;padding:13px 14px;border:1px solid var(--ion-color-step-250,#ccd5e3);border-radius:12px;background:var(--ion-background-color,#fff);color:var(--ion-text-color,#17253b);font:inherit}
 input:focus{outline:2px solid var(--ion-color-primary,#2463eb);outline-offset:2px}
`]})
export class PackageHistoryDialogComponent {
 numbers:string;error='';
 constructor(@Inject(MAT_DIALOG_DATA)public data:{cn:string;count:number;total:number;known:number[]},private ref:MatDialogRef<PackageHistoryDialogComponent>){this.numbers=(data.known||[]).join(', ');}
 confirm(){try{this.ref.close({packages:parsePackageHistory(this.numbers,this.data.count,this.data.total,this.data.known)});}catch(error:any){this.error=error.message;}}
 cancel(){this.ref.close();}
}
