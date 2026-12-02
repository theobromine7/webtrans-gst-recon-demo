import { AfterViewInit, Component, ElementRef, HostListener, OnInit, ViewChild } from '@angular/core';
import { PrintConfiguration, PrintEngineService } from '../print-engine.service';

@Component({
  selector: 'app-print-configuration',
  templateUrl: './print-configuration.component.html',
  styleUrls: ['./print-configuration.component.css']
})
export class PrintConfigurationComponent implements OnInit, AfterViewInit {
  @ViewChild('previewFrame') previewFrame?: ElementRef<HTMLIFrameElement>;
  @ViewChild('modalPreviewFrame') modalPreviewFrame?: ElementRef<HTMLIFrameElement>;
  configurations: any[] = [];
  model: PrintConfiguration = this.emptyModel();
  sampleParameters = '{\n  "LHSno": ""\n}';
  message = '';
  error = '';
  busy = false;
  showTemplateModal = false;
  private previewContext: any = this.sampleContext();
  private viewReady = false;
  private previewRenderHandle = 0;

  constructor(private printEngine: PrintEngineService) {}

  ngOnInit(): void { this.refresh(); }
  ngAfterViewInit(): void { this.viewReady = true; this.updatePreview(); }

  onComponentIdChange(componentID: string): void {
    const value = (componentID || '').trim().toUpperCase();
    if (value === 'LGT_DRS_PRINT') {
      if (!this.model.ComponentName?.trim() || ['LHS Print', 'GDM Print'].includes(this.model.ComponentName))
        this.model.ComponentName = 'DRS Print';
      if (!this.model.SPUsed?.trim() || ['dbo.SP_LHSPrint', 'dbo.SP_GDMPrint'].includes(this.model.SPUsed))
        this.model.SPUsed = 'dbo.SP_DRSPrint';
      this.sampleParameters = '{\n  "DRSNo": ""\n}';
      this.updatePreview();
    } else if (value === 'LGT_GDM_PRINT') {
      if (!this.model.ComponentName?.trim() || ['LHS Print', 'DRS Print'].includes(this.model.ComponentName))
        this.model.ComponentName = 'GDM Print';
      if (!this.model.SPUsed?.trim() || ['dbo.SP_LHSPrint', 'dbo.SP_DRSPrint'].includes(this.model.SPUsed))
        this.model.SPUsed = 'dbo.SP_GDMPrint';
      this.sampleParameters = '{\n  "GDMNo": ""\n}';
      this.updatePreview();
    } else if (value === 'LGT_LR_PRINT') {
      if (!this.model.ComponentName?.trim() || ['LHS Print', 'DRS Print', 'GDM Print'].includes(this.model.ComponentName))
        this.model.ComponentName = 'LR Print';
      if (!this.model.SPUsed?.trim() || ['dbo.SP_LHSPrint', 'dbo.SP_DRSPrint', 'dbo.SP_GDMPrint'].includes(this.model.SPUsed))
        this.model.SPUsed = 'dbo.SP_LRPrint';
      this.sampleParameters = '{\n  "LRNo": ""\n}';
      this.updatePreview();
    } else if (value === 'LGT_LAR_PRINT') {
      if (!this.model.ComponentName?.trim() || ['LHS Print', 'DRS Print', 'GDM Print', 'LR Print'].includes(this.model.ComponentName))
        this.model.ComponentName = 'LAR Print';
      if (!this.model.SPUsed?.trim() || ['dbo.SP_LHSPrint', 'dbo.SP_DRSPrint', 'dbo.SP_GDMPrint', 'dbo.SP_LRPrint'].includes(this.model.SPUsed))
        this.model.SPUsed = 'dbo.SP_LARPrint';
      this.sampleParameters = '{\n  "LARNo": ""\n}';
      this.updatePreview();
    } else if (value === 'LGT_CREDIT_INVOICE_PRINT') {
      if (!this.model.ComponentName?.trim() || ['LHS Print', 'DRS Print', 'GDM Print', 'LR Print', 'LAR Print'].includes(this.model.ComponentName))
        this.model.ComponentName = 'Credit Invoice';
      if (!this.model.SPUsed?.trim() || ['dbo.SP_LHSPrint', 'dbo.SP_DRSPrint', 'dbo.SP_GDMPrint', 'dbo.SP_LRPrint', 'dbo.SP_LARPrint'].includes(this.model.SPUsed))
        this.model.SPUsed = 'dbo.SP_CreditInvoicePrint';
      if (!this.model.ClientName?.trim()) this.model.ClientName = 'STANDARD';
      this.sampleParameters = '{\n  "InvoiceRowId": ""\n}';
      this.updatePreview();
    } else if (value === 'LGT_LHS_PRINT') {
      if (!this.model.ComponentName?.trim() || ['DRS Print', 'GDM Print', 'LR Print', 'LAR Print'].includes(this.model.ComponentName))
        this.model.ComponentName = 'LHS Print';
      if (!this.model.SPUsed?.trim() || ['dbo.SP_DRSPrint', 'dbo.SP_GDMPrint', 'dbo.SP_LRPrint', 'dbo.SP_LARPrint'].includes(this.model.SPUsed))
        this.model.SPUsed = 'dbo.SP_LHSPrint';
      this.sampleParameters = '{\n  "LHSno": ""\n}';
    }
  }

  async refresh(): Promise<void> {
    this.busy = true;
    try { this.configurations = await this.printEngine.getConfigurationList(); }
    catch (error: any) { this.error = error?.message || 'Unable to load print configurations.'; }
    finally { this.busy = false; }
  }

  newConfiguration(): void {
    this.model = this.emptyModel();
    this.sampleParameters = '{\n  "LHSno": ""\n}';
    this.previewContext = this.sampleContext();
    this.clearStatus();
    this.updatePreview();
  }

  async edit(rowID: number): Promise<void> {
    this.busy = true;
    this.clearStatus();
    try {
      const value = await this.printEngine.getConfiguration(rowID);
      if (value) {
        this.model = {
          ...value,
          BranchRowID: this.nullableNumber(value.BranchRowID),
          IsActive: this.toBoolean(value.IsActive)
        };
        this.onComponentIdChange(this.model.ComponentID);
        this.updatePreview();
      }
    } catch (error: any) { this.error = error?.message || 'Unable to load the print configuration.'; }
    finally { this.busy = false; }
  }

  async save(): Promise<void> {
    this.clearStatus();
    if (!this.model.ComponentID?.trim() || !this.model.ComponentName?.trim() || !this.model.ClientName?.trim() || !this.model.SPUsed?.trim() || !this.model.HTMLTemplate?.trim()) {
      this.error = 'Component ID, component name, client name, stored procedure, and HTML template are required.';
      return;
    }
    this.busy = true;
    try {
      const saved = await this.printEngine.saveConfiguration({
        ...this.model,
        ComponentID: this.model.ComponentID.trim().toUpperCase(),
        BranchRowID: this.nullableNumber(this.model.BranchRowID),
        ClientName: this.model.ClientName.trim().toUpperCase()
      });
      if (saved) this.model = { ...this.model, ...saved, IsActive: this.toBoolean(saved.IsActive) };
      this.message = 'Print configuration saved.';
      await this.refresh();
    } catch (error: any) { this.error = error?.message || 'Unable to save the print configuration.'; }
    finally { this.busy = false; }
  }

  updatePreview(): void {
    if (!this.viewReady) return;
    cancelAnimationFrame(this.previewRenderHandle);
    this.previewRenderHandle = requestAnimationFrame(() => {
      const documentValue = this.printEngine.render(this.model.HTMLTemplate || '', this.previewContext);
      if (this.previewFrame) this.previewFrame.nativeElement.srcdoc = documentValue;
      if (this.modalPreviewFrame) this.modalPreviewFrame.nativeElement.srcdoc = documentValue;
    });
  }

  openTemplateModal(): void {
    this.showTemplateModal = true;
    setTimeout(() => this.updatePreview());
  }

  closeTemplateModal(): void {
    this.showTemplateModal = false;
    setTimeout(() => this.updatePreview());
  }

  @HostListener('document:keydown.escape')
  onEscape(): void { if (this.showTemplateModal) this.closeTemplateModal(); }

  templateSize(): string {
    const count = (this.model.HTMLTemplate || '').length;
    return count.toLocaleString() + ' characters';
  }

  async testWithData(): Promise<void> {
    this.clearStatus();
    let parameters: any;
    try { parameters = JSON.parse(this.sampleParameters || '{}'); }
    catch { this.error = 'Test parameters must be valid JSON.'; return; }
    if ((this.model.ComponentID || '').trim().toUpperCase() === 'LGT_CREDIT_INVOICE_PRINT' &&
        !/^[1-9]\d*$/.test(String(parameters?.InvoiceRowId ?? '').trim())) {
      this.error = 'Enter a valid saved Credit Invoice RowId before refreshing the preview.';
      return;
    }

    this.busy = true;
    try {
      const response = await this.printEngine.getPrintDocument(
        this.model.ComponentID, parameters, this.model.BranchRowID, this.model.ClientName);
      this.previewContext = this.printEngine.responseContext(response);
      this.updatePreview();
      this.message = 'Preview refreshed with database data.';
    } catch (error: any) { this.error = error?.message || 'Unable to load test print data.'; }
    finally { this.busy = false; }
  }

  private emptyModel(): PrintConfiguration {
    return {
      ComponentID: 'LGT_LHS_PRINT', ComponentName: 'LHS Print', SPUsed: 'dbo.SP_LHSPrint',
      IsActive: true, BranchRowID: null, ClientName: '',
      HTMLTemplate: '<!doctype html>\n<html><head><meta charset="utf-8"><style>@page{size:A4;margin:10mm}body{font-family:Arial}</style></head><body><h1>{{CompanyName}}</h1></body></html>'
    };
  }

  private sampleContext(): any {
    return { now: new Date().toLocaleString(), CompanyName: 'Sample Company', Result1: [] };
  }

  private nullableNumber(value: any): number | null { const result = Number(value); return value !== '' && value != null && result > 0 ? result : null; }
  private toBoolean(value: any): boolean { return value === true || value === 1 || value === '1'; }
  private clearStatus(): void { this.message = ''; this.error = ''; }
}
