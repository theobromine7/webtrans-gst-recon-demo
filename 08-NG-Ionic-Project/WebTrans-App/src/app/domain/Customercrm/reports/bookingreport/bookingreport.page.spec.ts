import { ComponentFixture, TestBed } from '@angular/core/testing';
import { BookingreportPage } from './bookingreport.page';

describe('BookingreportPage', () => {
  let component: BookingreportPage;
  let fixture: ComponentFixture<BookingreportPage>;

  beforeEach(() => {
    fixture = TestBed.createComponent(BookingreportPage);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
