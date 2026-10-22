import { CommonModule } from '@angular/common';
import { ChangeDetectorRef, Component, HostListener, NgZone, OnDestroy } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { NavigationCancel, NavigationEnd, NavigationError, Router } from '@angular/router';
import {
  AlertController,
  IonButton,
  IonIcon,
  IonItem,
  IonList,
  IonModal,
  IonSearchbar,
  IonSpinner
} from '@ionic/angular';
import { addIcons } from 'ionicons';
import { businessOutline, closeOutline } from 'ionicons/icons';
import { Subscription } from 'rxjs';
import { LogisticSessionData, ObjectReference } from 'src/framework/core/core-models';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { RestApiService } from 'src/services/api.service';

@Component({
  selector: 'app-branch-switcher',
  standalone: true,
  imports: [
    CommonModule,
    FormsModule,
    IonButton,
    IonIcon,
    IonItem,
    IonList,
    IonModal,
    IonSearchbar,
    IonSpinner
  ],
  templateUrl: './branch-switcher.component.html',
  styleUrls: ['./branch-switcher.component.scss']
})
export class BranchSwitcherComponent implements OnDestroy {
  isOpen = false;
  isLoading = false;
  searchText = '';
  branches: ObjectReference[] = [];
  session: LogisticSessionData | null = null;
  private routerSubscription: Subscription;

  constructor(
    private router: Router,
    private localStorageService: LocalStorageService,
    private restApiService: RestApiService,
    private alertController: AlertController,
    private ngZone: NgZone,
    private changeDetectorRef: ChangeDetectorRef
  ) {
    addIcons({ businessOutline, closeOutline });
    /* isLoading used to be driven by router events, so every navigation — and
       every full page load — covered the screen with "Switching branch…",
       which was never what was happening. It now tracks only a real branch
       save; route transitions get Ionic's own page animation. */
    this.routerSubscription = this.router.events.subscribe(event => {
      if (event instanceof NavigationEnd || event instanceof NavigationCancel || event instanceof NavigationError) {
        this.isLoading = false;
      }
    });
  }

  get filteredBranches(): ObjectReference[] {
    const query = this.searchText.trim().toLowerCase();
    if (!query) return this.branches;
    return this.branches.filter(branch =>
      String(branch.Text || '').toLowerCase().includes(query) ||
      String(branch.Code || '').toLowerCase().includes(query)
    );
  }

  @HostListener('document:click', ['$event'])
  onDocumentClick(event: MouseEvent): void {
    const branchElement = event.composedPath().find(
      node => node instanceof HTMLElement && node.classList.contains('branch-info')
    ) as HTMLElement | undefined;
    if (!branchElement) return;

    event.preventDefault();
    event.stopPropagation();
    this.ngZone.run(() => void this.open());
  }

  async open(): Promise<void> {
    this.session = this.localStorageService.getSessionData();
    if (!this.session) return;

    this.branches = this.getAvailableBranches(this.session);
    if (!this.branches.length) {
      const alert = await this.alertController.create({
        header: 'Change Branch',
        message: 'No permitted branches are available for this login.',
        buttons: ['OK']
      });
      await alert.present();
      return;
    }

    this.searchText = '';
    this.isOpen = true;
    this.changeDetectorRef.detectChanges();
  }

  close(): void {
    this.isOpen = false;
    this.searchText = '';
  }

  async selectBranch(branch: ObjectReference): Promise<void> {
    if (!this.session) return;
    if (String(branch.Code) === String(this.session.LoginBranch?.Code)) {
      this.close();
      return;
    }

    this.close();
    this.isLoading = true;
    const session: any = this.session;
    const financialYear = session.FinancialYearObj || { Code: '', Text: session.FinancialYear || '' };
    const input = {
      legacySessionId: session.LegacySessionId || session.CoreSessionData?.LegacySessionId || '',
      CompanyCode: session.LoginAccount?.Code || '',
      CompanyText: session.LoginAccount?.Text || '',
      BranchCode: branch.Code,
      BranchText: branch.Text,
      DepartmentCode: session.LoginDept?.Code || '',
      DepartmentText: session.LoginDept?.Text || '',
      FinancialYearCode: financialYear.Code || '',
      FinancialYearText: financialYear.Text || session.FinancialYear || ''
    };

    this.restApiService.getPostApiResponse('LGT_Auth', 'SaveLegacySession', input, true, async (response: any) => {
      if (response?.Result !== 1) {
        this.isLoading = false;
        const alert = await this.alertController.create({
          header: 'Branch Change Failed',
          message: response?.ErrorMsg || 'The selected branch could not be saved.',
          buttons: ['OK']
        });
        await alert.present();
        return;
      }

      session.LoginBranch = { Code: branch.Code, Text: branch.Text };
      this.localStorageService.saveData('LegacySessionData', session);
      this.router.navigate(['/domain/home'], { replaceUrl: true }).then(() => window.location.reload());
    });
  }

  private getAvailableBranches(session: any): ObjectReference[] {
    const rawBranches = session?.CustomData?.Branches;
    if (Array.isArray(rawBranches)) return rawBranches;
    try {
      return typeof rawBranches === 'string' ? JSON.parse(rawBranches) : [];
    } catch {
      return [];
    }
  }

  ngOnDestroy(): void {
    this.routerSubscription.unsubscribe();
  }
}
