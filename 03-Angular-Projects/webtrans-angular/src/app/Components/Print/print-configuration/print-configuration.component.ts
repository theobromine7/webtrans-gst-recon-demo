import { AfterViewInit, Component, ElementRef, HostListener, OnDestroy, OnInit, ViewChild } from '@angular/core';
import * as pdfjsLib from 'pdfjs-dist/legacy/build/pdf.js';
import { createWorker, OEM, PSM } from 'tesseract.js';
import {
  PrintConfiguration,
  PrintEngineService,
  PrintProcedureParameter,
  PrintResultColumn,
  PrintResultSetSchema,
  PrintTemplateVersion
} from '../print-engine.service';
declare global {
  interface OffscreenCanvas {}
}
interface DesignerStep { id: string; label: string; description: string; }
interface TemplateMapping {
  Token: string;
  ResultSet: string;
  Column: string;
  Status: 'valid' | 'missing' | 'ambiguous';
  Message: string;
  Occurrences: number;
}

@Component({
  selector: 'app-print-configuration',
  templateUrl: './print-configuration.component.html',
  styleUrls: ['./print-configuration.component.css']
})
export class PrintConfigurationComponent implements OnInit, AfterViewInit, OnDestroy {
  @ViewChild('previewFrame') previewFrame?: ElementRef<HTMLIFrameElement>;
  @ViewChild('designerFrame') designerFrame?: ElementRef<HTMLIFrameElement>;
  @ViewChild('importInput') importInput?: ElementRef<HTMLInputElement>;

  readonly steps: DesignerStep[] = [
    { id: 'setup', label: 'Setup', description: 'Template identity and data source' },
    { id: 'data', label: 'Data & fields', description: 'Run the SP and discover columns' },
    { id: 'design', label: 'Designer', description: 'Build the layout visually' },
    { id: 'preview', label: 'Preview', description: 'Validate using real data' },
    { id: 'versions', label: 'Versions', description: 'Publish or restore safely' }
  ];

  readonly blocks = [
    { id: 'header', icon: '▰', label: 'Document header', description: 'Title and company information' },
    { id: 'section', icon: '▤', label: 'Detail section', description: 'Two-column label/value area' },
    { id: 'table', icon: '▦', label: 'Data table', description: 'Repeating result-set rows' },
    { id: 'text', icon: 'T', label: 'Text block', description: 'Editable paragraph or note' },
    { id: 'spacer', icon: '↕', label: 'Spacing', description: 'Add vertical whitespace' },
    { id: 'pagebreak', icon: '⇥', label: 'Page break', description: 'Start a new printed page' },
    { id: 'footer', icon: '▱', label: 'Signature footer', description: 'Prepared and approved by' }
  ];

  configurations: any[] = [];
  configurationSearch = '';
  model: PrintConfiguration = this.emptyModel();
  activeStep = 'setup';
  designerMode: 'visual' | 'code' = 'visual';
  sampleParameters = '{}';
  parameterValues: { [key: string]: any } = {};
  procedureParameters: PrintProcedureParameter[] = [];
  schema: PrintResultSetSchema[] = [];
  resultRows: { [key: string]: any[] } = {};
  selectedFields: { [key: string]: boolean } = {};
  resultRoleNames: { [key: string]: string } = {};
  mappings: TemplateMapping[] = [];
  versions: PrintTemplateVersion[] = [];
  previewContext: any = this.sampleContext();
  message = '';
  error = '';
  warning = '';
  busy = false;
  importing = false;
  importProgress = '';
  importStructureOnly = true;
  draggingImport = false;
  showDuplicatePanel = false;
  duplicateClientName = '';
  changeSummary = '';
  htmlHead = '<meta charset="utf-8"><title>Print document</title>';
  cssText = this.defaultCss();
  bodyMarkup = this.defaultBody();
  selectedElement: HTMLElement | null = null;
  selectedElementLabel = 'Nothing selected';
  selectedStyle = { fontSize: '', color: '#111827', backgroundColor: '#ffffff', textAlign: '', padding: '', left: '', top: '', width: '', height: '', fontWeight: '', border: '' };
  templateStats = { elements: 0, tables: 0, bindings: 0, characters: 0 };
  private viewReady = false;
  private previewRenderHandle = 0;
  private ocrWorkerPromise?: Promise<any>;
  private pdfWorker?: Worker;
  private pdfWorkerObjectUrl = '';
  private syncingDesigner = false;

  constructor(private printEngine: PrintEngineService) {}

  ngOnInit(): void { this.refresh(); this.extractTemplateParts(); }
  ngAfterViewInit(): void { this.viewReady = true; this.updatePreview(); }

  ngOnDestroy(): void {
    if (this.ocrWorkerPromise) this.ocrWorkerPromise.then(worker => worker.terminate()).catch(() => undefined);
    if (this.pdfWorker) this.pdfWorker.terminate();
    if (this.pdfWorkerObjectUrl) URL.revokeObjectURL(this.pdfWorkerObjectUrl);
    (pdfjsLib as any).GlobalWorkerOptions.workerPort = null;
  }

  async refresh(selectRowID?: number): Promise<void> {
    this.busy = true;
    try {
      this.configurations = await this.printEngine.getConfigurationList();
      if (selectRowID) await this.edit(selectRowID);
    } catch (error: any) { this.error = error?.message || 'Unable to load print configurations.'; }
    finally { this.busy = false; }
  }

  newConfiguration(): void {
    this.model = this.emptyModel();
    this.sampleParameters = '{}';
    this.parameterValues = {};
    this.procedureParameters = [];
    this.schema = [];
    this.resultRows = {};
    this.versions = [];
    this.previewContext = this.sampleContext();
    this.activeStep = 'setup';
    this.extractTemplateParts();
    this.clearStatus();
    this.updateMappings();
    this.updatePreview();
  }

  async edit(rowID: number): Promise<void> {
    this.busy = true;
    this.clearStatus();
    try {
      const value = await this.printEngine.getConfiguration(rowID);
      if (!value) return;
      this.model = {
        ...value,
        BranchRowID: this.nullableNumber(value.BranchRowID),
        IsActive: this.toBoolean(value.IsActive),
        IsDraft: this.toBoolean(value.IsDraft)
      };
      this.extractTemplateParts();
      this.schema = [];
      this.resultRows = {};
      await Promise.all([this.loadProcedureMetadata(false), this.loadVersions()]);
      this.updateMappings();
      this.updatePreview();
      if (this.activeStep === 'design') setTimeout(() => this.initializeDesigner());
    } catch (error: any) { this.error = error?.message || 'Unable to load the print configuration.'; }
    finally { this.busy = false; }
  }

  setStep(step: string): void {
    this.activeStep = step;
    this.clearStatus(false);
    if (step === 'design' && this.designerMode === 'visual') setTimeout(() => this.initializeDesigner());
    if (step === 'preview') setTimeout(() => this.updatePreview());
    if (step === 'versions' && this.model.RowID) this.loadVersions();
  }

  onStoredProcedureChange(): void {
    this.procedureParameters = [];
    this.schema = [];
    this.resultRows = {};
    this.mappings = [];
    this.warning = 'Data source changed. Inspect the stored procedure again before publishing.';
  }

  async loadProcedureMetadata(showMessage = true): Promise<void> {
    this.clearStatus(false);
    if (!this.model.SPUsed?.trim()) { this.error = 'Enter a stored procedure name first.'; return; }
    this.busy = true;
    try {
      this.procedureParameters = await this.printEngine.getProcedureMetadata(this.model.SPUsed.trim());
      const current = this.parseParameters(false);
      this.parameterValues = {};
      this.procedureParameters.filter(item => !item.IsOutput).forEach(parameter => {
        this.parameterValues[parameter.Name] = current[parameter.Name] ?? parameter.DefaultValue ?? '';
      });
      this.rebuildParameterJson();
      if (showMessage) this.message = `${this.procedureParameters.length} stored-procedure parameter(s) discovered.`;
    } catch (error: any) { this.error = error?.message || 'Unable to inspect the stored procedure.'; }
    finally { this.busy = false; }
  }

  rebuildParameterJson(): void {
    this.sampleParameters = JSON.stringify(this.parameterValues, null, 2);
  }

  applyJsonParameters(): void {
    const parsed = this.parseParameters(true);
    if (!parsed) return;
    this.parameterValues = { ...this.parameterValues, ...parsed };
    this.message = 'JSON parameters applied.';
  }

  async executeDataSource(): Promise<void> {
    this.clearStatus();
    const parameters = this.parseParameters(true);
    if (!parameters) return;
    if (!this.model.SPUsed?.trim()) { this.error = 'Stored procedure is required.'; return; }

    this.busy = true;
    try {
      const response = await this.printEngine.inspectProcedure(this.model.SPUsed.trim(), parameters);
      this.procedureParameters = this.printEngine.parametersFromResponse(response);
      this.schema = this.printEngine.schemaFromResponse(response);
      this.resultRows = {};
      this.schema.forEach(result => this.resultRows[result.Name] = this.asArray(this.printEngine.packetValue(response, result.Name)));
      const aliasIssues: string[] = [];
      const aliases = new Set<string>();
      this.schema.forEach(result => {
        const keys = new Set(this.resultRowsFor(result).map(row => {
          const column = Object.keys(row || {}).find(key => key.toLowerCase() === 'keyvalue');
          return column ? String(row[column] || '').trim().toUpperCase() : '';
        }).filter(Boolean));
        if (keys.size > 1) aliasIssues.push(`${result.Name} contains more than one KeyValue.`);
        const alias = this.resultAlias(result);
        if (aliases.has(alias)) aliasIssues.push(`KeyValue ${alias} is used by more than one result set.`);
        aliases.add(alias);
      });
      this.previewContext = this.printEngine.responseContext(response);
      this.updateMappings();
      this.updatePreview();
      const totalColumns = this.schema.reduce((sum, result) => sum + this.selectableColumns(result).length, 0);
      this.message = `${this.schema.length} result set(s) and ${totalColumns} field(s) loaded from actual data.`;
      if (!this.schema.length) this.warning = 'The stored procedure executed but returned no result sets.';
      else if (aliasIssues.length) this.warning = aliasIssues.join(' ');
    } catch (error: any) { this.error = error?.message || 'Unable to execute the stored procedure.'; }
    finally { this.busy = false; }
  }

  async saveDraft(): Promise<void> {
    if (!this.prepareTemplateForSave(false)) return;
    this.busy = true;
    try {
      const saved = await this.printEngine.saveConfiguration(this.normalizedModel(), false, this.changeSummary || 'Draft saved from designer');
      if (saved) this.applySavedModel(saved);
      this.message = `Draft version ${this.model.VersionNo || ''} saved. Live printing is unchanged.`;
      this.changeSummary = '';
      await Promise.all([this.refreshListOnly(), this.loadVersions()]);
    } catch (error: any) { this.error = error?.message || 'Unable to save the draft.'; }
    finally { this.busy = false; }
  }

  async publish(): Promise<void> {
    if (!this.prepareTemplateForSave(true)) return;
    this.busy = true;
    try {
      const draft = await this.printEngine.saveConfiguration(this.normalizedModel(), false, this.changeSummary || 'Validated before publish');
      if (draft) this.applySavedModel(draft);
      if (!this.model.RowID) throw new Error('Save the configuration before publishing.');
      const published = await this.printEngine.publishConfiguration(this.model.RowID, this.model.IsActive, this.changeSummary || 'Published from designer');
      if (published) this.applySavedModel(published);
      this.message = `Version ${this.model.PublishedVersionNo || this.model.VersionNo} published successfully.`;
      this.changeSummary = '';
      await Promise.all([this.refreshListOnly(), this.loadVersions()]);
    } catch (error: any) { this.error = error?.message || 'Unable to publish the template.'; }
    finally { this.busy = false; }
  }

  openDuplicate(): void {
    if (!this.model.RowID) { this.error = 'Save this configuration before duplicating it.'; return; }
    this.duplicateClientName = '';
    this.showDuplicatePanel = true;
  }

  async duplicate(): Promise<void> {
    if (!this.model.RowID || !this.duplicateClientName.trim()) { this.error = 'Enter the new client name.'; return; }
    this.busy = true;
    try {
      const value = await this.printEngine.duplicateConfiguration(this.model.RowID, this.duplicateClientName, this.model.ComponentName);
      this.showDuplicatePanel = false;
      await this.refreshListOnly();
      if (value?.RowID) await this.edit(value.RowID);
      this.message = 'Configuration duplicated as an unpublished draft.';
    } catch (error: any) { this.error = error?.message || 'Unable to duplicate the configuration.'; }
    finally { this.busy = false; }
  }

  async loadVersions(): Promise<void> {
    if (!this.model.RowID) { this.versions = []; return; }
    try { this.versions = await this.printEngine.getConfigurationVersions(this.model.RowID); }
    catch (error: any) { this.error = error?.message || 'Unable to load template versions.'; }
  }

  async restoreVersion(version: PrintTemplateVersion): Promise<void> {
    if (!this.model.RowID || !confirm(`Restore version ${version.VersionNo} as a new draft?`)) return;
    this.busy = true;
    try {
      const restored = await this.printEngine.restoreConfigurationVersion(this.model.RowID, version.VersionNo);
      if (restored) this.applySavedModel(restored);
      this.extractTemplateParts();
      this.updateMappings();
      this.updatePreview();
      await this.loadVersions();
      this.message = `Version ${version.VersionNo} restored as a new draft. Publish when ready.`;
    } catch (error: any) { this.error = error?.message || 'Unable to restore the selected version.'; }
    finally { this.busy = false; }
  }

  chooseImportFile(): void { this.importInput?.nativeElement.click(); }

  handleFileInput(event: Event): void {
    const input = event.target as HTMLInputElement;
    const file = input.files?.[0];
    if (file) this.importTemplate(file);
    input.value = '';
  }

  handleImportDrag(event: DragEvent): void { event.preventDefault(); this.draggingImport = true; }
  handleImportLeave(event: DragEvent): void { event.preventDefault(); this.draggingImport = false; }
  handleImportDrop(event: DragEvent): void {
    event.preventDefault();
    this.draggingImport = false;
    const file = event.dataTransfer?.files?.[0];
    if (file) this.importTemplate(file);
  }

  async importTemplate(file: File): Promise<void> {
    this.clearStatus();
    const isImage = /\.(png|jpe?g|webp)$/i.test(file.name) && (!file.type || /^image\/(png|jpeg|webp)$/i.test(file.type));
    const isPdf = /\.pdf$/i.test(file.name) && (!file.type || file.type === 'application/pdf');
    const maximumSize = isImage || isPdf ? 10 * 1024 * 1024 : 2 * 1024 * 1024;
    if (file.size > maximumSize) { this.error = `${isImage || isPdf ? 'Image and PDF' : 'HTML and CSS'} files cannot exceed ${isImage || isPdf ? '10' : '2'} MB.`; return; }
    if (!isImage && !isPdf && !/\.(html?|css|txt)$/i.test(file.name)) { this.error = 'Use an HTML, HTM, CSS, TXT, PDF, PNG, JPG, or WEBP template file.'; return; }
    this.importing = true;
    try {
      if (isImage) {
        this.importProgress = 'Reading image…';
        this.model.HTMLTemplate = await this.convertImageToEditableTemplate(file);
        this.extractTemplateParts();
        this.warning = 'OCR conversion is complete. Review detected text and table rules before publishing, then replace variable values with stored-procedure fields.';
      } else if (isPdf) {
        this.importProgress = 'Reading PDF structure…';
        this.model.HTMLTemplate = await this.convertPdfToEditableTemplate(file);
        this.extractTemplateParts();
        this.warning = 'PDF converted to editable text and lines. OCR and page layout may need corrections; map fields and review every page before publishing.';
      } else if (/\.css$/i.test(file.name)) {
        const content = await this.readFile(file);
        this.cssText = this.cleanCss(content);
        this.composeTemplateParts();
      } else {
        const content = await this.readFile(file);
        const sanitized = this.printEngine.sanitizeTemplate(content);
        this.model.HTMLTemplate = this.importStructureOnly ? this.removeImportedSampleData(sanitized) : sanitized;
        this.extractTemplateParts();
      }
      this.updateMappings();
      this.updatePreview();
      this.message = isImage || isPdf
        ? `${file.name} converted into editable HTML and CSS. ${this.importStructureOnly ? 'Review placeholders and remove any remaining sample data.' : 'The template contains sample document data; replace it before publishing.'}`
        : `${file.name} imported. Unsupported scripts and unsafe content were removed.`;
      this.activeStep = 'design';
      this.designerMode = 'visual';
      setTimeout(() => this.initializeDesigner());
    } catch (error: any) { this.error = error?.message || 'Unable to import the template file.'; }
    finally { this.importing = false; this.importProgress = ''; }
  }

  setDesignerMode(mode: 'visual' | 'code'): void {
    if (this.designerMode === 'visual') this.syncFromDesigner();
    this.designerMode = mode;
    if (mode === 'code') this.extractTemplateParts();
    else { this.composeTemplateParts(); setTimeout(() => this.initializeDesigner()); }
  }

  initializeDesigner(): void {
    if (!this.designerFrame) return;
    const frame = this.designerFrame.nativeElement;
    const documentValue = frame.contentDocument;
    if (!documentValue) return;
    this.syncingDesigner = true;
    this.selectedCell = null;
    this.tableDrag = undefined;
    documentValue.open();
    documentValue.write(this.printEngine.sanitizeTemplate(this.model.HTMLTemplate));
    documentValue.close();
    documentValue.designMode = 'on';
    documentValue.documentElement.style.overflow = 'hidden';
    if (documentValue.body) { documentValue.body.contentEditable = 'true'; documentValue.body.style.overflow = 'hidden'; }
    documentValue.addEventListener('input', () => { this.syncFromDesigner(); this.resizeDesignerFrame(); });
    documentValue.addEventListener('click', event => this.selectDesignerElement(event));
    this.enableTableDesigner(documentValue);
    this.enableSelectionOverlay(documentValue);
    this.enableFlowEditing(documentValue);
    this.ensureTableGaps(documentValue);
    documentValue.addEventListener('dragover', event => { event.preventDefault(); });
    documentValue.addEventListener('drop', event => this.handleDesignerDrop(event));
    this.syncingDesigner = false;
    this.selectedElement = null;
    this.selectedElementLabel = 'Nothing selected';
    this.undoStack = [this.model.HTMLTemplate || ''];
    this.redoStack = [];
    requestAnimationFrame(() => this.resizeDesignerFrame());
  }

  syncFromDesigner(): void {
    if (this.syncingDesigner || !this.designerFrame?.nativeElement.contentDocument) return;
    const documentValue = this.designerFrame.nativeElement.contentDocument;
    const printableRoot = documentValue.documentElement.cloneNode(true) as HTMLElement;
    printableRoot.style.removeProperty('overflow');
    printableRoot.style.removeProperty('cursor');
    printableRoot.querySelectorAll('[data-designer-ui]').forEach(node => node.remove());
    printableRoot.querySelectorAll('[data-designer-sel]').forEach(node => node.removeAttribute('data-designer-sel'));
    printableRoot.querySelector('body')?.style.removeProperty('overflow');
    this.model.HTMLTemplate = this.printEngine.sanitizeTemplate('<!doctype html>\n' + printableRoot.outerHTML);
    this.recordHistory();
    this.updateTemplateStats();
    this.updateMappings();
    this.updatePreview();
    this.resizeDesignerFrame();
    this.updateOverlay();
  }

  private resizeDesignerFrame(): void {
    const frame = this.designerFrame?.nativeElement;
    const documentValue = frame?.contentDocument;
    if (!frame || !documentValue) return;
    const pages = Array.from(documentValue.querySelectorAll<HTMLElement>('.ocr-page'));
    const width = Math.max(794, ...pages.map(page => page.getBoundingClientRect().width));
    frame.style.width = `${Math.ceil(width)}px`;
    frame.style.minWidth = frame.style.width;
    const height = Math.max(1125, documentValue.documentElement.scrollHeight, documentValue.body?.scrollHeight || 0);
    frame.style.height = `${height + 4}px`;
  }

  composeTemplateParts(): void {
    const template = `<!doctype html><html><head>${this.htmlHead}<style>${this.cleanCss(this.cssText)}</style></head><body>${this.bodyMarkup}</body></html>`;
    this.model.HTMLTemplate = this.printEngine.sanitizeTemplate(template);
    this.updateTemplateStats();
    this.updateMappings();
    this.updatePreview();
  }

  extractTemplateParts(): void {
    const parser = new DOMParser();
    const documentValue = parser.parseFromString(this.model.HTMLTemplate || '', 'text/html');
    this.cssText = Array.from(documentValue.querySelectorAll('style')).map(style => style.textContent || '').join('\n\n') || this.defaultCss();
    documentValue.querySelectorAll('style').forEach(style => style.remove());
    this.htmlHead = documentValue.head.innerHTML || '<meta charset="utf-8"><title>Print document</title>';
    this.bodyMarkup = documentValue.body.innerHTML || this.defaultBody();
    this.updateTemplateStats();
  }

  beginFieldDrag(event: DragEvent, result: PrintResultSetSchema, column: PrintResultColumn): void {
    event.dataTransfer?.setData('application/x-print-field', JSON.stringify({ result: result.Name, column: column.Name }));
    if (event.dataTransfer) event.dataTransfer.effectAllowed = 'copy';
  }

  beginBlockDrag(event: DragEvent, blockID: string): void {
    event.dataTransfer?.setData('application/x-print-block', blockID);
    if (event.dataTransfer) event.dataTransfer.effectAllowed = 'copy';
  }

  insertField(result: PrintResultSetSchema, column: PrintResultColumn): void {
    const token = `{{${this.resultAlias(result)}.${column.Name}}}`;
    const html = `<span class="print-field" data-binding="${this.escapeAttribute(token)}">${token}</span>`;
    if (this.replaceSelectedMappingSlot(html)) return;
    this.insertDesignerHtml(html);
  }

  private replaceSelectedMappingSlot(html: string): boolean {
    const selected = this.selectedElement?.closest?.('.mapping-slot') as HTMLElement | null;
    const importedText = this.selectedElement?.closest?.('.ocr-text') as HTMLElement | null;
    if (selected) {
      selected.insertAdjacentHTML('beforebegin', html);
      selected.remove();
    } else if (importedText) {
      importedText.innerHTML = html;
    } else return false;
    this.selectedElement = null;
    this.selectedElementLabel = 'Nothing selected';
    this.syncFromDesigner();
    this.message = 'The imported placeholder was mapped to the selected database field.';
    return true;
  }

  resultAlias(result: PrintResultSetSchema): string {
    const firstRow = this.resultRowsFor(result)[0] || {};
    const keyColumn = Object.keys(firstRow).find(column => column.toLowerCase() === 'keyvalue');
    const configuredAlias = keyColumn ? String(firstRow[keyColumn] || '').trim() : '';
    if (/^[A-Za-z][A-Za-z0-9_]{0,29}$/.test(configuredAlias)) return configuredAlias.toUpperCase();
    return result.Index >= 1 && result.Index <= 26 ? String.fromCharCode(64 + result.Index) : result.Name;
  }

  resultRole(result: PrintResultSetSchema): string {
    const alias = this.resultAlias(result);
    const roles: { [key: string]: string } = { A: 'Header', B: 'Details', C: 'Charges' };
    return this.resultRoleNames[result.Name]?.trim() || roles[alias] || `Additional section ${alias}`;
  }

  resultUsage(result: PrintResultSetSchema): string {
    return this.resultAlias(result) === 'A' ? 'Uses the first row once' : 'Repeats every returned row';
  }

  selectableColumns(result: PrintResultSetSchema): PrintResultColumn[] {
    return result.Columns.filter(column => column.Name.toLowerCase() !== 'keyvalue');
  }

  toggleField(result: PrintResultSetSchema, column: PrintResultColumn): void {
    const key = this.fieldKey(result.Name, column.Name);
    this.selectedFields[key] = !this.selectedFields[key];
  }

  isFieldSelected(result: PrintResultSetSchema, column: PrintResultColumn): boolean {
    return !!this.selectedFields[this.fieldKey(result.Name, column.Name)];
  }

  selectedFieldCount(result: PrintResultSetSchema): number {
    return this.selectableColumns(result).filter(column => this.isFieldSelected(result, column)).length;
  }

  insertSelectedTable(result: PrintResultSetSchema): void {
    const columns = result.Columns.filter(column => this.isFieldSelected(result, column));
    if (!columns.length) { this.error = `Select at least one ${result.Name} field for the table.`; return; }
    if (this.resultAlias(result) === 'A') { this.insertHeaderFields(result, columns); return; }
    const alias = this.resultAlias(result);
    const headings = columns.map(column => `<th>${this.humanize(column.Name)}</th>`).join('');
    const cells = columns.map(column => `<td>{{${alias}.${column.Name}}}</td>`).join('');
    const html = `<section class="print-section" data-result-set="${alias}"><h2>${this.resultRole(result)}</h2><table class="print-data-table"><thead><tr>${headings}</tr></thead><tbody><tr>${cells}</tr></tbody></table></section>`;
    this.insertDesignerHtml(html);
  }

  addResultSection(result: PrintResultSetSchema): void {
    const columns = result.Columns.filter(column => this.isFieldSelected(result, column));
    const selected = columns.length ? columns : this.selectableColumns(result);
    if (!selected.length) { this.error = `${this.resultAlias(result)} returned no columns.`; return; }
    if (this.resultAlias(result) === 'A') this.insertHeaderFields(result, selected);
    else {
      selected.forEach(column => this.selectedFields[this.fieldKey(result.Name, column.Name)] = true);
      this.insertSelectedTable(result);
    }
  }

  private insertHeaderFields(result: PrintResultSetSchema, columns: PrintResultColumn[]): void {
    const alias = this.resultAlias(result);
    const items = columns.map(column => `<div><strong>${this.humanize(column.Name)}</strong><span>{{${alias}.${column.Name}}}</span></div>`).join('');
    this.insertDesignerHtml(`<section class="print-section print-header-data" data-result-set="${alias}"><h2>${this.resultRole(result)}</h2><div class="print-details">${items}</div></section>`);
  }

  insertBlock(blockID: string): void {
    const result = this.schema[0];
    const block: { [key: string]: string } = {
      header: '<header class="print-header"><h1>Document title</h1><p>Company name and address</p></header>',
      section: '<section class="print-section"><h2>Section title</h2><div class="print-details"><div><strong>Label</strong><span>Value</span></div><div><strong>Label</strong><span>Value</span></div></div></section>',
      text: '<p class="print-text">Type your text here.</p>',
      spacer: '<div class="print-spacer" style="height:24px"></div>',
      pagebreak: '<div class="print-page-break" style="break-before:page;page-break-before:always"></div>',
      footer: '<footer class="print-signatures"><div>Prepared by</div><div>Checked by</div><div>Authorised by</div></footer>',
      table: result ? '' : '<section class="print-section"><h2>Data table</h2><table><thead><tr><th>Column</th></tr></thead><tbody><tr><td>Value</td></tr></tbody></table></section>'
    };
    if (blockID === 'table' && result) {
      if (!this.selectedFieldCount(result)) this.selectableColumns(result).slice(0, 4).forEach(column => this.selectedFields[this.fieldKey(result.Name, column.Name)] = true);
      this.insertSelectedTable(result);
      return;
    }
    this.insertDesignerHtml(block[blockID] || block['text']);
  }

  execDesignerCommand(command: string, value?: string): void {
    const documentValue = this.designerFrame?.nativeElement.contentDocument;
    if (!documentValue) return;
    documentValue.execCommand(command, false, value);
    this.syncFromDesigner();
  }

  applySelectedStyle(): void {
    if (!this.selectedElement) { this.warning = 'Select an element in the visual canvas first.'; return; }
    this.selectedElement.style.fontSize = this.selectedStyle.fontSize;
    this.selectedElement.style.color = this.selectedStyle.color;
    this.selectedElement.style.backgroundColor = this.selectedStyle.backgroundColor;
    this.selectedElement.style.textAlign = this.selectedStyle.textAlign as any;
    this.selectedElement.style.padding = this.selectedStyle.padding;
    this.selectedElement.style.left = this.selectedStyle.left;
    this.selectedElement.style.top = this.selectedStyle.top;
    this.selectedElement.style.width = this.selectedStyle.width;
    this.selectedElement.style.height = this.selectedStyle.height;
    this.selectedElement.style.fontWeight = this.selectedStyle.fontWeight;
    this.selectedElement.style.border = this.selectedStyle.border;
    this.syncFromDesigner();
  }

  selectedCell: HTMLTableCellElement | null = null;
  private tableDrag?: { kind: 'column' | 'table' | 'row'; table: HTMLTableElement; index: number; startX: number; startY?: number; row?: HTMLTableRowElement; size: number; startPercent?: number; widths?: number[] };

  private markSelectedCell(cell: HTMLTableCellElement | null): void {
    this.selectedCell?.removeAttribute('data-designer-sel');
    this.selectedCell = cell;
    cell?.setAttribute('data-designer-sel', '1');
  }

  private enableTableDesigner(documentValue: Document): void {
    const style = documentValue.createElement('style');
    style.setAttribute('data-designer-ui', '1');
    style.textContent = '[data-designer-sel]{outline:2px solid #1570ef!important;outline-offset:-2px}';
    documentValue.head.appendChild(style);

    const hit = (event: MouseEvent): { kind: 'column' | 'table' | 'row'; table: HTMLTableElement; cell: HTMLTableCellElement; index: number } | null => {
      const cell = (event.target as HTMLElement | null)?.closest?.('td,th') as HTMLTableCellElement | null;
      const table = cell?.closest('table') as HTMLTableElement | null;
      if (!cell || !table) return null;
      const rect = cell.getBoundingClientRect();
      const columns = this.columnCount(table);
      const last = cell.cellIndex >= columns - 1;
      if (rect.right - event.clientX <= 5) return last ? { kind: 'table', table, cell, index: 0 } : { kind: 'column', table, cell, index: cell.cellIndex };
      if (event.clientX - rect.left <= 5 && cell.cellIndex > 0) return { kind: 'column', table, cell, index: cell.cellIndex - 1 };
      if (rect.bottom - event.clientY <= 4) return { kind: 'row', table, cell, index: 0 };
      return null;
    };

    documentValue.addEventListener('mousemove', event => {
      const drag = this.tableDrag;
      if (drag) {
        if (drag.kind === 'column') {
          const minimum = 4;
          const delta = Math.max(minimum - drag.widths![drag.index], Math.min(drag.widths![drag.index + 1] - minimum, ((event.clientX - drag.startX) / drag.size) * 100));
          const columns = this.ensureColgroup(drag.table);
          columns[drag.index].style.width = `${(drag.widths![drag.index] + delta).toFixed(2)}%`;
          columns[drag.index + 1].style.width = `${(drag.widths![drag.index + 1] - delta).toFixed(2)}%`;
        } else if (drag.kind === 'table') {
          const percent = Math.max(15, Math.min(100, drag.startPercent! * (drag.size + event.clientX - drag.startX) / drag.size));
          drag.table.style.width = `${percent.toFixed(1)}%`;
        } else {
          const height = Math.max(14, Math.round(drag.size + event.clientY - drag.startY!));
          this.setRowHeight(drag.row!, height);
        }
        return;
      }
      const target = hit(event);
      documentValue.documentElement.style.cursor = !target ? '' : target.kind === 'row' ? 'row-resize' : 'col-resize';
    });
    documentValue.addEventListener('mousedown', event => {
      const target = hit(event);
      if (!target) return;
      event.preventDefault();
      const columns = this.ensureColgroup(target.table);
      const tableRect = target.table.getBoundingClientRect();
      const parentWidth = Math.max(1, (target.table.parentElement || documentValue.body).getBoundingClientRect().width);
      const row = target.cell.parentElement as HTMLTableRowElement;
      this.tableDrag = {
        kind: target.kind, table: target.table, index: target.index, startX: event.clientX, startY: event.clientY, row,
        size: target.kind === 'row' ? row.getBoundingClientRect().height : Math.max(1, tableRect.width),
        startPercent: parseFloat(target.table.style.width) || (tableRect.width / parentWidth) * 100,
        widths: columns.map(column => parseFloat(column.style.width) || 0)
      };
    });
    documentValue.addEventListener('mouseup', () => {
      if (!this.tableDrag) return;
      this.tableDrag = undefined;
      documentValue.documentElement.style.cursor = '';
      this.refreshTableInfo();
      this.syncFromDesigner();
    });
  }

  private undoStack: string[] = [];
  private redoStack: string[] = [];
  private lastHistoryAt = 0;
  private overlayDrag?: { mode: string; startX: number; startY: number; target: HTMLElement; left: number; top: number; width: number; height: number; parentWidth: number };

  get canUndo(): boolean { return this.undoStack.length > 1; }
  get canRedo(): boolean { return this.redoStack.length > 0; }

  private recordHistory(): void {
    const html = this.model.HTMLTemplate || '';
    if (this.undoStack[this.undoStack.length - 1] === html) return;
    const now = Date.now();
    if (this.undoStack.length > 1 && now - this.lastHistoryAt < 600) this.undoStack[this.undoStack.length - 1] = html;
    else this.undoStack.push(html);
    if (this.undoStack.length > 60) this.undoStack.shift();
    this.redoStack = [];
    this.lastHistoryAt = now;
  }

  undo(): void {
    if (!this.canUndo) return;
    this.redoStack.push(this.undoStack.pop() as string);
    this.restoreHistory();
  }

  redo(): void {
    if (!this.canRedo) return;
    this.undoStack.push(this.redoStack.pop() as string);
    this.restoreHistory();
  }

  private restoreHistory(): void {
    this.model.HTMLTemplate = this.undoStack[this.undoStack.length - 1];
    const keepUndo = this.undoStack.slice();
    const keepRedo = this.redoStack.slice();
    this.initializeDesigner();
    this.undoStack = keepUndo;
    this.redoStack = keepRedo;
    this.updateTemplateStats();
    this.updateMappings();
    this.updatePreview();
  }

  private overlayTarget(): HTMLElement | null {
    const element = this.selectedElement;
    const documentValue = this.designerFrame?.nativeElement.contentDocument;
    if (!element || !documentValue || !element.isConnected || element.ownerDocument !== documentValue) return null;
    const target = (element.closest('table') as HTMLElement | null) || element;
    return target === documentValue.body || target === documentValue.documentElement ? null : target;
  }

  private updateOverlay(): void {
    const documentValue = this.designerFrame?.nativeElement.contentDocument;
    if (!documentValue) return;
    let box = documentValue.getElementById('designer-overlay');
    const target = this.overlayTarget();
    if (!target) { box?.remove(); return; }
    if (!box) {
      box = documentValue.createElement('div');
      box.id = 'designer-overlay';
      box.setAttribute('data-designer-ui', '1');
      box.contentEditable = 'false';
      box.innerHTML =
        '<div class="dz-bar">' +
        '<button type="button" data-dz="move" title="Drag to move (hold Shift to snap, Alt+Arrow keys to nudge)">✥ Move</button><i class="sep"></i>' +
        '<button type="button" data-dz="fontDown" title="Smaller text">A−</button><button type="button" data-dz="fontUp" title="Bigger text">A+</button><i class="sep"></i>' +
        '<button type="button" data-dz="left" title="Align left">⇤</button><button type="button" data-dz="center" title="Align center">↔</button><button type="button" data-dz="right" title="Align right">⇥</button><i class="sep"></i>' +
        '<button type="button" data-dz="up" title="Move up in page">▲</button><button type="button" data-dz="down" title="Move down in page">▼</button><i class="sep"></i>' +
        '<button type="button" data-dz="dup" title="Duplicate">⧉</button><button type="button" data-dz="reset" title="Reset moved position">↺</button><button type="button" data-dz="del" class="danger" title="Delete">🗑</button></div>' +
        '<span class="dz-h" data-dz="w" style="right:-6px;top:calc(50% - 5px);cursor:ew-resize"></span>' +
        '<span class="dz-h" data-dz="h" style="bottom:-6px;left:calc(50% - 5px);cursor:ns-resize"></span>' +
        '<span class="dz-h" data-dz="wh" style="right:-6px;bottom:-6px;cursor:nwse-resize"></span>' +
        '<span class="dz-tag"></span>';
      documentValue.documentElement.appendChild(box);
    }
    const rect = target.getBoundingClientRect();
    box.style.cssText = `position:fixed;left:${rect.left}px;top:${rect.top}px;width:${rect.width}px;height:${rect.height}px;pointer-events:none;outline:2px solid #1570ef;z-index:2147483000;user-select:none;-webkit-user-select:none`;
    const bar = box.querySelector('.dz-bar') as HTMLElement;
    bar.style.top = rect.top < 44 ? `${rect.height + 26}px` : '-38px';
    (box.querySelector('.dz-tag') as HTMLElement).textContent = `${target.tagName.toLowerCase()} · ${Math.round(rect.width)} × ${Math.round(rect.height)}`;
  }

  private enableSelectionOverlay(documentValue: Document): void {
    const style = documentValue.createElement('style');
    style.setAttribute('data-designer-ui', '1');
    style.textContent =
      '.dz-bar{position:absolute;left:0;display:flex;align-items:center;gap:2px;background:#101828;border-radius:8px;padding:3px;pointer-events:auto;box-shadow:0 4px 12px rgba(16,24,40,.3);white-space:nowrap}' +
      '.dz-bar button{all:unset;display:inline-block;cursor:pointer;color:#fff;padding:3px 7px;border-radius:5px;font:12px Arial,sans-serif;line-height:1.2}' +
      '.dz-bar button:hover{background:#1570ef}.dz-bar button[data-dz=move]{cursor:move}.dz-bar .danger:hover{background:#d92d20}' +
      '.dz-bar .sep{display:inline-block;width:1px;height:16px;background:#475467;margin:0 3px}' +
      '.dz-h{position:absolute;width:10px;height:10px;background:#fff;border:2px solid #1570ef;border-radius:3px;pointer-events:auto}' +
      '.dz-tag{position:absolute;right:0;bottom:-20px;font:11px Arial,sans-serif;background:#1570ef;color:#fff;padding:1px 6px;border-radius:4px;white-space:nowrap}';
    documentValue.head.appendChild(style);

    documentValue.addEventListener('mousedown', event => {
      const control = (event.target as HTMLElement | null)?.closest?.('[data-dz]') as HTMLElement | null;
      if (!control) return;
      event.preventDefault();
      event.stopImmediatePropagation();
      const target = this.overlayTarget();
      if (!target) return;
      const action = control.dataset['dz'] as string;
      if (['move', 'w', 'h', 'wh'].includes(action)) {
        const rect = target.getBoundingClientRect();
        this.overlayDrag = {
          mode: action, startX: event.clientX, startY: event.clientY, target,
          left: parseFloat(target.style.left) || 0, top: parseFloat(target.style.top) || 0,
          width: rect.width, height: rect.height,
          parentWidth: Math.max(1, (target.parentElement || documentValue.body).getBoundingClientRect().width)
        };
      } else this.runOverlayAction(action, target);
    }, true);

    documentValue.addEventListener('mousemove', event => {
      const drag = this.overlayDrag;
      if (!drag) return;
      const snap = (value: number) => event.shiftKey ? Math.round(value / 8) * 8 : Math.round(value);
      const dx = event.clientX - drag.startX;
      const dy = event.clientY - drag.startY;
      const target = drag.target;
      if (drag.mode === 'move') {
        if (documentValue.defaultView?.getComputedStyle(target).position === 'static') target.style.position = 'relative';
        target.style.left = `${snap(drag.left + dx)}px`;
        target.style.top = `${snap(drag.top + dy)}px`;
      } else {
        if (drag.mode !== 'h') {
          if (target.tagName === 'TABLE') {
            this.ensureColgroup(target as HTMLTableElement);
            target.style.width = `${Math.max(15, Math.min(100, ((drag.width + dx) / drag.parentWidth) * 100)).toFixed(1)}%`;
          } else {
            if (documentValue.defaultView?.getComputedStyle(target).display === 'inline') target.style.display = 'inline-block';
            target.style.width = `${Math.max(20, snap(drag.width + dx))}px`;
          }
        }
        if (drag.mode !== 'w') target.style.height = `${Math.max(14, snap(drag.height + dy))}px`;
      }
      this.updateOverlay();
    });

    documentValue.addEventListener('mouseup', () => {
      if (!this.overlayDrag) return;
      const target = this.overlayDrag.target;
      this.overlayDrag = undefined;
      this.syncFromDesigner();
      this.selectedElement = target;
      this.selectDesignerElement({ target } as unknown as Event);
    });

    documentValue.addEventListener('keydown', event => {
      const key = event.key.toLowerCase();
      if ((event.ctrlKey || event.metaKey) && (key === 'z' || key === 'y')) {
        event.preventDefault();
        if (key === 'y' || event.shiftKey) this.redo(); else this.undo();
        return;
      }
      const target = this.overlayTarget();
      if (!target) return;
      if (event.key === 'Escape') { this.selectedElement = null; this.markSelectedCell(null); this.selectedElementLabel = 'Nothing selected'; this.updateOverlay(); return; }
      if (!event.altKey || !event.key.startsWith('Arrow')) return;
      event.preventDefault();
      const step = event.shiftKey ? 10 : 1;
      if (documentValue.defaultView?.getComputedStyle(target).position === 'static') target.style.position = 'relative';
      const left = parseFloat(target.style.left) || 0;
      const top = parseFloat(target.style.top) || 0;
      if (event.key === 'ArrowLeft') target.style.left = `${left - step}px`;
      if (event.key === 'ArrowRight') target.style.left = `${left + step}px`;
      if (event.key === 'ArrowUp') target.style.top = `${top - step}px`;
      if (event.key === 'ArrowDown') target.style.top = `${top + step}px`;
      this.syncFromDesigner();
    });
  }

  private runOverlayAction(action: string, target: HTMLElement): void {
    const view = target.ownerDocument.defaultView as Window;
    switch (action) {
      case 'fontUp':
      case 'fontDown': {
        const current = parseFloat(view.getComputedStyle(target).fontSize) || 12;
        target.style.fontSize = `${Math.max(6, current + (action === 'fontUp' ? 1 : -1))}px`;
        break;
      }
      case 'left':
      case 'center':
      case 'right': target.style.textAlign = action; break;
      case 'up': {
        const previous = target.previousElementSibling;
        if (previous) target.parentElement?.insertBefore(target, previous);
        break;
      }
      case 'down': target.nextElementSibling?.after(target); break;
      case 'dup': {
        const copy = target.cloneNode(true) as HTMLElement;
        copy.querySelectorAll('[data-designer-sel]').forEach(node => node.removeAttribute('data-designer-sel'));
        target.after(copy);
        this.markSelectedCell(null);
        this.selectedElement = copy;
        break;
      }
      case 'reset':
        target.style.removeProperty('left');
        target.style.removeProperty('top');
        target.style.removeProperty('position');
        break;
      case 'del':
        this.markSelectedCell(null);
        target.remove();
        this.selectedElement = null;
        this.selectedElementLabel = 'Nothing selected';
        break;
    }
    this.ensureTableGaps(target.ownerDocument);
    this.syncFromDesigner();
    this.updateOverlay();
  }

  private setCaret(node: Node, atStart = true): void {
    const documentValue = node.ownerDocument as Document;
    const range = documentValue.createRange();
    range.selectNodeContents(node);
    range.collapse(atStart);
    const selection = documentValue.getSelection();
    selection?.removeAllRanges();
    selection?.addRange(range);
  }

  private newGap(documentValue: Document): HTMLElement {
    const gap = documentValue.createElement('p');
    gap.innerHTML = '<br>';
    return gap;
  }

  // Guarantees an editable line after every table so the cursor can always go below it.
  private ensureTableGaps(documentValue: Document): void {
    documentValue.querySelectorAll('table').forEach(table => {
      const holder = table.parentElement?.classList.contains('print-section') && table.parentElement.lastElementChild === table ? table.parentElement : table;
      const next = holder.nextElementSibling;
      if (!next || next.tagName === 'TABLE' || next.classList.contains('print-section')) holder.after(this.newGap(documentValue));
    });
    const last = documentValue.body?.lastElementChild;
    if (documentValue.body && (!last || last.tagName === 'TABLE' || last.classList.contains('print-section'))) documentValue.body.appendChild(this.newGap(documentValue));
  }

  private enableFlowEditing(documentValue: Document): void {
    // Clicking the empty page area below the content puts the cursor on a fresh line at the end.
    documentValue.addEventListener('click', event => {
      const target = event.target as HTMLElement;
      if (target.tagName !== 'HTML' && target !== documentValue.body) return;
      const body = documentValue.body;
      let last = body.lastElementChild as HTMLElement | null;
      if (!last || last.tagName === 'TABLE' || last.classList.contains('print-section') || (last.textContent || '').trim()) {
        last = this.newGap(documentValue);
        body.appendChild(last);
        this.syncFromDesigner();
      }
      this.setCaret(last);
    });

    documentValue.addEventListener('keydown', event => {
      if (event.key !== 'Enter' || event.shiftKey) return;
      const node = documentValue.getSelection()?.anchorNode;
      const cell = (node instanceof Element ? node : node?.parentElement)?.closest('td,th') as HTMLTableCellElement | null;
      if (!cell) return;
      // Enter inside a table cell moves down like a spreadsheet instead of growing the row.
      event.preventDefault();
      const table = cell.closest('table') as HTMLTableElement;
      const row = cell.parentElement as HTMLTableRowElement;
      const nextRow = table.rows[row.rowIndex + 1];
      if (nextRow && nextRow.cells[cell.cellIndex]) { this.setCaret(nextRow.cells[cell.cellIndex]); return; }
      this.ensureTableGaps(documentValue);
      const holder = table.parentElement?.classList.contains('print-section') && table.parentElement.lastElementChild === table ? table.parentElement : table;
      let after = holder.nextElementSibling as HTMLElement | null;
      if (!after) { after = this.newGap(documentValue); holder.after(after); }
      this.setCaret(after);
      this.syncFromDesigner();
    });
  }

  private setRowHeight(row: HTMLTableRowElement, height: number): void {
    row.style.height = `${height}px`;
    Array.from(row.cells).forEach(cell => cell.style.height = `${height}px`);
  }

  tableWidthPercent = '';
  rowHeightPx = '';

  refreshTableInfo(): void {
    const table = this.selectedCell?.closest('table') as HTMLTableElement | null;
    const row = this.selectedCell?.parentElement as HTMLTableRowElement | null;
    const parentWidth = Math.max(1, (table?.parentElement || table?.ownerDocument.body)?.getBoundingClientRect().width || 1);
    this.tableWidthPercent = table ? String(Math.round(parseFloat(table.style.width) || (table.getBoundingClientRect().width / parentWidth) * 100)) : '';
    this.rowHeightPx = row ? String(Math.round(row.getBoundingClientRect().height)) : '';
  }

  setTableWidth(value: string | number): void {
    const table = this.selectedCell?.closest('table') as HTMLTableElement | null;
    const percent = Math.max(15, Math.min(100, Number(value)));
    if (!table || !Number.isFinite(percent)) return;
    this.ensureColgroup(table);
    table.style.width = `${percent}%`;
    this.refreshTableInfo();
    this.syncFromDesigner();
  }

  setTableAlign(align: 'left' | 'center' | 'right'): void {
    const table = this.selectedCell?.closest('table') as HTMLTableElement | null;
    if (!table) return;
    table.style.marginLeft = align === 'left' ? '0' : 'auto';
    table.style.marginRight = align === 'right' ? '0' : 'auto';
    this.syncFromDesigner();
  }

  setSelectedRowHeight(value: string | number): void {
    const row = this.selectedCell?.parentElement as HTMLTableRowElement | null;
    const height = Number(value);
    if (!row || !Number.isFinite(height) || height < 14) return;
    this.setRowHeight(row, Math.round(height));
    this.refreshTableInfo();
    this.syncFromDesigner();
  }

  setCellAlign(align: 'left' | 'center' | 'right'): void {
    const cell = this.selectedCell;
    const table = cell?.closest('table') as HTMLTableElement | null;
    if (!cell || !table) return;
    Array.from(table.rows).forEach(row => { const item = row.cells[cell.cellIndex] as HTMLElement | undefined; if (item) item.style.textAlign = align; });
    this.syncFromDesigner();
  }

  private columnCount(table: HTMLTableElement): number {
    return Math.max(0, ...Array.from(table.rows).map(row => row.cells.length));
  }

  // Builds a colgroup with percent widths so columns can be resized and stay proportional.
  private ensureColgroup(table: HTMLTableElement): HTMLTableColElement[] {
    const count = this.columnCount(table);
    let group = table.querySelector(':scope > colgroup') as HTMLTableColElement | null;
    const existing = group ? Array.from(group.querySelectorAll('col')) as HTMLTableColElement[] : [];
    if (group && existing.length === count && existing.every(column => column.style.width.endsWith('%'))) return existing;
    const measured = Array.from(table.rows[0]?.cells || []).map(cell => cell.getBoundingClientRect().width);
    const total = measured.reduce((sum, width) => sum + width, 0) || 1;
    group?.remove();
    group = table.ownerDocument.createElement('colgroup') as HTMLTableColElement;
    const columns: HTMLTableColElement[] = [];
    for (let index = 0; index < count; index++) {
      const column = table.ownerDocument.createElement('col');
      column.style.width = `${(((measured[index] || total / count) / total) * 100).toFixed(2)}%`;
      group.appendChild(column);
      columns.push(column);
    }
    table.insertBefore(group, table.firstChild);
    if (!table.style.width) table.style.width = '100%';
    table.style.tableLayout = 'fixed';
    return columns;
  }

  addTableColumn(after: boolean): void {
    const cell = this.selectedCell;
    const table = cell?.closest('table') as HTMLTableElement | null;
    if (!cell || !table) return;
    const columns = this.ensureColgroup(table);
    const position = cell.cellIndex + (after ? 1 : 0);
    Array.from(table.rows).forEach(row => {
      const header = row.cells[0]?.tagName === 'TH';
      const created = table.ownerDocument.createElement(header ? 'th' : 'td');
      created.innerHTML = header ? 'Column' : '&nbsp;';
      const style = (row.cells[Math.min(cell.cellIndex, row.cells.length - 1)] as HTMLElement | undefined)?.getAttribute('style');
      if (style) created.setAttribute('style', style.replace(/width:[^;]+;?/i, ''));
      row.insertBefore(created, row.cells[position] || null);
    });
    const share = 100 / (columns.length + 1);
    columns.forEach(column => column.style.width = `${(parseFloat(column.style.width) * (1 - share / 100)).toFixed(2)}%`);
    const added = table.ownerDocument.createElement('col');
    added.style.width = `${share.toFixed(2)}%`;
    columns[0].parentElement!.insertBefore(added, columns[0].parentElement!.children[position] || null);
    this.markSelectedCell(table.rows[cell.parentElement ? (cell.parentElement as HTMLTableRowElement).rowIndex : 0].cells[position] as HTMLTableCellElement);
    this.syncFromDesigner();
  }

  deleteTableColumn(): void {
    const cell = this.selectedCell;
    const table = cell?.closest('table') as HTMLTableElement | null;
    if (!cell || !table) return;
    if (this.columnCount(table) <= 1) { this.deleteTable(); return; }
    const index = cell.cellIndex;
    const rowIndex = (cell.parentElement as HTMLTableRowElement).rowIndex;
    Array.from(table.rows).forEach(row => row.cells[index]?.remove());
    table.querySelectorAll(':scope > colgroup')[0]?.children[index]?.remove();
    const group = table.querySelector(':scope > colgroup');
    if (group) {
      const columns = Array.from(group.children) as HTMLTableColElement[];
      const total = columns.reduce((sum, column) => sum + (parseFloat(column.style.width) || 0), 0) || 1;
      columns.forEach(column => column.style.width = `${(((parseFloat(column.style.width) || 0) / total) * 100).toFixed(2)}%`);
    }
    this.markSelectedCell((table.rows[rowIndex]?.cells[Math.min(index, this.columnCount(table) - 1)] as HTMLTableCellElement) || null);
    this.syncFromDesigner();
  }

  moveTableColumn(direction: -1 | 1): void {
    const cell = this.selectedCell;
    const table = cell?.closest('table') as HTMLTableElement | null;
    if (!cell || !table) return;
    const index = cell.cellIndex;
    const target = index + direction;
    if (target < 0 || target >= this.columnCount(table)) return;
    Array.from(table.rows).forEach(row => {
      const current = row.cells[index];
      const other = row.cells[target];
      if (!current || !other) return;
      if (direction < 0) row.insertBefore(current, other); else row.insertBefore(other, current);
    });
    const group = table.querySelector(':scope > colgroup');
    if (group) {
      const current = group.children[index];
      const other = group.children[target];
      if (current && other) { if (direction < 0) group.insertBefore(current, other); else group.insertBefore(other, current); }
    }
    this.syncFromDesigner();
  }

  addTableRow(): void {
    const row = this.selectedCell?.parentElement as HTMLTableRowElement | null;
    if (!row) return;
    const clone = row.cloneNode(true) as HTMLTableRowElement;
    Array.from(clone.cells).forEach(cell => { if (cell.tagName !== 'TH') cell.innerHTML = '&nbsp;'; });
    row.parentElement!.insertBefore(clone, row.nextSibling);
    this.syncFromDesigner();
  }

  deleteTableRow(): void {
    const row = this.selectedCell?.parentElement as HTMLTableRowElement | null;
    const table = row?.closest('table') as HTMLTableElement | null;
    if (!row || !table) return;
    if (table.rows.length <= 1) { this.deleteTable(); return; }
    this.markSelectedCell(null);
    row.remove();
    this.syncFromDesigner();
  }

  deleteTable(): void {
    const table = this.selectedCell?.closest('table');
    if (!table) return;
    const section = table.parentElement?.classList.contains('print-section') && table.parentElement.children.length <= 2 ? table.parentElement : table;
    this.markSelectedCell(null);
    section.remove();
    this.selectedElement = null;
    this.selectedElementLabel = 'Nothing selected';
    this.syncFromDesigner();
  }

  deleteSelectedElement(): void {
    if (!this.selectedElement) return;
    this.selectedElement.remove();
    this.selectedElement = null;
    this.selectedElementLabel = 'Nothing selected';
    this.syncFromDesigner();
  }

  updatePreview(): void {
    if (!this.viewReady) return;
    cancelAnimationFrame(this.previewRenderHandle);
    this.previewRenderHandle = requestAnimationFrame(() => {
      const documentValue = this.printEngine.render(this.model.HTMLTemplate || '', this.previewContext);
      if (this.previewFrame) {
        const frame = this.previewFrame.nativeElement;
        frame.onload = () => {
          const pages = Array.from(frame.contentDocument?.querySelectorAll<HTMLElement>('.ocr-page') || []);
          if (pages.length) {
            const width = Math.max(...pages.map(page => page.getBoundingClientRect().width));
            frame.style.width = `${Math.ceil(width)}px`;
            frame.style.minWidth = frame.style.width;
          } else {
            frame.style.width = '';
            frame.style.minWidth = '';
          }
        };
        frame.srcdoc = documentValue;
      }
    });
  }

  updateMappings(): void {
    const template = this.model.HTMLTemplate || '';
    const ranges: Array<{ start: number; end: number; result: string }> = [];
    const loopPattern = /{{#each(?:Distinct)?\s+((?:Result\d+)|[A-Z][A-Z0-9_]{0,29})(?:\s+["'][^"']+["'])?\s*}}[\s\S]*?{{\/each(?:Distinct)?}}/gi;
    let loopMatch: RegExpExecArray | null;
    while ((loopMatch = loopPattern.exec(template))) ranges.push({ start: loopMatch.index, end: loopMatch.index + loopMatch[0].length, result: loopMatch[1] });

    const discovered: { [key: string]: TemplateMapping } = {};
    const tokenPattern = /{{\s*([^{}]+?)\s*}}/g;
    let match: RegExpExecArray | null;
    while ((match = tokenPattern.exec(template))) {
      const raw = match[1].trim();
      if (!raw || raw.startsWith('#') || raw.startsWith('/')) continue;
      const parsed = this.parseBindingToken(raw);
      if (!parsed) continue;
      const loop = ranges.find(range => match!.index >= range.start && match!.index <= range.end);
      const resolved = this.resolveMapping(parsed.path, loop?.result || '');
      const key = `${raw}|${resolved.result}|${resolved.column}|${resolved.status}`;
      if (!discovered[key]) discovered[key] = {
        Token: `{{${raw}}}`, ResultSet: resolved.result, Column: resolved.column,
        Status: resolved.status, Message: resolved.message, Occurrences: 0
      };
      discovered[key].Occurrences++;
    }
    this.mappings = Object.keys(discovered).map(key => discovered[key]);
    this.updateTemplateStats();
  }

  mappingCount(status: string): number { return this.mappings.filter(mapping => mapping.Status === status).length; }
  templateSize(): string { return (this.model.HTMLTemplate || '').length.toLocaleString() + ' characters'; }
  resultRowsFor(result: PrintResultSetSchema): any[] { return this.resultRows[result.Name] || []; }
  objectKeys(value: any): string[] { return value ? Object.keys(value).filter(key => key.toLowerCase() !== 'keyvalue') : []; }
  filteredConfigurations(): any[] {
    const query = this.configurationSearch.trim().toLowerCase();
    if (!query) return this.configurations;
    return this.configurations.filter(item =>
      [item.ComponentName, item.ComponentID, item.ClientName]
        .some(value => String(value || '').toLowerCase().includes(query)));
  }

  @HostListener('document:keydown.control.s', ['$event'])
  onSaveShortcut(event: KeyboardEvent): void { event.preventDefault(); this.saveDraft(); }

  private prepareTemplateForSave(requireData: boolean): boolean {
    this.clearStatus();
    if (this.designerMode === 'visual') this.syncFromDesigner(); else this.composeTemplateParts();
    this.model.HTMLTemplate = this.printEngine.sanitizeTemplate(this.model.HTMLTemplate);
    this.updateMappings();
    if (!this.model.ComponentID?.trim() || !this.model.ComponentName?.trim() || !this.model.ClientName?.trim() || !this.model.SPUsed?.trim()) {
      this.error = 'Component ID, component name, client name, and stored procedure are required.';
      this.activeStep = 'setup';
      return false;
    }
    if (!this.model.HTMLTemplate?.trim()) { this.error = 'Import or design an HTML template before saving.'; return false; }
    if (requireData && !this.schema.length) {
      this.error = 'Run “Load fields & sample data” before publishing so mappings can be validated.';
      this.activeStep = 'data';
      return false;
    }
    if (requireData && this.mappingCount('missing') > 0) {
      this.error = `${this.mappingCount('missing')} template binding(s) do not exist in the stored-procedure results.`;
      this.activeStep = 'design';
      return false;
    }
    return true;
  }

  private normalizedModel(): PrintConfiguration {
    return {
      ...this.model,
      ComponentID: this.model.ComponentID.trim().toUpperCase(),
      ComponentName: this.model.ComponentName.trim(),
      ClientName: this.model.ClientName.trim().toUpperCase(),
      SPUsed: this.model.SPUsed.trim(),
      BranchRowID: this.nullableNumber(this.model.BranchRowID),
      HTMLTemplate: this.printEngine.sanitizeTemplate(this.model.HTMLTemplate)
    };
  }

  private applySavedModel(saved: PrintConfiguration): void {
    this.model = {
      ...this.model, ...saved,
      BranchRowID: this.nullableNumber(saved.BranchRowID),
      IsActive: this.toBoolean(saved.IsActive),
      IsDraft: this.toBoolean(saved.IsDraft)
    };
  }

  private async refreshListOnly(): Promise<void> { this.configurations = await this.printEngine.getConfigurationList(); }

  private parseParameters(showError: boolean): any {
    try {
      const parsed = JSON.parse(this.sampleParameters || '{}');
      if (!parsed || Array.isArray(parsed) || typeof parsed !== 'object') throw new Error();
      return parsed;
    } catch {
      if (showError) this.error = 'Stored-procedure parameters must be a valid JSON object.';
      return showError ? null : {};
    }
  }

  private handleDesignerDrop(event: DragEvent): void {
    event.preventDefault();
    const documentValue = this.designerFrame?.nativeElement.contentDocument;
    if (!documentValue) return;
    const pointDocument: any = documentValue;
    const range = pointDocument.caretRangeFromPoint?.(event.clientX, event.clientY);
    if (range) {
      const selection = documentValue.getSelection();
      selection?.removeAllRanges();
      selection?.addRange(range);
    }
    const fieldValue = event.dataTransfer?.getData('application/x-print-field');
    const blockValue = event.dataTransfer?.getData('application/x-print-block');
    if (fieldValue) {
      const field = JSON.parse(fieldValue);
      const result = this.schema.find(item => item.Name === field.result);
      const column = result?.Columns.find(item => item.Name === field.column);
      if (result && column) {
        const slot = (event.target as HTMLElement | null)?.closest?.('.mapping-slot') as HTMLElement | null;
        if (slot) {
          this.selectedElement = slot;
          this.selectedElementLabel = 'Imported field placeholder';
        }
        this.insertField(result, column);
      }
    } else if (blockValue) this.insertBlock(blockValue);
  }

  private insertDesignerHtml(html: string): void {
    const documentValue = this.designerFrame?.nativeElement.contentDocument;
    if (!documentValue) {
      this.extractTemplateParts();
      this.bodyMarkup += html;
      this.composeTemplateParts();
      this.activeStep = 'design';
      this.designerMode = 'visual';
      setTimeout(() => this.initializeDesigner());
      this.message = 'The selected content was added to the visual designer.';
      return;
    }
    documentValue.execCommand('insertHTML', false, html);
    this.ensureTableGaps(documentValue);
    this.syncFromDesigner();
  }

  private selectDesignerElement(event: Event): void {
    const target = event.target as HTMLElement;
    if (!target || target.tagName === 'BODY' || target.tagName === 'HTML' || target.closest?.('[data-designer-ui]')) return;
    this.selectedElement = target;
    this.markSelectedCell(target.closest('td,th') as HTMLTableCellElement | null);
    this.refreshTableInfo();
    this.selectedElementLabel = `${target.tagName.toLowerCase()}${target.className ? '.' + String(target.className).split(' ').join('.') : ''}`;
    const style = target.ownerDocument.defaultView?.getComputedStyle(target);
    this.selectedStyle = {
      fontSize: target.style.fontSize || style?.fontSize || '',
      color: this.rgbToHex(target.style.color || style?.color || '#111827'),
      backgroundColor: this.rgbToHex(target.style.backgroundColor || style?.backgroundColor || '#ffffff'),
      textAlign: target.style.textAlign || style?.textAlign || '',
      padding: target.style.padding || style?.padding || '',
      left: target.style.left || style?.left || '',
      top: target.style.top || style?.top || '',
      width: target.style.width || style?.width || '',
      height: target.style.height || style?.height || '',
      fontWeight: target.style.fontWeight || style?.fontWeight || '',
      border: target.style.border || style?.border || ''
    };
    this.updateOverlay();
  }

  private parseBindingToken(raw: string): { path: string } | null {
    const parts = raw.split(/\s+/);
    const helper = parts[0].toLowerCase();
    if (helper === 'date') return { path: parts[1] || '' };
    if (helper === 'sumdistinct') return { path: `${parts[1] || ''}.${this.unquote(parts[3] || '')}` };
    if (helper === 'sumwhen') return { path: `${parts[1] || ''}.${this.unquote(parts[4] || '')}` };
    return { path: raw };
  }

  private resolveMapping(path: string, loopResult: string): { result: string; column: string; status: 'valid' | 'missing' | 'ambiguous'; message: string } {
    const cleaned = this.unquote(path || '').trim();
    const explicit = /^((?:Result\d+)|[A-Z][A-Z0-9_]{0,29})(?:\.\d+)?\.(.+)$/i.exec(cleaned);
    if (explicit) return this.mappingFor(explicit[1], explicit[2]);
    if (loopResult) return this.mappingFor(loopResult, cleaned);
    const matches = this.schema.filter(result => result.Columns.some(column => column.Name.toLowerCase() === cleaned.toLowerCase()));
    if (!this.schema.length) return { result: 'Not inspected', column: cleaned, status: 'ambiguous', message: 'Run the data source to validate this binding.' };
    if (!matches.length) return { result: 'Unknown', column: cleaned, status: 'missing', message: 'Column was not returned by the stored procedure.' };
    const preferred = matches.find(result => result.Index === 1);
    if (preferred) return { result: preferred.Name, column: cleaned, status: 'valid', message: 'Mapped to the first row of Result1.' };
    if (matches.length > 1) return { result: matches.map(item => item.Name).join(', '), column: cleaned, status: 'ambiguous', message: 'Column exists in multiple result sets; use an explicit result-set path.' };
    return { result: matches[0].Name, column: cleaned, status: 'valid', message: 'Mapped successfully.' };
  }

  private mappingFor(resultName: string, columnName: string): { result: string; column: string; status: 'valid' | 'missing' | 'ambiguous'; message: string } {
    const result = this.schema.find(item => this.resultAlias(item).toLowerCase() === resultName.toLowerCase() || item.Name.toLowerCase() === resultName.toLowerCase());
    if (!result) return { result: resultName, column: columnName, status: 'missing', message: 'Result set was not returned by the stored procedure.' };
    const column = result.Columns.find(item => item.Name.toLowerCase() === columnName.toLowerCase());
    return column
      ? { result: result.Name, column: column.Name, status: 'valid', message: 'Mapped successfully.' }
      : { result: result.Name, column: columnName, status: 'missing', message: 'Column was not found in this result set.' };
  }

  private updateTemplateStats(): void {
    const parser = new DOMParser();
    const documentValue = parser.parseFromString(this.model.HTMLTemplate || '', 'text/html');
    this.templateStats = {
      elements: documentValue.body.querySelectorAll('*').length,
      tables: documentValue.body.querySelectorAll('table').length,
      bindings: (this.model.HTMLTemplate.match(/{{[^{}]+}}/g) || []).length,
      characters: this.model.HTMLTemplate.length
    };
  }

  private emptyModel(): PrintConfiguration {
    return {
      ComponentID: '', ComponentName: '', SPUsed: '', IsActive: true,
      BranchRowID: null, ClientName: 'STANDARD',
      HTMLTemplate: `<!doctype html><html><head><meta charset="utf-8"><title>Print document</title><style>${this.defaultCss()}</style></head><body>${this.defaultBody()}</body></html>`
    };
  }

  private defaultCss(): string {
    return '@page { size: A4 portrait; margin: 10mm; }\n* { box-sizing: border-box; }\nbody { margin: 0; color: #111827; background: #fff; font: 10pt Arial, sans-serif; }\n.print-header { border-bottom: 2px solid #111827; padding-bottom: 12px; }\n.print-section { margin-top: 16px; }\ntable { width: 100%; border-collapse: collapse; }\nth, td { border: 1px solid #98a2b3; padding: 6px; }\nth { background: #f2f4f7; }\n.print-details { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; }\n.print-details > div { display: flex; justify-content: space-between; border-bottom: 1px solid #d0d5dd; padding: 6px; }\n.print-signatures { display: grid; grid-template-columns: repeat(3, 1fr); gap: 24px; margin-top: 48px; text-align: center; }\n.print-field { background: #eaf2ff; color: #175cd3; padding: 1px 4px; border-radius: 3px; }\n@media print { .print-field { background: transparent; color: inherit; padding: 0; } }';
  }

  private defaultBody(): string { return '<main class="print-document"><header class="print-header"><h1>Print document</h1><p>Use the designer to add fields and sections.</p></header></main>'; }
  private sampleContext(): any { const result1: any[] = []; return { now: new Date().toLocaleString(), CompanyName: 'Sample Company', Result1: result1, A: result1, B: [], C: [] }; }
  private nullableNumber(value: any): number | null { const result = Number(value); return value !== '' && value != null && result > 0 ? result : null; }
  private toBoolean(value: any): boolean { return value === true || value === 1 || value === '1'; }
  private asArray(value: any): any[] { return Array.isArray(value) ? value : []; }
  private fieldKey(result: string, column: string): string { return `${result}.${column}`; }
  private humanize(value: string): string { return value.replace(/_/g, ' ').replace(/\b\w/g, character => character.toUpperCase()); }
  private unquote(value: string): string { return value.replace(/^["']|["']$/g, ''); }
  private escapeAttribute(value: string): string { return value.replace(/&/g, '&amp;').replace(/"/g, '&quot;').replace(/</g, '&lt;'); }
  private cleanCss(value: string): string { return String(value || '').replace(/@import[^;]+;?/gi, '').replace(/expression\s*\([^)]*\)/gi, ''); }
  private readFile(file: File): Promise<string> { return new Promise((resolve, reject) => { const reader = new FileReader(); reader.onload = () => resolve(String(reader.result || '')); reader.onerror = () => reject(new Error('Unable to read the selected file.')); reader.readAsText(file); }); }

  private async convertImageToEditableTemplate(file: File): Promise<string> {
    const image = await this.loadImage(file);
    const worker = await this.getOcrWorker();
    await worker.setParameters({ tessedit_pageseg_mode: PSM.AUTO, preserve_interword_spaces: '1' });
    const recognition: any = await this.withTimeout(
      worker.recognize(file, { rotateAuto: true }, { blocks: true }),
      90000,
      'Image recognition exceeded 90 seconds. Please use a smaller or clearer image.'
    );
    this.importProgress = 'Rebuilding editable layout…';
    return this.buildOcrTemplate(image, recognition.data);
  }

  private getOcrWorker(): Promise<any> {
    if (!this.ocrWorkerPromise) {
      this.ocrWorkerPromise = this.createOcrWorker().catch(error => {
        this.ocrWorkerPromise = undefined;
        throw error;
      });
    }
    return this.ocrWorkerPromise;
  }

  private async createOcrWorker(): Promise<any> {
    this.importProgress = 'Loading OCR language data…';
    const languagePath = await this.loadOcrLanguagePath();
    this.importProgress = 'Starting OCR engine…';
    return this.withTimeout(createWorker('eng', OEM.LSTM_ONLY, {
      langPath: languagePath,
      gzip: true,
      logger: status => {
        if (status.status === 'recognizing text') this.importProgress = `Recognizing text… ${Math.round((status.progress || 0) * 100)}%`;
        else if (status.status) this.importProgress = this.humanize(status.status) + '…';
      }
    }), 45000, 'OCR language data could not be loaded within 45 seconds. Restart the web application and try again.');
  }

  private async loadOcrLanguagePath(): Promise<string> {
    const localPath = new URL('assets/tessdata', document.baseURI).toString().replace(/\/$/, '');
    const localUrl = `${localPath}/eng.traineddata.gz`;
    const localData = await this.fetchOcrResource(localUrl, 10000, 'Loading local OCR data');
    if (localData) return localPath;

    const fallbackPath = 'https://cdn.jsdelivr.net/npm/@tesseract.js-data/eng@1.0.0/4.0.0_best_int';
    const fallbackUrl = `${fallbackPath}/eng.traineddata.gz`;
    const fallbackData = await this.fetchOcrResource(fallbackUrl, 30000, 'Downloading OCR data');
    if (fallbackData) return fallbackPath;
    throw new Error('OCR language data is unavailable. Restart the Angular/ASP.NET host so assets/tessdata is published, or allow access to cdn.jsdelivr.net.');
  }

  private async fetchOcrResource(url: string, timeout: number, label: string): Promise<Uint8Array | null> {
    const controller = new AbortController();
    const timer = window.setTimeout(() => controller.abort(), timeout);
    try {
      const response = await fetch(url, { method: 'GET', cache: 'force-cache', signal: controller.signal });
      const contentType = String(response.headers.get('content-type') || '').toLowerCase();
      const usable = response.ok && !contentType.includes('text/html') && !contentType.includes('application/json');
      if (!usable) return null;
      const total = Number(response.headers.get('content-length') || 0);
      if (!response.body) return new Uint8Array(await response.arrayBuffer());
      const reader = response.body.getReader();
      const chunks: Uint8Array[] = [];
      let received = 0;
      while (true) {
        const chunk = await reader.read();
        if (chunk.done) break;
        if (chunk.value) { chunks.push(chunk.value); received += chunk.value.length; }
        this.importProgress = total ? `${label}… ${Math.min(100, Math.round(received * 100 / total))}%` : `${label}… ${(received / 1048576).toFixed(1)} MB`;
      }
      const data = new Uint8Array(received);
      let offset = 0;
      chunks.forEach(chunk => { data.set(chunk, offset); offset += chunk.length; });
      return data;
    } catch { return null; }
    finally { window.clearTimeout(timer); }
  }

  private withTimeout<T>(promise: Promise<T>, timeout: number, message: string): Promise<T> {
    return new Promise<T>((resolve, reject) => {
      const timer = window.setTimeout(() => reject(new Error(message)), timeout);
      promise.then(value => { window.clearTimeout(timer); resolve(value); })
        .catch(error => { window.clearTimeout(timer); reject(error); });
    });
  }

  private async convertPdfToEditableTemplate(file: File): Promise<string> {
    await this.preparePdfWorker();
    const bytes = new Uint8Array(await file.arrayBuffer());
    const assetRoot = new URL('assets/pdfjs/', document.baseURI).toString();
    const pdf: any = await this.withTimeout<any>((pdfjsLib as any).getDocument({
      data: bytes,
      standardFontDataUrl: `${assetRoot}standard_fonts/`,
      cMapUrl: `${assetRoot}cmaps/`,
      cMapPacked: true
    }).promise, 30000, 'The PDF could not be opened within 30 seconds.');
    const pages: string[] = [];
    const pageCount = Number(pdf.numPages || 0);
    if (!pageCount) throw new Error('The selected PDF contains no pages.');
    if (pageCount > 10) throw new Error('PDFs with more than 10 pages cannot be imported. Split the document and import up to 10 pages.');
    for (let pageNumber = 1; pageNumber <= pageCount; pageNumber++) {
      this.importProgress = `Reading PDF page ${pageNumber} of ${pageCount}…`;
      const page = await pdf.getPage(pageNumber);
      const viewport = page.getViewport({ scale: 2 });
      const pageWidth = viewport.width * 25.4 / 144;
      const pageHeight = viewport.height * 25.4 / 144;
      const canvas = document.createElement('canvas');
      canvas.width = Math.ceil(viewport.width);
      canvas.height = Math.ceil(viewport.height);
      const context = canvas.getContext('2d', { willReadFrequently: true });
      if (!context) throw new Error(`PDF page ${pageNumber} could not be rendered.`);
      await page.render({ canvasContext: context, viewport }).promise;
      const image = await this.loadImageFromDataUrl(canvas.toDataURL('image/png'));
      const textContent = await page.getTextContent();
      const textItems = this.asArray(textContent?.items).filter((item: any) => String(item?.str || '').trim());
      if (textItems.length) pages.push(this.buildPdfTextPage(image, viewport, textItems, pageNumber, pageWidth, pageHeight));
      else {
        this.importProgress = `Scanning PDF page ${pageNumber} of ${pageCount}…`;
        const worker = await this.getOcrWorker();
        await worker.setParameters({ tessedit_pageseg_mode: PSM.AUTO, preserve_interword_spaces: '1' });
        const recognition: any = await this.withTimeout(worker.recognize(canvas, {}, { blocks: true }), 90000, `OCR exceeded 90 seconds on PDF page ${pageNumber}.`);
        pages.push(this.buildOcrPage(image, recognition.data, pageNumber, pageWidth, pageHeight));
      }
    }
    return this.wrapEditablePages(pages, 'PDF structure template');
  }

  private async preparePdfWorker(): Promise<void> {
    if (this.pdfWorker) return;
    const localWorker = new URL('assets/pdfjs/pdf.worker.min.js', document.baseURI).toString();
    const fallbackWorker = 'https://cdn.jsdelivr.net/npm/pdfjs-dist@2.16.105/build/pdf.worker.min.js';
    const sources = [
      { url: localWorker, timeout: 10000, label: 'Loading local PDF engine' },
      { url: fallbackWorker, timeout: 30000, label: 'Downloading PDF engine' }
    ];
    for (const source of sources) {
      const workerBytes = await this.fetchOcrResource(source.url, source.timeout, source.label);
      if (!workerBytes || workerBytes.length < 100000) continue;
      const workerScript = new TextDecoder('utf-8').decode(workerBytes);
      if (!workerScript.includes('WorkerMessageHandler')) continue;
      try {
        this.pdfWorkerObjectUrl = URL.createObjectURL(new Blob([workerScript], { type: 'text/javascript' }));
        this.pdfWorker = new Worker(this.pdfWorkerObjectUrl);
        (pdfjsLib as any).GlobalWorkerOptions.workerPort = this.pdfWorker;
        return;
      } catch {
        if (this.pdfWorkerObjectUrl) URL.revokeObjectURL(this.pdfWorkerObjectUrl);
        this.pdfWorkerObjectUrl = '';
        this.pdfWorker = undefined;
      }
    }
    throw new Error('The PDF engine could not start. Publish assets/pdfjs/pdf.worker.min.js or allow access to cdn.jsdelivr.net, then try again.');
  }

  private buildPdfTextPage(image: HTMLImageElement, viewport: any, items: any[], pageNumber: number, pageWidth: number, pageHeight: number): string {
    const util: any = (pdfjsLib as any).Util;
    const textElements = items.map((item, index) => {
      const transformed = util.transform(viewport.transform, item.transform);
      const fontHeight = Math.max(7, Math.hypot(transformed[2], transformed[3]));
      const left = this.percent(transformed[4], viewport.width);
      const top = this.percent(transformed[5] - fontHeight, viewport.height);
      const width = this.percent(Math.max(2, Number(item.width || 1) * 2), viewport.width);
      const sourceText = String(item.str).trim();
      const templateText = this.importStructureOnly ? this.structureMarkup(sourceText, `page-${pageNumber}-field-${index + 1}`) : this.escapeHtml(sourceText);
      const cssFontSize = fontHeight * (pageHeight * 96 / 25.4) / viewport.height;
      return `<div class="ocr-text" data-designer-element="page-${pageNumber}-text-${index + 1}" style="left:${left}%;top:${top}%;width:${width}%;min-height:${this.percent(fontHeight, viewport.height)}%;font-size:${cssFontSize.toFixed(1)}px">${templateText}</div>`;
    }).join('\n    ');
    const ruleElements = this.buildRuleElements(image, pageNumber);
    return this.importedPageMarkup(image, pageNumber, ruleElements + textElements, pageWidth, pageHeight);
  }

  private buildOcrTemplate(image: HTMLImageElement, data: any): string {
    return this.wrapEditablePages([this.buildOcrPage(image, data, 1)], 'OCR structure template');
  }

  private buildOcrPage(image: HTMLImageElement, data: any, pageNumber: number, pageWidth?: number, pageHeight?: number): string {
    const outputHeight = (pageHeight || (image.naturalWidth > image.naturalHeight ? 210 : 297)) * 96 / 25.4;
    const sourceLines: any[] = this.asArray(data?.lines).length
      ? this.asArray(data.lines)
      : this.asArray(data?.blocks).reduce((all: any[], block: any) => all.concat(
          this.asArray(block?.lines),
          this.asArray(block?.paragraphs).reduce((lines: any[], paragraph: any) => lines.concat(this.asArray(paragraph?.lines)), [])
        ), []);
    const fragments = this.importStructureOnly ? sourceLines : sourceLines.reduce((all: any[], line: any) => {
      const words = this.asArray(line?.words).filter(word => word?.bbox && String(word?.text || '').trim());
      return all.concat(words.length ? words : [line]);
    }, []);
    const textElements = fragments
      .filter(line => String(line?.text || '').trim() && line?.bbox && Number(line.confidence || 0) >= 20)
      .map((line, index) => {
        const box = line.bbox;
        const left = this.percent(box.x0, image.naturalWidth);
        const top = this.percent(box.y0, image.naturalHeight);
        const width = this.percent(Math.max(1, box.x1 - box.x0), image.naturalWidth);
        const height = this.percent(Math.max(1, box.y1 - box.y0), image.naturalHeight);
        const fontSize = Math.max(4, ((box.y1 - box.y0) / image.naturalHeight) * outputHeight * 1.15);
        const words = this.asArray(line.words);
        const bold = line.is_bold || (words.length && words.filter(word => word?.is_bold).length >= words.length / 2) ? '700' : '400';
        const sourceText = String(line.text).trim();
        const templateText = this.importStructureOnly ? this.structureMarkup(sourceText, `page-${pageNumber}-field-${index + 1}`) : this.escapeHtml(sourceText);
        return `<div class="ocr-text" data-designer-element="page-${pageNumber}-text-${index + 1}" style="left:${left}%;top:${top}%;width:${width}%;min-height:${height}%;font-size:${fontSize.toFixed(1)}px;font-weight:${bold}">${templateText}</div>`;
      }).join('\n    ');
    const ruleElements = this.buildRuleElements(image, pageNumber);
    if (!textElements) throw new Error('No readable text was detected. Use a clear, straight image of at least 1000 pixels in height.');
    return this.importedPageMarkup(image, pageNumber, ruleElements + textElements, pageWidth, pageHeight);
  }

  private importedPageMarkup(image: HTMLImageElement, pageNumber: number, content: string, pageWidth?: number, pageHeight?: number): string {
    const landscape = image.naturalWidth > image.naturalHeight;
    const width = (pageWidth || (landscape ? 297 : 210)).toFixed(2);
    const height = (pageHeight || (landscape ? 210 : 297)).toFixed(2);
    const pageName = `imported-page-${pageNumber}`;
    return `<style>@page ${pageName} { size: ${width}mm ${height}mm; margin: 0; }</style><section class="ocr-page ${landscape ? 'landscape' : 'portrait'}" data-page="${pageNumber}" style="--page-width:${width}mm;--page-height:${height}mm;page:${pageName}">${content}</section>`;
  }

  private buildRuleElements(image: HTMLImageElement, pageNumber: number): string {
    return this.detectDocumentRules(image).map((rule, index) =>
      `<div class="ocr-rule" data-designer-element="page-${pageNumber}-rule-${index + 1}" style="left:${rule.left}%;top:${rule.top}%;width:${rule.width}%;height:${rule.height}%"></div>`
    ).join('\n    ');
  }

  private wrapEditablePages(pages: string[], title: string): string {
    return `<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>${this.escapeHtml(title)}</title>
  <style>
    @page { size: A4; margin: 0; }
    * { box-sizing: border-box; }
    html, body { margin: 0; padding: 0; background: #fff; }
    .ocr-page { position: relative; width: var(--page-width, 210mm); height: var(--page-height, 297mm); margin: 0 auto 8mm; overflow: hidden; break-after: page; page-break-after: always; color: #111827; background: #fff; font-family: Arial, sans-serif; }
    .ocr-page:last-child { margin-bottom: 0; break-after: auto; page-break-after: auto; }
    .ocr-text { position: absolute; z-index: 2; overflow: visible; padding: 0; line-height: 1.08; white-space: nowrap; cursor: text; }
    .mapping-slot { display: inline; border: 1px solid #84adff; color: #175cd3; background: #eff6ff; font-size: inherit; line-height: inherit; white-space: nowrap; cursor: pointer; }
    .ocr-rule { position: absolute; z-index: 1; min-width: 1px; min-height: 1px; background: #1f2937; cursor: pointer; }
    .ocr-text:focus, .ocr-rule:focus { outline: 2px solid #1570ef; outline-offset: 1px; }
    @media print { .ocr-page { margin: 0; } .mapping-slot { color: #667085; border-color: #98a2b3; background: transparent; } .ocr-text:focus, .ocr-rule:focus { outline: 0; } }
  </style>
</head>
<body>
  ${pages.join('\n  ')}
</body>
</html>`;
  }

  private detectDocumentRules(image: HTMLImageElement): Array<{ left: number; top: number; width: number; height: number }> {
    const canvas = document.createElement('canvas');
    const scale = Math.min(1, 1200 / image.naturalWidth);
    canvas.width = Math.max(1, Math.round(image.naturalWidth * scale));
    canvas.height = Math.max(1, Math.round(image.naturalHeight * scale));
    const context = canvas.getContext('2d', { willReadFrequently: true });
    if (!context) return [];
    context.drawImage(image, 0, 0, canvas.width, canvas.height);
    const pixels = context.getImageData(0, 0, canvas.width, canvas.height).data;
    const dark = (x: number, y: number): boolean => {
      const offset = (y * canvas.width + x) * 4;
      return pixels[offset] < 105 && pixels[offset + 1] < 125 && pixels[offset + 2] < 145 && pixels[offset + 3] > 120;
    };
    const horizontal: Array<{ axis: number; start: number; end: number }> = [];
    for (let y = 0; y < canvas.height; y += 2) {
      let runStart = -1;
      for (let x = 0; x <= canvas.width; x++) {
        if (x < canvas.width && dark(x, y)) { if (runStart < 0) runStart = x; }
        else if (runStart >= 0) {
          if (x - runStart >= canvas.width * 0.05) horizontal.push({ axis: y, start: runStart, end: x });
          runStart = -1;
        }
      }
    }
    const vertical: Array<{ axis: number; start: number; end: number }> = [];
    for (let x = 0; x < canvas.width; x += 2) {
      let runStart = -1;
      for (let y = 0; y <= canvas.height; y++) {
        if (y < canvas.height && dark(x, y)) { if (runStart < 0) runStart = y; }
        else if (runStart >= 0) {
          if (y - runStart >= canvas.height * 0.03) vertical.push({ axis: x, start: runStart, end: y });
          runStart = -1;
        }
      }
    }
    const mergedHorizontal = this.mergeRules(horizontal, 4);
    const mergedVertical = this.mergeRules(vertical, 4);
    return [
      ...mergedHorizontal.map(rule => ({ left: Number(this.percent(rule.start, canvas.width)), top: Number(this.percent(rule.axis, canvas.height)), width: Number(this.percent(rule.end - rule.start, canvas.width)), height: 0.12 })),
      ...mergedVertical.map(rule => ({ left: Number(this.percent(rule.axis, canvas.width)), top: Number(this.percent(rule.start, canvas.height)), width: 0.12, height: Number(this.percent(rule.end - rule.start, canvas.height)) }))
    ];
  }

  private mergeRules(rules: Array<{ axis: number; start: number; end: number }>, tolerance: number): Array<{ axis: number; start: number; end: number }> {
    const merged: Array<{ axis: number; start: number; end: number }> = [];
    rules.forEach(rule => {
      const previous = merged.find(item => Math.abs(rule.axis - item.axis) <= tolerance && Math.abs(rule.start - item.start) <= 8 && Math.abs(rule.end - item.end) <= 8);
      if (previous) {
        previous.axis = Math.round((previous.axis + rule.axis) / 2);
        previous.start = Math.min(previous.start, rule.start);
        previous.end = Math.max(previous.end, rule.end);
      } else merged.push({ ...rule });
    });
    return merged;
  }

  private loadImage(file: File): Promise<HTMLImageElement> {
    return new Promise((resolve, reject) => {
      const url = URL.createObjectURL(file);
      const image = new Image();
      image.onload = () => { URL.revokeObjectURL(url); resolve(image); };
      image.onerror = () => { URL.revokeObjectURL(url); reject(new Error('The selected image could not be decoded.')); };
      image.src = url;
    });
  }

  private loadImageFromDataUrl(dataUrl: string): Promise<HTMLImageElement> {
    return new Promise((resolve, reject) => {
      const image = new Image();
      image.onload = () => resolve(image);
      image.onerror = () => reject(new Error('A document page could not be converted to an image.'));
      image.src = dataUrl;
    });
  }

  private removeImportedSampleData(html: string): string {
    const parser = new DOMParser();
    const documentValue = parser.parseFromString(html || '', 'text/html');
    const walker = documentValue.createTreeWalker(documentValue.body, NodeFilter.SHOW_TEXT);
    const textNodes: Text[] = [];
    let current: Node | null;
    while ((current = walker.nextNode())) textNodes.push(current as Text);
    textNodes.forEach(node => {
      const original = String(node.textContent || '');
      if (!original.trim() || /{{[\s\S]*?}}/.test(original)) return;
      const structure = this.structureText(original.trim());
      node.textContent = structure;
    });
    return this.printEngine.sanitizeTemplate('<!doctype html>\n' + documentValue.documentElement.outerHTML);
  }

  private structureText(value: string): string {
    const normalized = String(value || '').replace(/\s+/g, ' ').trim();
    if (!normalized || /{{[\s\S]*?}}/.test(normalized)) return normalized;
    const labels = [
      'AUTHORIZED SIGNATORY', 'LOADING HIRE SLIP', 'MANIFEST DETAILS', 'VEHICLE NO.', 'MANIFEST NO.',
      'DESTINATION', 'PREPARED BY', 'CHECKED BY', 'CHARGES (INR)', 'SLIP NO.', 'VENDOR', 'DRIVER',
      'PACKAGES', 'WEIGHT (KG)', 'REMARKS', 'FREIGHT', 'ADVANCE', 'ORIGIN', 'DETAILS', 'DOCUMENT',
      'BRANCH', 'AMOUNT', 'TOTAL', 'OTHER', 'DATE', 'FROM', 'TO', 'NO.'
    ];
    const upper = normalized.toUpperCase();
    const label = labels.find(item => upper === item || upper.startsWith(item + ' ') || upper.startsWith(item + ':'));
    if (label) return normalized.substring(0, label.length);
    if (/^[A-Z][A-Z\s&/()-]{3,35}:?$/.test(normalized) && labels.some(item => upper.includes(item))) return normalized;
    return '';
  }

  private structureMarkup(value: string, slotID: string): string {
    const normalized = String(value || '').replace(/\s+/g, ' ').trim();
    if (!normalized) return this.mappingSlot(slotID, 'Field');

    const labels = [
      'AUTHORIZED SIGNATORY', 'LOADING HIRE SLIP', 'MANIFEST DETAILS', 'TRIP SETTLEMENT SHEET',
      'VEHICLE MOVEMENTS', 'TRIP SETTLEMENT', 'TRIP ADVANCE', 'TRIP EXPENSE', 'GROSS PROFIT',
      'TRIP ANALYSIS', 'VEHICLE NO.', 'VEHICLE', 'TRIP CLOSE ID', 'SETTLED DATE', 'DRIVER 1',
      'DRIVER 2', 'START KM', 'END KM', 'KM RUN', 'CLEANER', 'DESCRIPTION', 'TRIP USER',
      'CLOSING BRANCH', 'ROUTE', 'CHALLAN NO', 'PARTY NAME', 'BASIC FREIGHT', 'GOODS WT',
      'TOTAL BASIC FREIGHT', 'EXPENSE CHARGE HEAD', 'TOTAL TRIP EXPENSE', 'TOTAL EXPENSES',
      'BOOKING AMOUNT', 'TRIP EXPENSES', 'TRIP DIFFERENCE', 'DRIVER PAYMENT', 'EXPENSE %',
      'KM PER DAY', 'FREIGHT PER KM', 'COST PER KM', 'INCOME PER KM', 'KM PER LITRE',
      'TRIP CONTRIBUTION / DAY', 'DRIVER SIGN', 'CERTIFIED BY', 'AUDIT BY', 'MANIFEST NO.',
      'DESTINATION', 'PREPARED BY', 'CHECKED BY', 'CHARGES (INR)', 'SLIP NO.', 'VENDOR',
      'DRIVER', 'PACKAGES', 'WEIGHT (KG)', 'REMARKS', 'FREIGHT', 'ADVANCE', 'ORIGIN',
      'DETAILS', 'DOCUMENT', 'BRANCH', 'AMOUNT', 'TOTAL', 'OTHER', 'DATE', 'FROM', 'TO', 'NO.'
    ];
    const upper = normalized.toUpperCase();
    const found = labels
      .map(label => ({ label, index: upper.indexOf(label) }))
      .filter(item => item.index >= 0)
      .sort((a, b) => a.index - b.index || b.label.length - a.label.length)
      .filter((item, index, all) => !all.some((other, otherIndex) => otherIndex < index && item.index >= other.index && item.index < other.index + other.label.length));

    const heading = found.find(item => item.index === 0 && item.label.length >= upper.length - 2);
    if (heading && !/\d/.test(normalized)) return this.escapeHtml(normalized);

    if (found.length) {
      const parts: string[] = [];
      found.forEach((item, index) => {
        const next = found[index + 1];
        const labelText = normalized.substring(item.index, item.index + item.label.length).replace(/\s*:?\s*$/, '');
        const valueStart = item.index + item.label.length;
        const valueEnd = next ? next.index : normalized.length;
        const between = normalized.substring(valueStart, valueEnd).replace(/^\s*:?\s*/, '').trim();
        parts.push(`<span class="imported-label">${this.escapeHtml(labelText)}${normalized.substring(valueStart - 1, valueStart + 1).includes(':') ? ':' : ''}</span>`);
        if (between || !next) parts.push(this.mappingSlot(`${slotID}-${index + 1}`, labelText));
      });
      return parts.join(' ');
    }

    const looksLikeHeading = !/\d/.test(normalized) && normalized.length <= 42 && normalized.split(' ').length <= 6 &&
      (/^[A-Z][A-Z\s&/()-]+$/.test(normalized) || /^[A-Z][a-z]+(?:\s+[A-Z][a-z]+){0,5}$/.test(normalized));
    return looksLikeHeading ? this.escapeHtml(normalized) : this.mappingSlot(slotID, 'Field');
  }

  private mappingSlot(slotID: string, hint: string): string {
    return `<span class="mapping-slot" data-mapping-slot="${this.escapeAttribute(slotID)}" data-field-hint="${this.escapeAttribute(hint)}">Map field</span>`;
  }

  private percent(value: number, total: number): string { return ((Math.max(0, value) / Math.max(1, total)) * 100).toFixed(3); }
  private escapeHtml(value: string): string { return value.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;'); }
  private rgbToHex(value: string): string { const match = /rgba?\((\d+),\s*(\d+),\s*(\d+)/i.exec(value || ''); return match ? '#' + [match[1], match[2], match[3]].map(item => Number(item).toString(16).padStart(2, '0')).join('') : (value && value.startsWith('#') ? value : '#ffffff'); }
  private clearStatus(includeWarning = true): void { this.message = ''; this.error = ''; if (includeWarning) this.warning = ''; }
}
