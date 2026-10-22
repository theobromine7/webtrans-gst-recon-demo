import { ComponentFixture, TestBed } from '@angular/core/testing';
import { ParkdispatchPage } from './parkdispatch.page';

describe('ParkdispatchPage', () => {
  let component: ParkdispatchPage;
  let fixture: ComponentFixture<ParkdispatchPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(ParkdispatchPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
