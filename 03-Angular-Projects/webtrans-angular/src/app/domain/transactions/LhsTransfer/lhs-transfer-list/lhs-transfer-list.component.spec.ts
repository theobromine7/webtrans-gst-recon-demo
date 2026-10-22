import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LhsTransferListComponent } from './lhs-transfer-list.component';

describe('LhsTransferListComponent', () => {
  let component: LhsTransferListComponent;
  let fixture: ComponentFixture<LhsTransferListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LhsTransferListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LhsTransferListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
