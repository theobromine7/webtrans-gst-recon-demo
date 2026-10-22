import { ComponentFixture, TestBed } from '@angular/core/testing';
import { AlertpagePage } from './alertpage.page';

describe('AlertpagePage', () => {
  let component: AlertpagePage;
  let fixture: ComponentFixture<AlertpagePage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(AlertpagePage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
