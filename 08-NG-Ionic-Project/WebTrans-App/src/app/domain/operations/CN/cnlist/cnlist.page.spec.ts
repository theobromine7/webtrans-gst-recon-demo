import { ComponentFixture, TestBed } from '@angular/core/testing';
import { CnlistPage } from './cnlist.page';

describe('CnlistPage', () => {
  let component: CnlistPage;
  let fixture: ComponentFixture<CnlistPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(CnlistPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
