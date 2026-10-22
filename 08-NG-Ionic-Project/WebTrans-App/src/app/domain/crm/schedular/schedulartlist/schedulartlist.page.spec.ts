import { ComponentFixture, TestBed } from '@angular/core/testing';
import { SchedulartlistPage } from './schedulartlist.page';

describe('SchedulartlistPage', () => {
  let component: SchedulartlistPage;
  let fixture: ComponentFixture<SchedulartlistPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(SchedulartlistPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
