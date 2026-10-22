import { ComponentFixture, TestBed } from '@angular/core/testing';

import { FranchisecontractentryComponent } from './franchisecontractentry.component';

describe('FranchisecontractentryComponent', () => {
  let component: FranchisecontractentryComponent;
  let fixture: ComponentFixture<FranchisecontractentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ FranchisecontractentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(FranchisecontractentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
