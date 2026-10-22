import { Component, OnInit } from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { DomainGuard } from '../../framework/guards/Domain/domain.guard';

@Component({
  selector: 'app-home',
  templateUrl: './home.component.html',
  styleUrls: ['./home.component.css']
})
export class HomeComponent implements OnInit {
  showUnauthorizedError = false;
  unauthorizedComponentName: string | null = null;

  constructor(private route: ActivatedRoute,
    private DomainGuard: DomainGuard) { }

  ngOnInit(): void {
    this.route.queryParams.subscribe(params => {
      this.showUnauthorizedError = params['error'] === 'unauthorized';
      this.unauthorizedComponentName = params['component'] || null;
    });
  }

  get isDashboardAllowed(): boolean {
    return this.DomainGuard.isComponentAllowed('DashboardComponent');
  }
  // get isSidebarAllowed(): boolean {
  //   return this.DomainGuard.isComponentAllowed('SidebarComponent');
  // }
  // get isTopbarAllowed(): boolean {
  //   return this.DomainGuard.isComponentAllowed('TopbarComponent');
  // }
}
