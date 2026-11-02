import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LrChargesGstreportComponent } from './lr-charges-gstreport.component';

describe('LrChargesGstreportComponent', () => {
  let component: LrChargesGstreportComponent;
  let fixture: ComponentFixture<LrChargesGstreportComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LrChargesGstreportComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LrChargesGstreportComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
