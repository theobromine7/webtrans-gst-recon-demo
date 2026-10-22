import { ComponentFixture, TestBed } from '@angular/core/testing';
import { LhslistPage } from './lhslist.page';

describe('LhslistPage', () => {
  let component: LhslistPage;
  let fixture: ComponentFixture<LhslistPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(LhslistPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
