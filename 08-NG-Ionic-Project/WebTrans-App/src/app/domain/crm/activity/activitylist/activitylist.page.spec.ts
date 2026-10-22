import { ComponentFixture, TestBed } from '@angular/core/testing';
import { ActivitylistPage } from './activitylist.page';

describe('ActivitylistPage', () => {
  let component: ActivitylistPage;
  let fixture: ComponentFixture<ActivitylistPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(ActivitylistPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
