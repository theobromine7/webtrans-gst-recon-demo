import { ComponentFixture, TestBed } from '@angular/core/testing';
import { LeadlistPage } from './leadlist.page';

describe('LeadlistPage', () => {
  let component: LeadlistPage;
  let fixture: ComponentFixture<LeadlistPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(LeadlistPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
