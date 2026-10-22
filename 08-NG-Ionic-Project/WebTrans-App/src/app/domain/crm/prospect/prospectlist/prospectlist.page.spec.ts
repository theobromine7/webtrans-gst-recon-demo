import { ComponentFixture, TestBed } from '@angular/core/testing';
import { ProspectlistPage } from './prospectlist.page';

describe('ProspectlistPage', () => {
  let component: ProspectlistPage;
  let fixture: ComponentFixture<ProspectlistPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(ProspectlistPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
