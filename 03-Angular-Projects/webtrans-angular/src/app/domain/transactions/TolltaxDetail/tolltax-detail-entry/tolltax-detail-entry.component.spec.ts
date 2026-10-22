import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TolltaxdetailentryComponent } from './tolltax-detail-entry.component';

describe('TolltaxDetailEntryComponent', () => {
  let component: TolltaxdetailentryComponent;
  let fixture: ComponentFixture<TolltaxdetailentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [TolltaxdetailentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(TolltaxdetailentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
