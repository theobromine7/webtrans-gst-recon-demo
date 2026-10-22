import { ComponentFixture, TestBed } from '@angular/core/testing';
import { LhsentryPage } from './lhsentry.page';

describe('LhsentryPage', () => {
  let component: LhsentryPage;
  let fixture: ComponentFixture<LhsentryPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(LhsentryPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
