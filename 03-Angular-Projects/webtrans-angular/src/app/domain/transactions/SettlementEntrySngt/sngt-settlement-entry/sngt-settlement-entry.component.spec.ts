import { ComponentFixture, TestBed } from '@angular/core/testing';

import { SngtSettlementEntryComponent } from './sngt-settlement-entry.component';

describe('SngtSettlementEntryComponent', () => {
  let component: SngtSettlementEntryComponent;
  let fixture: ComponentFixture<SngtSettlementEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ SngtSettlementEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(SngtSettlementEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
