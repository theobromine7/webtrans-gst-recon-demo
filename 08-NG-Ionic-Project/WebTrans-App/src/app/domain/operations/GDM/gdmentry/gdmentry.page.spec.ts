import { ComponentFixture, TestBed } from '@angular/core/testing';
import { GdmentryPage } from './gdmentry.page';

describe('GdmentryPage', () => {
  let component: GdmentryPage;
  let fixture: ComponentFixture<GdmentryPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(GdmentryPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
