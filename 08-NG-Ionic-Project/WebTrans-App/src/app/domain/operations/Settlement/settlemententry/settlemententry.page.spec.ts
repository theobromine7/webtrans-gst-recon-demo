import { ComponentFixture, TestBed } from '@angular/core/testing';
import { SettlemententryPage } from './settlemententry.page';

describe('SettlemententryPage', () => {
  let component: SettlemententryPage;
  let fixture: ComponentFixture<SettlemententryPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(SettlemententryPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
