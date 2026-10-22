import { Component, Input, OnInit } from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';

@Component({
  selector: 'app-error',
  templateUrl: './error.component.html',
  styleUrls: ['./error.component.css']
})
export class ErrorComponent implements OnInit {
  @Input() componentName: string | null = null;
  errorType: string | null = null;
  homeQueryParams: any = {};

  constructor(
    private route: ActivatedRoute,
    private oLocalStorageService: LocalStorageService
  ) {}

  ngOnInit(): void {
    this.route.queryParams.subscribe(params => {
      this.errorType = params['error'] || null;
      this.componentName = this.componentName || params['component'] || null;
      const session: any = this.oLocalStorageService.getSessionData();
      const sLegacySessionId = params['LegacySessionId'] || session?.LegacySessionId || this.oLocalStorageService.getData('LegacySessionId') || '';
      this.homeQueryParams = sLegacySessionId ? { LegacySessionId: sLegacySessionId } : {};
    });
  }
}
