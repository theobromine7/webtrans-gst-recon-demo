import { ComponentFixture, TestBed } from '@angular/core/testing';

import { GstrnccreportComponent } from './gstrnccreport.component';

describe('GstrnccreportComponent', () => {
  let component: GstrnccreportComponent;
  let fixture: ComponentFixture<GstrnccreportComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ GstrnccreportComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(GstrnccreportComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
