import { ComponentFixture, TestBed } from '@angular/core/testing';
import { GdmviewlistPage } from './gdmviewlist.page';

describe('GdmviewlistPage', () => {
  let component: GdmviewlistPage;
  let fixture: ComponentFixture<GdmviewlistPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(GdmviewlistPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
