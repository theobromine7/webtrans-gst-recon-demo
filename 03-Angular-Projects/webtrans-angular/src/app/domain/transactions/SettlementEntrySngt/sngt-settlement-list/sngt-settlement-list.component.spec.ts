import { ComponentFixture, TestBed } from '@angular/core/testing';

import { SngtSettlementListComponent } from './sngt-settlement-list.component';

describe('SngtSettlementListComponent', () => {
  let component: SngtSettlementListComponent;
  let fixture: ComponentFixture<SngtSettlementListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ SngtSettlementListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(SngtSettlementListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
