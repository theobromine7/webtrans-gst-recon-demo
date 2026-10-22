import { ComponentFixture, TestBed } from '@angular/core/testing';
import { LARviewlistPage } from './larviewlist.page';

describe('LARviewlistPage', () => {
  let component: LARviewlistPage;
  let fixture: ComponentFixture<LARviewlistPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(LARviewlistPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
