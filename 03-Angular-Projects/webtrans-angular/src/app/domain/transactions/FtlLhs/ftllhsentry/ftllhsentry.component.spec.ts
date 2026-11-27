import { TestBed } from '@angular/core/testing';
import { ActivatedRoute, Router } from '@angular/router';
import { of } from 'rxjs';
import { Renderer2 } from '@angular/core';

import { FtllhsentryComponent } from './ftllhsentry.component';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { UxMsgService } from 'src/app/framework/core/uxmsg.service';
import { ApiMessageService } from 'src/app/framework/core/api-message.service';

describe('FtllhsentryComponent expense entry', () => {
  let component: FtllhsentryComponent;
  let validation: jasmine.Spy;

  beforeEach(() => {
    validation = jasmine.createSpy('showText');
    TestBed.configureTestingModule({
      providers: [
        FtllhsentryComponent,
        { provide: ActivatedRoute, useValue: { queryParams: of({ EntityRowId: '10' }) } },
        { provide: Router, useValue: {} },
        { provide: RestApiService, useValue: {} },
        { provide: RafaiOrmWrapper, useValue: { formatInputDateTime: () => '2026-11-24T10:00' } },
        { provide: ComboDialogService, useValue: {} },
        { provide: Renderer2, useValue: {} },
        { provide: ManageClientData, useValue: {} },
        { provide: LocalStorageService, useValue: { getSessionData: () => ({}) } },
        { provide: UxMsgService, useValue: { showUxMessage: () => {} } },
        { provide: ApiMessageService, useValue: { showText: validation } }
      ]
    });
    component = TestBed.inject(FtllhsentryComponent);
    spyOn(component, 'getLhsEntryPageData');
    component.ngOnInit();
    component.oLhsDataEntity = { lhsHead: { CreateDate: '2026-11-24T10:00' }, lhsAddExp: [], lhsAdvances: [] };
    component.oLhsEmptyRecords = { LhsAdvance: { ChargeHead: { Code: '-1', Text: '' }, PayDate: { EntryValue: '' } } };
    component.sAddExpDetailEmpty = JSON.stringify({ ChargeHead: { Code: '-1', Text: '' }, Amount: 0 });
    component.AddExpEmptyRecord = JSON.parse(component.sAddExpDetailEmpty);
    component.lhsExpenseChargeHeads = [{ Code: '42', Text: 'Toll' }];
    component.lhsAdvanceChargeHeads = [{ Code: '43', Text: 'Advance' }];
  });

  it('initializes LHS dates and advance charge head', () => {
    component['initializeLhsPaymentDefaults']();
    expect(component.AddExpEmptyRecord.CreatedDate).toBe('2026-11-24T10:00');
    expect(component.oLhsEmptyRecords.LhsAdvance.ChargeHead.Code).toBe('43');
    expect(component.oLhsEmptyRecords.LhsAdvance.PayDate.EntryValue).toBe('24/11/2026');
  });

  it('adds and edits a shared expense without requiring a legacy rate', () => {
    component['initializeLhsPaymentDefaults']();
    component.AddExpEmptyRecord.ChargeHead.Code = '42';
    component.onExpenseChargeHeadChange();
    component.AddExpEmptyRecord.Amount = 125;
    component.onAddExpDetail(null);

    expect(validation).not.toHaveBeenCalled();
    expect(component.oLhsDataEntity.lhsAddExp.length).toBe(1);
    expect(component.oLhsDataEntity.lhsAddExp[0].ChargeHead.Text).toBe('Toll');
    expect(component.oLhsDataEntity.lhsAddExp[0].TransactionDate).toBe('2026-11-24T10:00');
    expect(component.AddExpEmptyRecord.CreatedDate).toBe('2026-11-24T10:00');

    component.onEditAddexp(0, component.oLhsDataEntity.lhsAddExp[0]);
    component.AddExpEmptyRecord.Amount = 150;
    component.onAddExpDetail(null);
    expect(component.oLhsDataEntity.lhsAddExp.length).toBe(1);
    expect(component.oLhsDataEntity.lhsAddExp[0].Amount).toBe(150);
  });

  it('rejects incomplete expense records', () => {
    component.onAddExpDetail(null);
    expect(validation).toHaveBeenCalled();
    expect(component.oLhsDataEntity.lhsAddExp.length).toBe(0);
  });
});
