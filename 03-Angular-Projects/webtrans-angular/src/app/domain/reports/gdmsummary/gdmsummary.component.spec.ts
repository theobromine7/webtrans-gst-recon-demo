import { ComponentFixture, TestBed } from '@angular/core/testing';

import { GdmsummaryComponent } from './gdmsummary.component';

describe('GdmsummaryComponent', () => {
  let component: GdmsummaryComponent;
  let fixture: ComponentFixture<GdmsummaryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ GdmsummaryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(GdmsummaryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
