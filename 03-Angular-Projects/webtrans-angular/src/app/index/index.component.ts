import { Component, OnInit } from '@angular/core';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { Router } from '@angular/router';
@Component({
  selector: 'app-index',
  templateUrl: './index.component.html',
  styleUrls: ['./index.component.css']
})
export class IndexComponent implements OnInit {
  LegacySessionId:string;
  constructor(private oRestApiService: RestApiService,
    private oRoute: ActivatedRoute,
    private oLocalStorageService: LocalStorageService ,
    private oRouter: Router, ) { }

  ngOnInit(): void {
    // Retrieve current query parameters
    this.oRoute.queryParamMap.subscribe((params) => {
      this.LegacySessionId = params.get('LegacySessionId');
      
    });
  }

  Navigate(sRoutePath:string): void {
    // Pass current query parameters when navigating
    this.oRouter.navigate([sRoutePath], { queryParams:
      { LegacySessionId: this.LegacySessionId },
      queryParamsHandling :null}
    );
  }
}
