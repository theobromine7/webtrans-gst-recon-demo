import { ComponentFixture, TestBed } from '@angular/core/testing';
import { ShortGCListPage } from './short-gclist.page';

describe('ShortGCListPage', () => {
  let component: ShortGCListPage;
  let fixture: ComponentFixture<ShortGCListPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(ShortGCListPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
