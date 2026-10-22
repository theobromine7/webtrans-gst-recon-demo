import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';
// Ionic 9 removed IonicModule; pull in the standalone components the declared
// templates actually use (EmptyscreenComponent: grid/row/col/icon/label/text).
import { IonCol, IonGrid, IonIcon, IonLabel, IonRow, IonText } from '@ionic/angular';
import { EmptyscreenComponent } from './emptyscreen/emptyscreen.component';

export const components = [
    EmptyscreenComponent
];

@NgModule({
  declarations: [...components],
  imports: [
    CommonModule,
    IonCol,
    IonGrid,
    IonIcon,
    IonLabel,
    IonRow,
    IonText
  ],
  exports: [...components]
})
export class ComponentsModule { }
