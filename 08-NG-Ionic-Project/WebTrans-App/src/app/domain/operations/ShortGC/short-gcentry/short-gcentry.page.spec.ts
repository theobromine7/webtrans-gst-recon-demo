import { ComponentFixture, TestBed } from '@angular/core/testing';
import { ShortGCentryPage } from './short-gcentry.page';

describe('ShortGCentryPage', () => {
  let component: ShortGCentryPage;
  let fixture: ComponentFixture<ShortGCentryPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(ShortGCentryPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
