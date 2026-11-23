import { AfterViewInit, Component, ElementRef, OnInit, ViewChild } from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { PrintEngineService } from '../../Print/print-engine.service';

@Component({
  selector: 'app-lhsprint',
  templateUrl: './lhsprint.component.html',
  styleUrls: ['./lhsprint.component.css']
})
export class LhsprintComponent implements OnInit, AfterViewInit {
  @ViewChild('printFrame') printFrame?: ElementRef<HTMLIFrameElement>;
  loading = true;
  error = '';
  title = 'Print Preview';
  renderedDocument = '';
  private viewReady = false;

  constructor(private route: ActivatedRoute, private printEngine: PrintEngineService) {}

  ngOnInit(): void {
    this.route.queryParamMap.subscribe(parameters => {
      const componentID = parameters.get('componentId') || '';
      const branchRowID = parameters.get('branchRowId') || undefined;
      const clientName = parameters.get('clientName') || 'STANDARD';
      let procedureParameters: any = {};
      try { procedureParameters = JSON.parse(parameters.get('parameters') || '{}'); }
      catch { this.fail('The print parameters are not valid JSON.'); return; }
      if (!componentID) { this.fail('A print component ID is required.'); return; }
      this.load(componentID, procedureParameters, branchRowID, clientName);
    });
  }

  ngAfterViewInit(): void { this.viewReady = true; this.updateFrame(); }

  close(): void { window.close(); }

  print(): void {
    const printWindow = this.printFrame?.nativeElement.contentWindow;
    if (printWindow) { printWindow.focus(); printWindow.print(); }
  }

  private async load(componentID: string, parameters: any, branchRowID?: any, clientName?: string): Promise<void> {
    this.loading = true;
    this.error = '';
    try {
      const response = await this.printEngine.getPrintDocument(componentID, parameters, branchRowID, clientName);
      const configuration = this.printEngine.configurationFromResponse(response);
      if (!configuration) throw new Error('The server did not return a print configuration.');
      this.title = configuration.ComponentName || 'Print Preview';
      this.renderedDocument = this.printEngine.render(configuration.HTMLTemplate, this.printEngine.responseContext(response));
      this.updateFrame();
    } catch (error: any) {
      this.fail(error?.message || 'Unable to prepare the print document.');
    } finally {
      this.loading = false;
    }
  }

  private updateFrame(): void {
    if (this.viewReady && this.printFrame && this.renderedDocument)
      this.printFrame.nativeElement.srcdoc = this.renderedDocument;
  }

  private fail(message: string): void { this.error = message; this.loading = false; }
}
