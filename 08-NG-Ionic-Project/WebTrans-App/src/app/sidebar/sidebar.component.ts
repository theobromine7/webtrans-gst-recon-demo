import { CommonModule } from '@angular/common';
import { Component, OnDestroy, OnInit, ViewChild } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NavigationEnd, Router, RouterModule } from '@angular/router';
import { AlertController, ToastController, IonSpinner, IonContent, IonFooter, IonIcon, IonItem, IonLabel, IonList, IonMenu, IonMenuToggle, ModalController } from '@ionic/angular';
import { Subscription, filter } from 'rxjs';
import { addIcons } from 'ionicons';
import { cloudDownloadOutline, busOutline, calendarOutline, cashOutline, checkmarkDoneOutline, chevronDownOutline, chevronForwardOutline, clipboardOutline, cloudUploadOutline, constructOutline, cubeOutline, documentTextOutline, gitBranchOutline, homeOutline, layersOutline, locationOutline, logInOutline, logOutOutline, moonOutline, notificationsOutline, phonePortraitOutline, sunnyOutline, swapVerticalOutline, peopleOutline, printOutline, searchOutline, swapHorizontalOutline, syncOutline, trailSignOutline } from 'ionicons/icons';
import { AlertpagePage } from 'src/app/components/alertpage/alertpage.page';
import { environment } from 'src/environments/environment';
import { LogisticSessionData } from 'src/framework/core/core-models';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { ClientConfigService } from 'src/framework/core/client-config.service';
import { canPinShortcut, pinClientShortcut } from 'src/framework/core/pinned-shortcut';
import { MenuModelService } from 'src/framework/core/menu-model.service';
import { AppUpdateService } from 'src/framework/core/app-update.service';
import { ClientLogoComponent } from 'src/app/shared/client-logo.component';
import { ThemeMode, ThemeService } from 'src/framework/core/theme.service';
import { RestApiService } from 'src/services/api.service';

interface SidebarNavItem { label: string; route: string; icon: string; relatedRoutes?: string[]; }
interface SidebarNavGroup { key: string; label: string; items: SidebarNavItem[]; }
const SIDEBAR_STATE_KEY = 'sidebarExpandedGroups';

@Component({
  selector: 'app-sidebar', templateUrl: './sidebar.component.html', styleUrls: ['./sidebar.component.scss'],
  standalone: true, providers: [ModalController],
  imports: [IonIcon, IonSpinner, FormsModule, IonMenu, IonContent, IonList, IonItem, IonLabel, IonMenuToggle, IonFooter, RouterModule, CommonModule, ClientLogoComponent]
})
export class SidebarComponent implements OnInit, OnDestroy {
  oLogisticSessionData: LogisticSessionData | null = null;
  version = environment.version;
  searchText = '';
  currentUrl = '';
  themeMode: ThemeMode = 'system';
  shortHeaderCollapsed = false;
  userName = ''; userInitials = '—'; usercode = ''; userType = ''; accessClass = '';
  branchText = ''; companyText = ''; deptText = ''; financialYear = '';

  readonly homeItem: SidebarNavItem = { label: 'Home', route: '/domain/home', icon: 'home-outline' };
  /** Menu built from the session ComponentList (see MenuModelService): groups, labels and order are data, not code. */
  get navGroups(): SidebarNavGroup[] { return this.menu.buildGroups(); }

  expandedGroups = new Set<string>();
  private routerSubscription?: Subscription;
  @ViewChild('appMenu') appMenu?: IonMenu;

  constructor(private modalController: ModalController, private apiService: RestApiService, private router: Router,
    private storage: LocalStorageService, private themeService: ThemeService,
    readonly clientConfig: ClientConfigService, private menu: MenuModelService, private alertController: AlertController, private toastController: ToastController,
    readonly appUpdate: AppUpdateService) {
    addIcons({ cloudDownloadOutline, busOutline, calendarOutline, cashOutline, checkmarkDoneOutline, chevronDownOutline, chevronForwardOutline, clipboardOutline,
      cloudUploadOutline, constructOutline, cubeOutline, documentTextOutline, gitBranchOutline, homeOutline, layersOutline,
      locationOutline, logInOutline, logOutOutline, moonOutline, notificationsOutline, phonePortraitOutline, sunnyOutline, peopleOutline, printOutline, searchOutline, swapHorizontalOutline,
      syncOutline, swapVerticalOutline, trailSignOutline });
  }

  canPin = false;
  ngOnInit(): void {
    void canPinShortcut().then(ok => { this.canPin = ok; });
    this.restoreExpandedGroups();
    this.themeMode = this.themeService.getMode();
    this.updateCurrentRoute(this.router.url);
    this.routerSubscription = this.router.events.pipe(filter((event): event is NavigationEnd => event instanceof NavigationEnd))
      .subscribe(event => { this.updateCurrentRoute(event.urlAfterRedirects); this.closeMenu(); });
    this.refreshSessionContext();
  }
  ngOnDestroy(): void { this.routerSubscription?.unsubscribe(); }
  get isSignedIn(): boolean { return !!this.storage.getSessionData(); }
  /** Pages the user may open, per the session ComponentList. Groups with nothing left are dropped. */
  get hasNoPages(): boolean { return this.isSignedIn && this.navGroups.length === 0; }
  get filteredGroups(): SidebarNavGroup[] {
    const query = this.searchText.trim().toLocaleLowerCase();
    const groups = this.navGroups;
    if (!query) return groups;
    return groups.map(group => ({ ...group, items: group.label.toLocaleLowerCase().includes(query)
      ? group.items : group.items.filter(item => item.label.toLocaleLowerCase().includes(query)) }))
      .filter(group => group.items.length > 0);
  }
  refreshSessionContext(): void {
    this.shortHeaderCollapsed = false;
    const session: any = this.storage.getSessionData(); this.oLogisticSessionData = session; if (!session) return;
    this.userName = session.LoginUser?.Text || ''; this.usercode = session.LoginUser?.Code || '';
    this.accessClass = session.LoginUserAccessClass?.Text || ''; this.userType = this.accessClass;
    this.branchText = session.LoginBranch?.Text || ''; this.companyText = session.LoginAccount?.Text || '';
    this.deptText = session.LoginDept?.Text || '';
    this.financialYear = session.FinancialYear || session.FinancialYearObj?.Text || '';
    this.userInitials = this.buildInitials(this.userName); this.themeMode = this.themeService.getMode();
  }
  isActive(item: SidebarNavItem): boolean {
    const current = this.normalizedPath(this.currentUrl);
    return [item.route, ...(item.relatedRoutes || [])].some(route => {
      const target = this.normalizedPath(route);
      return current === target || (target !== '/domain/home' && current.startsWith(`${target}/`));
    });
  }
  isGroupActive(group: SidebarNavGroup): boolean { return group.items.some(item => this.isActive(item)); }
  isExpanded(group: SidebarNavGroup): boolean { return !!this.searchText.trim() || this.expandedGroups.has(group.key); }
  toggleGroup(group: SidebarNavGroup): void {
    if (this.expandedGroups.has(group.key)) this.expandedGroups.delete(group.key); else this.expandedGroups.add(group.key);
    this.persistExpandedGroups();
  }
  openNavItem(item: SidebarNavItem): void { void this.router.navigateByUrl(item.route); }
  openWorkspaceSelection(): void { this.closeMenu(); void this.router.navigate(['/auth/login'], { queryParams: { step: 'workspace' } }); }
  closeMenu(): void { void this.appMenu?.close(); }
  handleMenuClose(): void { document.getElementById('main-content')?.focus(); }
  handleNavScroll(event: CustomEvent): void {
    if (!globalThis.matchMedia?.('(max-height: 699px)').matches) {
      this.shortHeaderCollapsed = false;
      return;
    }
    this.shortHeaderCollapsed = Number(event.detail?.scrollTop || 0) > 8;
  }
  setTheme(mode: ThemeMode): void { this.themeService.setMode(mode); this.themeMode = mode; }
  async logout(): Promise<void> {
    const saved = this.storage.getData('SavedLoginCredentials'); await this.storage.clearData();
    if (saved) this.storage.saveData('SavedLoginCredentials', saved);
    this.closeMenu(); void this.router.navigate(['/auth'], { replaceUrl: true });
  }
  /** Forgets this client: registration, cached logo, session, saved credentials and scanner drafts. Plain logout keeps the registration. */
  /** Optional: pin a home-screen shortcut carrying the client icon. The neutral app icon stays in the drawer. */
  async addClientShortcut(): Promise<void> {
    const icon = this.clientConfig.iconDataUrl();
    if (!icon) { await this.toast('No client icon is available yet.'); return; }
    try { await pinClientShortcut(this.clientConfig.clientCode(), this.clientConfig.clientName() || 'Client', icon); }
    catch (err: any) { await this.toast(err?.message || 'Could not add the shortcut.'); }
    this.closeMenu();
  }
  checkingUpdates = false;
  /** Sidebar "Check for updates": the dialog / block speak for themselves; otherwise say what happened. */
  async checkForUpdates(): Promise<void> {
    if (this.checkingUpdates) return;
    this.checkingUpdates = true;
    try {
      const result = await this.appUpdate.checkNow();
      const version = this.appUpdate.installedVersion;
      if (result === 'none') await this.toast(`You're on the latest version${version ? ' (' + version + ')' : ''}.`);
      else if (result === 'offline') await this.toast('Could not check for updates. Check your internet connection and try again.');
      else if (result === 'unavailable') await this.toast('Update checks run in the installed Android app.');
    } finally {
      this.checkingUpdates = false;
    }
  }

  private async toast(message: string): Promise<void> { const t = await this.toastController.create({ message, duration: 2500, position: 'bottom' }); await t.present(); }
  async changeRegistration(): Promise<void> {
    const alert = await this.alertController.create({
      header: 'Change registration?',
      message: 'This signs you out and removes the saved login and local data for this client.',
      buttons: [{ text: 'Cancel', role: 'cancel' }, { text: 'Change', role: 'confirm' }],
    });
    await alert.present();
    if ((await alert.onDidDismiss()).role !== 'confirm') return;
    await this.clientConfig.clear();
    await this.storage.clearData();
    this.closeMenu(); void this.router.navigate(['/auth/register'], { replaceUrl: true });
  }
  isVisibleToUser(type: string): boolean { return this.userType === type; }
  getScheduledAlert(): void {
    const payload = { ProcedureName: 'GetSchedularAlertData', Parms: JSON.stringify({ sp_code: this.usercode }) };
    this.apiService.getPostApiResponse('LGT_SCHEDULAR', 'executesp', payload, true, async (response: any) => {
      const rows = response.Result === 1 ? response.oDataOutPackets?.Result1 : null; if (!Array.isArray(rows) || !rows.length) return;
      const modal = await this.modalController.create({ component: AlertpagePage, cssClass: 'custom-modal', componentProps: {
        model: rows.map((item: any) => ({ icon: 'calendar-outline', color: 'primary', title: item.Organization_Text,
          subTitle: item.Salesperson_Text, organizationText: item.Organization_Text,
          scheduledDate: new Date(item.sch_datetime).toLocaleString(), remark: item.remark })) } });
      await modal.present();
    });
  }
  private updateCurrentRoute(url: string): void {
    this.currentUrl = url; const active = this.navGroups.find(group => this.isGroupActive(group));
    if (active) { this.expandedGroups.add(active.key); this.persistExpandedGroups(); }
  }
  private normalizedPath(url: string): string { return (`/${url || ''}`).replace(/^\/\//, '/').split(/[?#]/)[0].replace(/\/$/, '').toLocaleLowerCase(); }
  private restoreExpandedGroups(): void {
    try { const saved = JSON.parse(localStorage.getItem(SIDEBAR_STATE_KEY) || '[]'); if (Array.isArray(saved)) this.expandedGroups = new Set(saved); }
    catch { this.expandedGroups = new Set(); }
  }
  private persistExpandedGroups(): void { try { localStorage.setItem(SIDEBAR_STATE_KEY, JSON.stringify([...this.expandedGroups])); } catch { /* unavailable */ } }
  private buildInitials(name: string): string {
    const parts = (name || '').trim().split(/\s+/).filter(Boolean);
    return parts.length ? `${parts[0][0] || ''}${parts.length > 1 ? parts[parts.length - 1][0] : ''}`.toUpperCase() : '—';
  }
}
