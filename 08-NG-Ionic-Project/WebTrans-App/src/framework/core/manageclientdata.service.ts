import { Injectable } from '@angular/core';
import { AppComponent } from '../../app/app.component';

@Injectable({
  providedIn: 'root'
})

/* Just wrap up global data and methods in AppComponent to avoid using it across pages */
export class ManageClientData {
  constructor() {}

  public isGlobalDataValueSet(sGlobalMainKey: string) {
    return AppComponent.isGlobalDataValueSet(sGlobalMainKey);
  }
  
  public getGlobalDataValue(sGlobalMainKey: string, sGlobalSubKey?: string): any {
    return AppComponent.getGlobalDataValue(sGlobalMainKey,sGlobalSubKey);
  }

  public setGlobalDataValue(sGlobalMainKey: string, oDataValue: any): void {
    AppComponent.setGlobalDataValue(sGlobalMainKey, oDataValue);
  }

  public getSessionData(): any {
    return AppComponent.getGlobalDataValue('SessionData'); 
  }

}
