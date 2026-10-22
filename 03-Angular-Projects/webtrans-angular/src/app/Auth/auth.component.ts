import { Component, OnInit } from '@angular/core';
import { ActivatedRoute, ParamMap, Router } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';

let sGbComponentId = 'APP_SERVICES';   
let oGlobalData: any = {};
let oThis: any = {}
let sLegacySessionId: string = '';   
let lGotWebtransParms: boolean = false;

@Component({
  selector: 'app-root',
  templateUrl: './auth.component.html',
  styleUrls: ['./auth.component.css']
})

export class authComponent implements OnInit {
  lSessionDataLoaded: Promise<boolean>;

  constructor(
    private oRestApiService: RestApiService,
    private oRoute: ActivatedRoute,
    private router: Router,
    private oLocalStorageService: LocalStorageService        
  ) {}
   
  ngOnInit(): void {
    let sOldData: string = this.oLocalStorageService.getData("LegacySessionData");
    console.log('sOldData',sOldData)
    // if(sOldData){
    //   this.router.navigate(['/App']);
    //   this.lSessionDataLoaded = Promise.resolve(true);
    // }
	}
}
