import { ComponentFixture, TestBed } from '@angular/core/testing';

import { BranchentryComponent } from './branchentry.component';

describe('BranchentryComponent', () => {
  let component: BranchentryComponent;
  let fixture: ComponentFixture<BranchentryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ BranchentryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(BranchentryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
