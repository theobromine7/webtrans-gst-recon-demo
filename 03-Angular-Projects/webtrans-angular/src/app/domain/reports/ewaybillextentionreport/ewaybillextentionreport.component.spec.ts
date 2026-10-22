import { ComponentFixture, TestBed } from '@angular/core/testing';

import { EwaybillextentionreportComponent } from './ewaybillextentionreport.component';

describe('EwaybillextentionreportComponent', () => {
  let component: EwaybillextentionreportComponent;
  let fixture: ComponentFixture<EwaybillextentionreportComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ EwaybillextentionreportComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(EwaybillextentionreportComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
