import {Component,Input} from '@angular/core';
import {CommonModule} from '@angular/common';
import {PackageScanController} from './package-scan-controller';
import {rowCn,rowQuantity,remainingQty,scanCount,itemPackageView} from './package-scan';

/** Embedded in the existing CN card (or its table cells), never a separate detail list. */
@Component({selector:'app-package-quantity',standalone:true,imports:[CommonModule],template:`
 <div class="package-quantity" [class.compact]="compact" aria-label="Package quantities">
  <span *ngIf="!compact" class="quantity-total"><small>Total QTY</small><strong>{{total>0 ? total : '—'}}</strong></span>
  <button type="button" class="quantity-scanned" (click)="scan.info(scanRow)" aria-label="Show scanned packages"><small>Scanned QTY</small><strong>{{scanned}}</strong><span>View packages ↗</span></button>
  <button type="button" class="quantity-partial" (click)="scan.info(scanRow,true)" aria-label="Show remaining packages"><small>Partial QTY</small><strong>{{total>0 ? partial : '—'}}</strong><span>View packages ↗</span></button>
 </div>`,styles:[`
:host{display:block}.package-quantity{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:8px;margin:12px 0 0;padding:12px 0 0;border-top:1px solid var(--app-border)}.package-quantity.compact{grid-template-columns:repeat(2,minmax(0,1fr));margin:0;padding:0;border:0}.package-quantity>span,.package-quantity>button{display:flex;flex-direction:column;align-items:flex-start;gap:4px;min-width:0;min-height:76px;padding:10px 12px;border:1px solid var(--app-border);border-radius:12px;background:var(--app-muted-bg);color:var(--ion-text-color);text-align:left;font:inherit}.package-quantity button{cursor:pointer}.package-quantity small{font-size:10px;font-weight:700}.package-quantity strong{font-size:20px;font-weight:750}.package-quantity button>span{font-size:9px;opacity:.85}.package-quantity .quantity-scanned{color:var(--ion-color-primary);background:color-mix(in srgb,var(--ion-color-primary) 7%,var(--app-surface))}.package-quantity .quantity-partial{color:var(--ion-color-danger);background:color-mix(in srgb,var(--ion-color-danger) 6%,var(--app-surface))}.package-quantity button:focus-visible{outline:2px solid var(--ion-color-primary);outline-offset:2px}@media(max-width:420px){.package-quantity{gap:5px}.package-quantity>span,.package-quantity>button{padding:9px 8px}.package-quantity strong{font-size:18px}}
`]})
export class PackageQuantityComponent {
 @Input({required:true})scan!:PackageScanController;
 @Input({required:true})row:any;
 @Input()cnScope=false;
 @Input()itemScope=false;
 @Input()compact=false;
 get scanRow(){
  if(this.itemScope)return itemPackageView(this.row,this.scan.rows.find((r:any)=>r._scanItems?.includes(this.row)));
  return this.cnScope?this.scan.rows.find((r:any)=>rowCn(r).toLowerCase()===rowCn(this.row).toLowerCase())||this.row:this.row;
 }
 get total(){return rowQuantity(this.scanRow);}
 get scanned(){return scanCount(this.scanRow);}
 get partial(){return remainingQty(this.scanRow);}
}
