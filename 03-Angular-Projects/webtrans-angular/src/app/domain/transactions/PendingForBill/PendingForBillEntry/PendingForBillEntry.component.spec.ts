import { ComponentFixture, TestBed } from '@angular/core/testing';
import { NO_ERRORS_SCHEMA } from '@angular/core';
import { FormsModule } from '@angular/forms';
import { of } from 'rxjs';
import { ActivatedRoute, Router } from '@angular/router';

import { PendingForBillEntryComponent } from './PendingForBillEntry.component';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';

describe('CreditBillEntryComponent', () => {
  let component: PendingForBillEntryComponent;
  let fixture: ComponentFixture<PendingForBillEntryComponent>;
  let chargeApiCalls: number;
  let generateBulkBillResponse: any;
  let comboDialogStub: any;

  const sessionData = {
    LoginBranch: { Code: '1', Text: 'Branch' },
    LoginUser: { Code: '2', Text: 'User' }
  };

  const restApiStub = {
    getPostApiResponse: jasmine.createSpy('getPostApiResponse').and.callFake(
      (_componentId: string, context: string, _packets: any, _showWait: boolean, callback: Function) => {
        if (context === 'getEntryPageData') {
          callback({
            DataOutPackets: {
              LogisticSessionData: JSON.stringify(sessionData),
              AppVariables: JSON.stringify({
                'JWF-APPLY-GST': '0',
                'JWF_GST_STATE_COMPARE': '',
                'JWF-BUS-ACC-STATE': '',
                'LGT_LR_PAGE_URL': ''
              }),
              DropdownList: JSON.stringify({}),
              PendingBillDataEntity: JSON.stringify({
                pendingforbillinghead: {
                  FromDate: '',
                  ToDate: '',
                  Party: { Code: '-1', Text: '' }
                }
              }),
              PendingBillsEmptyRecord: JSON.stringify({ Party: { Code: '-1', Text: '' } }),
              ChargeHeadKeys: JSON.stringify([{ ChargeHead: 'Freight', ChrgCode: 'FRT' }]),
              PendingBillChargesEmptyRecord: JSON.stringify({}),
              PendingBillChargesEmptyListRecord: JSON.stringify([])
            }
          });
          return;
        }

        if (context === 'getPendingBillList') {
          callback({
            DataOutPackets: {
              PendingBillLRDataEntity: JSON.stringify({
                oLRData: [
                  { LRRowID: 101, LrId: 'LR101', BillingPartyID: 'P1', TotalAmount: 100 },
                  { LRRowID: 102, LrId: 'LR102', BillingPartyID: 'P2', TotalAmount: 200 }
                ]
              })
            }
          });
          return;
        }

        if (context === 'getBookingChargestLRWise') {
          chargeApiCalls++;
          callback({
            DataOutPackets: {
              PendingBillLRChargeDataEntity: JSON.stringify({
                oPendingBillCharges: [{ RowId: 1, title: 'Freight', ChrgCode: 'FRT', ChrgValue: 100 }]
              })
            }
          });
          return;
        }

        if (context === 'GenerateBulkBill') {
          callback(generateBulkBillResponse);
        }
      }
    )
  };

  beforeEach(async () => {
    chargeApiCalls = 0;
    generateBulkBillResponse = {
      Result: 1,
      ErrorMsg: '',
      DataOutPackets: {
        DocEntityId: " (Party Name : Test Transport, Party Invoice : MH-INV26-00001) ",
        StatusMsg: ''
      }
    };
    restApiStub.getPostApiResponse.calls.reset();
    comboDialogStub = {
      openInfoDialog: jasmine.createSpy('openInfoDialog').and.returnValue({
        afterClosed: () => of(null)
      })
    };
    await TestBed.configureTestingModule({
      declarations: [PendingForBillEntryComponent],
      imports: [FormsModule],
      providers: [
        { provide: RestApiService, useValue: restApiStub },
        { provide: RafaiOrmWrapper, useValue: {} },
        { provide: ComboDialogService, useValue: comboDialogStub },
        { provide: ManageClientData, useValue: {} },
        {
          provide: LocalStorageService,
          useValue: {
            getData: () => JSON.stringify(sessionData),
            saveData: jasmine.createSpy('saveData')
          }
        },
        { provide: Router, useValue: { navigate: jasmine.createSpy('navigate'), navigateByUrl: jasmine.createSpy('navigateByUrl') } },
        { provide: ActivatedRoute, useValue: { queryParams: of({ EntityRowId: '-1', LegacySessionId: 'legacy' }) } }
      ],
      schemas: [NO_ERRORS_SCHEMA]
    })
      .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PendingForBillEntryComponent);
    component = fixture.componentInstance;
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });

  it('binds pending bill rows without preloading charges for every row', () => {
    component.ngOnInit();

    component.getPendingBillList();

    expect(component.rowData.length).toBe(2);
    expect(chargeApiCalls).toBe(0);
    expect(component.columnDefs.length).toBeGreaterThan(0);
  });

  it('passes indent search type to pending bill list API', () => {
    component.ngOnInit();
    component.oSelectedBillType = 'indent';

    component.getPendingBillList();

    const getPendingBillCall = restApiStub.getPostApiResponse.calls.all()
      .find(call => call.args[1] === 'getPendingBillList');
    expect(getPendingBillCall?.args[2].SearchType).toBe('indent');
  });

  it('shows generate bill backend errors in message panel without success navigation', () => {
    const navigateSpy = spyOn(component, 'onClickGoToNewEntry');
    const selectedRows = [
      { LRRowID: 101, LrId: 'LR101', BillingPartyID: 'P1', BillingParty: 'Azhar Transport latur 1', TickCheck: true }
    ];
    component.oSelectedBillType = 'bulk';
    component.oPendingForBillList = { oLRData: selectedRows };
    component.oPendingForBillListold = { oLRData: selectedRows };
    generateBulkBillResponse = {
      Result: 1,
      ErrorMsg: '',
      DataOutPackets: {
        DocEntityId: '',
        StatusMsg: ' (Party Name : Azhar Transport latur 1 Party Error : Invoice not generated) '
      }
    };

    component.onClickGenerateBill(null, '-1');

    expect(component.sUxMsgMode).toBe('error');
    expect(component.sUxMsg).toContain('Invoice not generated');
    expect(navigateSpy).not.toHaveBeenCalled();
  });

  it('keeps grid rows selectable when generate bill returns only errors', () => {
    const selectedRows = [
      { LRRowID: 101, LrId: 'LR101', BillingPartyID: 'P1', BillingParty: 'Azhar Transport latur 1', TickCheck: true },
      { LRRowID: 102, LrId: 'LR102', BillingPartyID: 'P1', BillingParty: 'Azhar Transport latur 1', TickCheck: false }
    ];
    component.oSelectedBillType = 'bulk';
    component.oPendingForBillList = { oLRData: selectedRows };
    component.oPendingForBillListold = { oLRData: selectedRows };
    generateBulkBillResponse = {
      Result: 1,
      ErrorMsg: '',
      DataOutPackets: {
        DocEntityId: '',
        StatusMsg: ' (LR : LR101 Error : Invoice not generated) '
      }
    };

    component.onClickGenerateBill(null, '-1');

    expect(component.oPendingForBillList.oLRData.length).toBe(2);
    expect(component.sUxMsg).toContain('Invoice not generated');
    component.fieldsChange({ currentTarget: { checked: false } }, 101);
    expect(component.oPendingForBillListold.oLRData[0].TickCheck).toBeFalse();
  });

  it('shows partial success with failed records and does not refresh the page', () => {
    const navigateSpy = spyOn(component, 'onClickGoToNewEntry');
    const selectedRows = [
      { LRRowID: 101, LrId: 'LR101', BillingPartyID: 'P1', BillingParty: 'Test Transport', TickCheck: true },
      { LRRowID: 102, LrId: 'LR102', BillingPartyID: 'P1', BillingParty: 'Test Transport', TickCheck: true }
    ];
    component.oSelectedBillType = 'bulk';
    component.oPendingForBillList = { oLRData: selectedRows };
    component.oPendingForBillListold = { oLRData: selectedRows };
    generateBulkBillResponse = {
      Result: 1,
      ErrorMsg: '',
      DataOutPackets: {
        DocEntityId: ' (Party Name : Test Transport, Party Invoice : MH-INV26-00001) ',
        StatusMsg: ' (LR : LR102 Error : Duplicate invoice) '
      }
    };

    component.onClickGenerateBill(null, '-1');

    expect(comboDialogStub.openInfoDialog).toHaveBeenCalled();
    expect(comboDialogStub.openInfoDialog.calls.mostRecent().args[2]).toContain('Failed Records');
    expect(comboDialogStub.openInfoDialog.calls.mostRecent().args[2]).toContain('Duplicate invoice');
    expect(navigateSpy).not.toHaveBeenCalled();
  });
});
