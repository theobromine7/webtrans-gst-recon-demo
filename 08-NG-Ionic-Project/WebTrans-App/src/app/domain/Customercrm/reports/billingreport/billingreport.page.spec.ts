import { ComponentFixture, TestBed } from '@angular/core/testing';
import { BillingreportPage } from './billingreport.page';

describe('BillingreportPage', () => {
  let component: BillingreportPage;
  let fixture: ComponentFixture<BillingreportPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(BillingreportPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
