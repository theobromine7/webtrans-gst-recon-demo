import { ComponentFixture, TestBed } from '@angular/core/testing';

import { GstrreportComponent } from './gstrreport.component';

describe('GstrreportComponent', () => {
  let component: GstrreportComponent;
  let fixture: ComponentFixture<GstrreportComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ GstrreportComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(GstrreportComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
