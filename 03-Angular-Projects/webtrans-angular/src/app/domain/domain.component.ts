 
import { Component, OnDestroy, OnInit } from '@angular/core'; 
import { ActivatedRoute, NavigationEnd, Router } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { filter, Subscription } from 'rxjs';
import { environment } from 'src/environments/environment';

@Component({
  selector: 'app-root',
  templateUrl: './domain.component.html',
  styleUrls: ['./domain.component.css']
})

export class DomainComponent implements OnInit, OnDestroy {
  sessionAvailable = false;
  isAnonymousRoute = false;
  lSessionDataLoaded: Promise<boolean> = Promise.resolve(false);
  isSidebarCollapsed: boolean = true; // Sidebar hidden by default
  isTransitioning: boolean = false;   // Prevents flickering
  isintegrated: boolean = false;
  private routeSubscription: Subscription;
  private readonly onStorageChanged = (event: StorageEvent): void => {
    if (event.key === 'LegacySessionData' || event.key === this.oLocalStorageService.getSessionChangedKey()) {
      this.updateSessionAvailability();
    }
  };
  private readonly onLocalStorageChanged = (event: Event): void => {
    const storageEvent = event as CustomEvent;
    const key = storageEvent.detail?.key;
    if (!key || key === 'LegacySessionData') {
      this.updateSessionAvailability();
    }
  };

  constructor(
    private oRestApiService: RestApiService,
    private oActivedRoute: ActivatedRoute,
    private oRouter: Router,
    private oLocalStorageService: LocalStorageService        
  ) {}

   
  // ngOnInit(): void {
  //   let sOldData: string = this.oLocalStorageService.getData("LegacySessionData");
  //   if (sOldData) {
  //     this.lSessionDataLoaded = Promise.resolve(true);
  //   } 
  // }
    
  ngOnInit(): void {
    this.isintegrated = environment.IsIntegrated;
    this.updateSessionAvailability();
    window.addEventListener('storage', this.onStorageChanged);
    window.addEventListener('WebtransLocalStorageChanged', this.onLocalStorageChanged);

    this.routeSubscription = this.oRouter.events
      .pipe(filter((event) => event instanceof NavigationEnd))
      .subscribe(() => {
        this.updateSessionAvailability();
        this.updateAnonymousRouteState();
      });

    this.updateAnonymousRouteState();
  }

   
  private getDeepestRoute(route: ActivatedRoute): ActivatedRoute {
    while (route.firstChild) {
      route = route.firstChild;
    }
    return route;
  }
  ngAfterViewInit(): void {
    this.updateAnonymousRouteState();
  }

  ngOnDestroy(): void {
    window.removeEventListener('storage', this.onStorageChanged);
    window.removeEventListener('WebtransLocalStorageChanged', this.onLocalStorageChanged);
    this.routeSubscription?.unsubscribe();
  }

  private updateSessionAvailability(): void {
    const sessionData = this.oLocalStorageService.getSessionData();
    this.sessionAvailable = !!sessionData;
    this.lSessionDataLoaded = Promise.resolve(this.sessionAvailable);
  }

  private updateAnonymousRouteState(): void {
    const route = this.getDeepestRoute(this.oActivedRoute);
    this.isAnonymousRoute = route.snapshot.data?.['anonymous'] === true;
  }
  // Smooth Sidebar Toggle with Delay
  toggleSidebar(): void {
    this.isTransitioning = true;

    // Smooth transition delay
    setTimeout(() => {
      this.isSidebarCollapsed = !this.isSidebarCollapsed;
      this.isTransitioning = false; 
    }, 100); // 100ms delay for smoother transition
  }

  // Close sidebar on navigation
  onSidebarNavigate(): void {
    // Use setTimeout to prevent flicker during navigation
    setTimeout(() => {
      this.isSidebarCollapsed = true;
    }, 200);
  }

  // Close sidebar when clicking outside
  closeSidebar(event: MouseEvent): void {
    const sidebar = document.getElementById('sidebar');
    if (sidebar && !sidebar.contains(event.target as Node)) {
      this.isSidebarCollapsed = true;
    }
  }
}
