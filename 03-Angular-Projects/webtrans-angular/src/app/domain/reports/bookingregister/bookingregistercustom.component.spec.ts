import { ComponentFixture, TestBed } from '@angular/core/testing';

import { BookingregistercustomComponent } from './bookingregistercustom.component';

describe('BookingregistercustomComponent', () => {
  let component: BookingregistercustomComponent;
  let fixture: ComponentFixture<BookingregistercustomComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ BookingregistercustomComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(BookingregistercustomComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
