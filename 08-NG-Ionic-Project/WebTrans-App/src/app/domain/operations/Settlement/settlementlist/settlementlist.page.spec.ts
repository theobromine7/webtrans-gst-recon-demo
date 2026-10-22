import { ComponentFixture, TestBed } from '@angular/core/testing';
import { SettlementlistPage } from './settlementlist.page';

describe('SettlementlistPage', () => {
  let component: SettlementlistPage;
  let fixture: ComponentFixture<SettlementlistPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(SettlementlistPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
