import { ComponentFixture, TestBed } from '@angular/core/testing';
import { DeliveryentryPage } from './deliveryentry.page';

describe('DeliveryentryPage', () => {
  let component: DeliveryentryPage;
  let fixture: ComponentFixture<DeliveryentryPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(DeliveryentryPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
