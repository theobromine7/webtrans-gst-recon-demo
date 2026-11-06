import { Component, ElementRef, OnInit, ViewChild } from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import jsPDF from 'jspdf';
import html2canvas from 'html2canvas';

interface TripReportHeader {
  TripCloseId: string | null;
  VehicleNo: string | null;
  FromDate: string | null;
  ToDate: string | null;
  SettledDate: string | null;
  Driver1: string | null;
  Driver2: string | null;
  StartKm: number | null;
  EndKm: number | null;
  KmRun: number | null;
  Cleaner: string | null;
  Route: string | null;
  Description: string | null;
  TripUser: string | null;
  ClosingBranch: string | null;
  CreatedBy: string | null;
  CreatedBranch: string | null;
  ClosedBy: string | null;
  ClosedBranch: string | null;
}

interface TripReportMovement {
  DocumentType: 'LHS' | 'DRS' | 'TS' | string | null;
  LoadingReport: string | null;
  LDate: string | null;
  PartyName: string | null;
  Route: string | null;
  KM: number | null;
  RptUDate: string | null;
  UnloadDate: string | null;
  TripDays: number | null;
  BasicFreight: number | null;
  Loading: number | null;
  Unloading: number | null;
  Detention: number | null;
  Dala: number | null;
  GoodsWt: number | null;
  ChallanNo: string | null;
  Remark: string | null;
}

interface TripReportAdvance {
  Date: string | null;
  RefNo: string | null;
  BranchPump: string | null;
  Remark: string | null;
  Amount: number | null;
}

interface TripReportExpense {
  ChargeHead: string | null;
  Remark: string | null;
  Amount: number | null;
  PaymentMode: string | null;
}

interface TripReportToll {
  Date: string | null;
  RefNo: string | null;
  Place: string | null;
  Remark: string | null;
  Amount: number | null;
}

interface TripReportSummary {
  BookingAmount: number | null;
  Advance: number | null;
  Expense: number | null;
  EToll: number | null;
  TotalExpenses: number | null;
  TripDifference: number | null;
  DriverPayment: number | null;
  GrossProfit: number | null;
  ExpensePercent: number | null;
  KmRun: number | null;
  TripDays: number | null;
  KmPerDay: number | null;
  FreightPerKm: number | null;
  CostPerKm: number | null;
  IncomePerKm: number | null;
  KmPerLitre: number | null;
  ContributionPerDay: number | null;
}

interface TripSettlementReport {
  Header: TripReportHeader;
  Movements: TripReportMovement[];
  Advances: TripReportAdvance[];
  Expenses: TripReportExpense[];
  Tolls: TripReportToll[];
  Summary: TripReportSummary;
}

@Component({
  selector: 'app-trip-print',
  templateUrl: './trip-print.component.html',
  styleUrls: ['./trip-print.component.css'],
})
export class TripPrintComponent implements OnInit {
  @ViewChild('printSheet') printSheet?: ElementRef<HTMLElement>;

  report: TripSettlementReport | null = null;
  isLoading = true;
  errorMessage = '';
  downloadError = '';
  isDownloading = false;

  get hasMovementKm(): boolean {
    return this.report?.Movements.some((row) => row.KM !== null && row.KM !== undefined) ?? false;
  }

  get hasReportUpdateDate(): boolean {
    return this.report?.Movements.some((row) => !!row.RptUDate) ?? false;
  }

  get hasUnloadDate(): boolean {
    return this.report?.Movements.some((row) => !!row.UnloadDate) ?? false;
  }

  get hasMovementCharges(): boolean {
    return this.report?.Movements.some((row) =>
      [row.Loading, row.Unloading, row.Detention, row.Dala]
        .some((value) => value !== null && value !== undefined),
    ) ?? false;
  }

  get movementColumnCount(): number {
    return 8
      + Number(this.hasMovementKm)
      + Number(this.hasReportUpdateDate)
      + Number(this.hasUnloadDate)
      + (this.hasMovementCharges ? 4 : 0);
  }

  get movementColumnsBeforeFreight(): number {
    return 5
      + Number(this.hasMovementKm)
      + Number(this.hasReportUpdateDate)
      + Number(this.hasUnloadDate);
  }

  get movementColumnsAfterFreight(): number {
    return 2 + (this.hasMovementCharges ? 4 : 0);
  }

  constructor(
    private route: ActivatedRoute,
    private restApiService: RestApiService,
  ) {}

  ngOnInit(): void {
    const entityRowId = this.route.snapshot.queryParamMap.get('EntityRowId') || '';
    if (!/^\d+$/.test(entityRowId) || Number(entityRowId) <= 0) {
      this.errorMessage = 'A saved Trip Closing entry is required to print.';
      this.isLoading = false;
      return;
    }

    this.restApiService.getPostApiResponse(
      'LGT_TRIP',
      'getTripPrintData',
      { EntityRowId: entityRowId },
      true,
      (response: any) => {
        this.isLoading = false;
        if (response?.Result < 0) {
          this.errorMessage = response?.ErrorMsg || 'Unable to load the Trip Settlement Sheet.';
          return;
        }

        const serializedReport = response?.DataOutPackets?.ReportData;
        if (!serializedReport) {
          this.errorMessage = 'Trip Closing report data was not returned.';
          return;
        }

        try {
          const parsedReport = JSON.parse(serializedReport) as Partial<TripSettlementReport>;
          if (!parsedReport?.Header || !parsedReport?.Summary) {
            this.report = null;
            this.errorMessage = 'Trip Closing report data is incomplete.';
            return;
          }

          this.report = {
            Header: parsedReport.Header,
            Movements: Array.isArray(parsedReport.Movements) ? parsedReport.Movements : [],
            Advances: Array.isArray(parsedReport.Advances) ? parsedReport.Advances : [],
            Expenses: Array.isArray(parsedReport.Expenses) ? parsedReport.Expenses : [],
            Tolls: Array.isArray(parsedReport.Tolls) ? parsedReport.Tolls : [],
            Summary: parsedReport.Summary,
          };
        } catch {
          this.errorMessage = 'Trip Closing report data could not be read.';
        }
      },
    );
  }

  formatDate(value: string | null | undefined): string {
    if (!value) return '';
    const date = new Date(value);
    return Number.isNaN(date.getTime()) ? value : date.toLocaleDateString('en-GB');
  }

  text(value: string | number | null | undefined): string {
    return value === null || value === undefined ? '' : String(value);
  }

  print(): void {
    window.print();
  }

  async downloadPDF(): Promise<void> {
    const element = this.printSheet?.nativeElement;
    if (!element || this.isDownloading) return;

    this.isDownloading = true;
    this.downloadError = '';
    try {
      const canvas = await html2canvas(element, {
        scale: 2,
        useCORS: true,
        backgroundColor: '#ffffff',
        scrollY: 0,
        windowWidth: Math.max(document.documentElement.clientWidth, element.scrollWidth),
      });
      const pdf = new jsPDF({ orientation: 'landscape', unit: 'mm', format: 'a4' });
      const pageWidth = pdf.internal.pageSize.getWidth();
      const pageHeight = pdf.internal.pageSize.getHeight();
      const fitScale = Math.min(pageWidth / canvas.width, pageHeight / canvas.height);
      const imageWidth = canvas.width * fitScale;
      const imageHeight = canvas.height * fitScale;
      const imageData = canvas.toDataURL('image/jpeg', 0.94);
      pdf.addImage(
        imageData,
        'JPEG',
        (pageWidth - imageWidth) / 2,
        (pageHeight - imageHeight) / 2,
        imageWidth,
        imageHeight,
      );

      const tripId = String(this.report?.Header.TripCloseId || this.report?.Header.VehicleNo || 'Trip')
        .replace(/[<>:"/\\|?*\x00-\x1F]/g, '_');
      pdf.save(`Trip_Settlement_${tripId}.pdf`);
    } catch (error) {
      console.error('Unable to download Trip Settlement PDF.', error);
      this.downloadError = 'The PDF could not be generated. Please try Print and choose Save as PDF.';
    } finally {
      this.isDownloading = false;
    }
  }

  close(): void {
    window.close();
  }
}
