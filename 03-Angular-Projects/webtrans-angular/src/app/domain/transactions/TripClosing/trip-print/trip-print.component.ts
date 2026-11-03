import { Component, ElementRef, OnInit, ViewChild } from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import jsPDF from 'jspdf';
import html2canvas from 'html2canvas';

@Component({
  selector: 'app-trip-print',
  templateUrl: './trip-print.component.html',
  styleUrls: ['./trip-print.component.css'],
})
export class TripPrintComponent implements OnInit {
  @ViewChild('printSheet') printSheet?: ElementRef<HTMLElement>;

  trip: any = null;
  today = new Date();
  isLoading = true;
  errorMessage = '';
  downloadError = '';
  isDownloading = false;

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

        const serializedEntity = response?.DataOutPackets?.DataEntity;
        if (!serializedEntity) {
          this.errorMessage = 'Trip Closing data was not returned.';
          return;
        }

        try {
          this.trip = JSON.parse(serializedEntity);
        } catch {
          this.errorMessage = 'Trip Closing data could not be read.';
        }
      },
    );
  }

  get movements(): any[] {
    return [
      ...(this.trip?.lhsheadList || []).filter((row: any) => !this.isExcluded(row)).map((row: any) => ({
        document: row.LhsNo,
        date: row.EntryDate || row.CreatedDate,
        party: this.text(row.VehicleVendor) || this.text(row.CreatedForAccount),
        route: [this.text(row.FromCity), this.text(row.DestinationCity)].filter(Boolean).join(' - '),
        km: row.RemainingDistance || '',
        freight: row.DemandAmount || 0,
        remarks: row.Remarks || '',
      })),
      ...(this.trip?.drsheadList || []).filter((row: any) => !this.isExcluded(row)).map((row: any) => ({
        document: row.DRSNo || row.temposheet_no || '',
        date: row.TDate || row.CreateDate,
        party: this.text(row.Customer) || this.text(row.VehicleVendor),
        route: [this.text(row.FromLocation), this.text(row.ToLocation)].filter(Boolean).join(' - '),
        km: row.Distance || row.StartKms || '',
        freight: row.Amount || 0,
        remarks: row.Remarks || '',
      })),
    ];
  }

  get advances(): any[] {
    return [
      ...(this.trip?.LhsAdvances || []),
      ...(this.trip?.FirstMileCharges || []),
      ...(this.trip?.DrsCharges || []),
    ].filter((row: any) => !this.isExcluded(row));
  }

  get expenses(): any[] {
    return (this.trip?.ExpenseDetails || []).filter((row: any) => !this.isExcluded(row));
  }

  get fuels(): any[] {
    return (this.trip?.Diesels || []).filter((row: any) => !this.isExcluded(row));
  }

  get fastags(): any[] {
    return (this.trip?.TollTaxDetails || []).filter((row: any) => !this.isExcluded(row));
  }

  get totalDistance(): number {
    const start = Number(this.trip?.TripDetail?.StartKm);
    const end = Number(this.trip?.TripDetail?.CloseKm);
    return Number.isFinite(start) && Number.isFinite(end) && end >= start ? end - start : 0;
  }

  get tripDays(): number {
    const start = this.trip?.TripDetail?.CreateDate ? new Date(this.trip.TripDetail.CreateDate) : null;
    const endValue = this.trip?.TripDetail?.CloseDate || this.trip?.TripDetail?.CreateDate;
    const end = endValue ? new Date(endValue) : null;
    if (!start || !end || Number.isNaN(start.getTime()) || Number.isNaN(end.getTime())) return 0;
    return Math.max(1, Math.ceil((end.getTime() - start.getTime()) / 86400000) + 1);
  }

  get bookingAmount(): number {
    return this.movements.reduce((total, row) => total + this.amount(row.freight), 0);
  }

  get advanceTotal(): number {
    return this.advances.reduce((total, row) => total + this.amount(row.Amount), 0);
  }

  get expenseTotal(): number {
    return this.expenses.reduce((total, row) => total + this.amount(row.Amount), 0);
  }

  get fuelTotal(): number {
    return this.fuels.reduce((total, row) => total + this.amount(row.TotalAmount), 0);
  }

  get fastagTotal(): number {
    return this.fastags.reduce((total, row) => total + this.amount(row.Amount), 0);
  }

  get totalTripExpenses(): number {
    return this.expenseTotal + this.fuelTotal + this.fastagTotal;
  }

  get grossProfit(): number {
    return this.bookingAmount - this.totalTripExpenses;
  }

  get tripDifference(): number {
    const cashFuel = this.fuels
      .filter((row: any) => this.paymentModeText(row) === 'CASH')
      .reduce((total, row) => total + this.amount(row.TotalAmount), 0);
    const cashFastag = this.fastags
      .filter((row: any) => this.paymentModeText(row) === 'CASH')
      .reduce((total, row) => total + this.amount(row.Amount), 0);
    const cashExpenses = this.expenses
      .filter((row: any) => this.paymentModeText(row) === 'CASH')
      .reduce((total, row) => total + this.amount(row.Amount), 0);
    return this.advanceTotal - cashFuel - cashFastag - cashExpenses;
  }

  private paymentModeText(record: any): string {
    return (
      this.text(record?.PaymentMode || record?.PaymentMethod || record?.PayMode) ||
      record?.PaymentMode_Text ||
      record?.PaymentMethod_Text ||
      record?.PayMode_Text ||
      ''
    ).toString().trim().toUpperCase();
  }

  formatDate(value: any): string {
    if (!value) return '';
    const raw = typeof value === 'object' ? value.EntryValue || value.SqlValue || '' : value;
    if (!raw) return '';
    const date = new Date(raw);
    return Number.isNaN(date.getTime()) ? String(raw) : date.toLocaleDateString('en-GB');
  }

  text(value: any): string {
    if (value === null || value === undefined) return '';
    if (typeof value === 'object') return value.Text || value.text || value.Name || value.name || '';
    return String(value);
  }

  amount(value: any): number {
    const parsed = Number(value);
    return Number.isFinite(parsed) ? parsed : 0;
  }

  isExcluded(record: any): boolean {
    return record?.Exclude === true || record?.IsExcluded === true;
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
        scale: 1.6,
        useCORS: true,
        backgroundColor: '#ffffff',
        scrollY: 0,
        windowWidth: Math.max(document.documentElement.clientWidth, element.scrollWidth),
      });
      const pdf = new jsPDF({ orientation: 'landscape', unit: 'mm', format: 'a4' });
      const pageWidth = pdf.internal.pageSize.getWidth();
      const pageHeight = pdf.internal.pageSize.getHeight();
      const imageHeight = (canvas.height * pageWidth) / canvas.width;
      const imageData = canvas.toDataURL('image/jpeg', 0.92);
      const pageCount = Math.max(1, Math.ceil(imageHeight / pageHeight));

      for (let page = 0; page < pageCount; page += 1) {
        if (page > 0) pdf.addPage();
        pdf.addImage(imageData, 'JPEG', 0, -(page * pageHeight), pageWidth, imageHeight);
      }

      const tripId = String(this.trip?.TripDetail?.TripId || this.trip?.TripDetail?.RowId || 'Trip')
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
