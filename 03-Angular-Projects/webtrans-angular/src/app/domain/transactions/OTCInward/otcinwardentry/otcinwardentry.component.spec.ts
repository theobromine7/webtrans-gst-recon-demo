import { ComponentFixture, TestBed } from '@angular/core/testing';

import { OTCinwardentryComponent } from './otcinwardentry.component';

describe('OTCinwardentryComponent', () => {
  let component: OTCinwardentryComponent;
  let fixture: ComponentFixture<OTCinwardentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ OTCinwardentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(OTCinwardentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
