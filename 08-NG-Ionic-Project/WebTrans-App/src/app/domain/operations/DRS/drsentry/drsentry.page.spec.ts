import { ComponentFixture, TestBed } from '@angular/core/testing';
import { DrsentryPage } from './drsentry.page';

describe('DrsentryPage', () => {
  let component: DrsentryPage;
  let fixture: ComponentFixture<DrsentryPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(DrsentryPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
