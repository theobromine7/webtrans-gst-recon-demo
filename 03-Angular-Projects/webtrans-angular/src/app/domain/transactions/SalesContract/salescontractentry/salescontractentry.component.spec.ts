import { ComponentFixture, TestBed } from '@angular/core/testing';

import { SalescontractentryComponent } from './salescontractentry.component';

describe('SalescontractentryComponent', () => {
  let component: SalescontractentryComponent;
  let fixture: ComponentFixture<SalescontractentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ SalescontractentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(SalescontractentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
