import { Component, OnInit } from '@angular/core';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';

interface UiFieldRow {
  FieldKey: string;
  LabelText: string;
  IsActive: boolean;
  IsRequired: boolean;
  UpdatedDate?: string;
  IsNew?: boolean;
}

interface UiComponentConfiguration {
  ComponentKey: string;
  OriginalComponentKey: string;
  Fields: UiFieldRow[];
  IsNew?: boolean;
}

@Component({
  selector: 'app-ui-field-configuration',
  templateUrl: './ui-field-configuration.component.html',
  styleUrls: ['./ui-field-configuration.component.css'],
})
export class UiFieldConfigurationComponent implements OnInit {
  readonly componentId = 'LGT_UI_FIELD_CONFIGURATION';
  components: UiComponentConfiguration[] = [];
  selectedComponent?: UiComponentConfiguration;
  searchText = '';
  message = '';
  messageType: 'success' | 'error' | 'info' = 'info';
  isLoading = false;
  isSaving = false;

  constructor(
    private restApiService: RestApiService,
    private comboDialogService: ComboDialogService,
  ) { }

  ngOnInit(): void {
    this.loadConfiguration();
  }

  get filteredComponents(): UiComponentConfiguration[] {
    const search = this.searchText.trim().toLowerCase();
    return !search
      ? this.components
      : this.components.filter((component) => component.ComponentKey.toLowerCase().includes(search));
  }

  get activeFieldCount(): number {
    return (this.selectedComponent?.Fields || []).filter((field) => field.IsActive).length;
  }

  loadConfiguration(componentKeyToSelect?: string): void {
    this.isLoading = true;
    this.restApiService.getPostApiResponse(
      this.componentId,
      'getPageData',
      {},
      true,
      (response: any) => {
        this.isLoading = false;
        if (response?.Result !== 1) {
          this.showMessage(response?.ErrorMsg || 'Configuration could not be loaded.', 'error');
          return;
        }

        this.buildComponentTree(this.parseRows(response?.DataOutPackets?.Configuration));
        const requestedKey = (componentKeyToSelect || '').toLowerCase();
        this.selectedComponent = this.components.find(
          (component) => component.ComponentKey.toLowerCase() === requestedKey,
        ) || this.components[0];
      },
      {
        errorCallback: () => {
          this.isLoading = false;
          this.showMessage('Configuration API could not be reached.', 'error');
        },
      },
    );
  }

  selectComponent(component: UiComponentConfiguration): void {
    this.selectedComponent = component;
    this.showMessage(`Editing ${component.ComponentKey}`, 'info');
  }

  addComponent(): void {
    const component: UiComponentConfiguration = {
      ComponentKey: '',
      OriginalComponentKey: '',
      Fields: [],
      IsNew: true,
    };
    this.components.unshift(component);
    this.selectedComponent = component;
    this.showMessage('Enter a component key, then add its fields.', 'info');
  }

  addField(): void {
    if (!this.selectedComponent) { return; }
    this.selectedComponent.Fields.unshift({
      FieldKey: '',
      LabelText: '',
      IsActive: true,
      IsRequired: false,
      IsNew: true,
    });
  }

  removeNewField(index: number): void {
    if (this.selectedComponent?.Fields[index]?.IsNew) {
      this.selectedComponent.Fields.splice(index, 1);
    }
  }

  save(): void {
    if (!this.selectedComponent || this.isSaving) { return; }

    const validationMessage = this.validate(this.selectedComponent);
    if (validationMessage) {
      this.showMessage(validationMessage, 'error');
      return;
    }

    this.isSaving = true;
    const savedKey = this.selectedComponent.ComponentKey.trim();
    const payload = {
      ComponentKey: savedKey,
      Fields: this.selectedComponent.Fields.map((field) => ({
        FieldKey: field.FieldKey.trim(),
        LabelText: field.LabelText.trim(),
        IsActive: !!field.IsActive,
        IsRequired: !!field.IsRequired,
      })),
    };

    this.restApiService.getPostApiResponse(
      this.componentId,
      'saveConfiguration',
      {
        OriginalComponentKey: this.selectedComponent.OriginalComponentKey || '',
        Configuration: JSON.stringify(payload),
      },
      true,
      (response: any) => {
        this.isSaving = false;
        if (response?.Result !== 1) {
          this.showMessage(response?.ErrorMsg || 'Configuration could not be saved.', 'error');
          return;
        }

        const statusMessage = response?.DataOutPackets?.StatusMsg || 'Configuration saved.';
        this.showMessage(statusMessage, 'success');
        this.comboDialogService
          .openInfoDialog('Save', 'Save Status', statusMessage, ['ok'])
          .afterClosed()
          .subscribe(() => this.loadConfiguration(savedKey));
      },
      {
        errorCallback: () => {
          this.isSaving = false;
          this.showMessage('Configuration API could not be reached.', 'error');
        },
      },
    );
  }

  reset(): void {
    this.loadConfiguration(this.selectedComponent?.OriginalComponentKey);
    this.showMessage('Unsaved changes were discarded.', 'info');
  }

  trackByField(index: number, field: UiFieldRow): string {
    return field.FieldKey || `new-${index}`;
  }

  private parseRows(json: string): any[] {
    try {
      const rows = JSON.parse(json || '[]');
      return Array.isArray(rows) ? rows : [];
    } catch {
      return [];
    }
  }

  private buildComponentTree(rows: any[]): void {
    const componentMap = new Map<string, UiComponentConfiguration>();
    rows.forEach((row) => {
      const componentKey = String(row.ComponentKey || '').trim();
      if (!componentKey) { return; }
      if (!componentMap.has(componentKey)) {
        componentMap.set(componentKey, {
          ComponentKey: componentKey,
          OriginalComponentKey: componentKey,
          Fields: [],
        });
      }
      componentMap.get(componentKey)!.Fields.push({
        FieldKey: String(row.FieldKey || ''),
        LabelText: String(row.LabelText || ''),
        IsActive: row.IsActive === true,
        IsRequired: row.IsRequired === true,
        UpdatedDate: row.UpdatedDate,
      });
    });

    this.components = Array.from(componentMap.values())
      .sort((a, b) => a.ComponentKey.localeCompare(b.ComponentKey));
  }

  private validate(component: UiComponentConfiguration): string {
    const keyPattern = /^[A-Za-z0-9_.-]+$/;
    const componentKey = component.ComponentKey.trim();
    if (!componentKey) { return 'Component Key is required.'; }
    if (!keyPattern.test(componentKey)) {
      return 'Component Key may contain letters, numbers, underscore, dot, and hyphen only.';
    }
    if (component.Fields.length === 0) { return 'Add at least one child field.'; }

    const fieldKeys = new Set<string>();
    for (const field of component.Fields) {
      const fieldKey = field.FieldKey.trim();
      if (!fieldKey) { return 'Every child row requires a Field Key.'; }
      if (!keyPattern.test(fieldKey)) {
        return `Field Key "${fieldKey}" contains unsupported characters.`;
      }
      if (fieldKeys.has(fieldKey.toLowerCase())) {
        return `Field Key "${fieldKey}" is duplicated.`;
      }
      fieldKeys.add(fieldKey.toLowerCase());
    }
    return '';
  }

  private showMessage(message: string, type: 'success' | 'error' | 'info'): void {
    this.message = message;
    this.messageType = type;
  }
}

