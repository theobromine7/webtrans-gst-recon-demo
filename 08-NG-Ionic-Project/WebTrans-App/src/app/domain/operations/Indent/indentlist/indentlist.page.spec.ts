import { ComponentFixture, TestBed } from '@angular/core/testing';
import { IndentlistPage } from './indentlist.page';

describe('IndentlistPage', () => {
  let component: IndentlistPage;
  let fixture: ComponentFixture<IndentlistPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(IndentlistPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
