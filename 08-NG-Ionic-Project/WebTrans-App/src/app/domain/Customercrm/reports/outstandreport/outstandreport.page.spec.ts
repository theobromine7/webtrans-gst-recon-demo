import { ComponentFixture, TestBed } from '@angular/core/testing';
import { OutstandreportPage } from './outstandreport.page';

describe('OutstandreportPage', () => {
  let component: OutstandreportPage;
  let fixture: ComponentFixture<OutstandreportPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(OutstandreportPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
