import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LhssummaryComponent } from './lhssummary.component';

describe('LhssummaryComponent', () => {
  let component: LhssummaryComponent;
  let fixture: ComponentFixture<LhssummaryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LhssummaryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LhssummaryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
