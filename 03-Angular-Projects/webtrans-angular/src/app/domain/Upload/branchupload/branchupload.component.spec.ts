import { ComponentFixture, TestBed } from '@angular/core/testing';

import { BranchuploadComponent } from './branchupload.component';

describe('BranchuploadComponent', () => {
  let component: BranchuploadComponent;
  let fixture: ComponentFixture<BranchuploadComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ BranchuploadComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(BranchuploadComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
