import { ComponentFixture, TestBed } from '@angular/core/testing';

import { CityentryComponent } from './cityentry.component';

describe('CityentryComponent', () => {
  let component: CityentryComponent;
  let fixture: ComponentFixture<CityentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ CityentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(CityentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
