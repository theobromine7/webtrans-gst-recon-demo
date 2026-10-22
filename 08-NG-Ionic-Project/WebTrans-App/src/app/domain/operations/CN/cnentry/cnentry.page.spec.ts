import { ComponentFixture, TestBed } from '@angular/core/testing';
import { CnentryPage } from './cnentry.page';

describe('CnentryPage', () => {
  let component: CnentryPage;
  let fixture: ComponentFixture<CnentryPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(CnentryPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
