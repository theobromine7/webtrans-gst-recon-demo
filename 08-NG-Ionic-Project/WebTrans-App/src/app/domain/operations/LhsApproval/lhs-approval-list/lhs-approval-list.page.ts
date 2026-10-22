import { CommonModule } from '@angular/common';
import { Component, OnInit } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { Router, RouterModule } from '@angular/router';
import { IonButton, IonContent, IonIcon, IonRefresher, IonRefresherContent } from '@ionic/angular';
import { LookupFieldComponent, LookupItem } from 'src/app/shared/lookup-field.component';
import { LocalStorageService } from 'src/framework/core/localstorage.service';
import { RestApiService } from 'src/services/api.service';
import { addIcons } from 'ionicons';
import { add, albumsOutline, checkmarkCircleOutline, documentTextOutline, gridOutline } from 'ionicons/icons';
import { ListCreateFabComponent } from 'src/app/shared/list-create-fab.component';
import { ListHeaderComponent } from 'src/app/shared/list-header.component';
import { ListEmptyStateComponent } from 'src/app/shared/list-card-parts.component';
import { AppDateTimePipe } from 'src/app/shared/date-time';

@Component({
  selector: 'app-lhs-approval-list',
  templateUrl: './lhs-approval-list.page.html',
  styleUrls: ['./lhs-approval-list.page.scss'],
  standalone: true,
  imports: [CommonModule, FormsModule, RouterModule, IonButton, IonContent, IonIcon, IonRefresher, IonRefresherContent,
    LookupFieldComponent, ListCreateFabComponent, ListHeaderComponent, ListEmptyStateComponent, AppDateTimePipe],
})
export class LhsApprovalListPage implements OnInit {
  readonly componentId = 'LGT_FTLLHS';

  rows: any[] = [];
  searchText = '';
  /** 'ALL' keeps every record in the list; the dropdown narrows it. */
  status = 'ALL';
  /** Same <app-lookup-field> dropdown the entry page and the rest of the app use. */
  readonly statusOptions: LookupItem[] = [
    { Code: 'ALL', Text: 'All' },
    { Code: 'PENDING', Text: 'Pending for approval' },
    { Code: 'APPROVED', Text: 'Approved' },
    { Code: 'REJECTED', Text: 'Rejected' },
  ];
  /** Returned by the API, which reads the LHS_APPROVER app variable itself. */
  isApprover = false;
  isTableView = false;
  loading = true;

  constructor(
    private api: RestApiService,
    private storage: LocalStorageService,
    private router: Router,
  ) {
    addIcons({ add, albumsOutline, checkmarkCircleOutline, documentTextOutline, gridOutline });
  }

  ngOnInit(): void {
    this.load();
  }

  toggleViewMode(): void { this.isTableView = !this.isTableView; }

  applySearch(value: string): void {
    this.searchText = value;
    this.load();
  }


  /** 'AUTO' means the LHS was created straight away because it was within contract. */
  statusLabel(row: any): string {
    return row?.ApprovalStatus === 'AUTO' ? 'SAVED' : (row?.ApprovalStatus || '');
  }

  /**
   * Who signed it off. An AUTO row had no human approver - it passed the contract check and was
   * created straight away - so it reads as system approved.
   */
  approverName(row: any): string {
    if (row?.ApprovalStatus === 'AUTO') return 'System approved';
    return String(row?.DecidedByUser || '').trim();
  }

  load(event?: any): void {
    const search = { SearchText: this.searchText.trim(), Status: this.status };

    this.api.getPostApiResponse(this.componentId, 'getLhsApprovalList', {
      LhsApprovalSearch: JSON.stringify(search),
    }, !event, (response: any) => {
      this.loading = false;
      if (response.Result === 1) {
        this.rows = JSON.parse(response.DataOutPackets.LhsApprovalList || '[]');
        this.isApprover = response.DataOutPackets.IsApprover === 'true';
      }
      event?.target?.complete();
    });
  }

  get statusText(): string {
    return this.statusOptions.find(x => x.Code === this.status)?.Text ?? '';
  }

  onStatusChange(item: LookupItem): void {
    const value = String(item?.Code ?? 'ALL');
    if (value === this.status) return;
    this.status = value;
    this.load();
  }

  /** Opens the single entry screen, which decides read-only vs approvable for itself. */
  open(row: any): void {
    this.router.navigate(['/domain/lhs-approval-entry'], {
      queryParams: { ApprovalRowId: row.RowId },
    });
  }
}
