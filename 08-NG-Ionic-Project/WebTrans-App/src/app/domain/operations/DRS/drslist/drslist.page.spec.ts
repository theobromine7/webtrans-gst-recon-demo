import { ComponentFixture, TestBed } from '@angular/core/testing';
import { DrslistPage } from './drslist.page';

describe('DrslistPage', () => {
  let component: DrslistPage;
  let fixture: ComponentFixture<DrslistPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(DrslistPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
