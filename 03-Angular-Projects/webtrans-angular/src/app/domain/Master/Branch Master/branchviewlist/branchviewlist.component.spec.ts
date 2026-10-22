import { ComponentFixture, TestBed } from '@angular/core/testing';

import { BranchviewlistComponent } from './branchviewlist.component';

describe('BranchviewlistComponent', () => {
  let component: BranchviewlistComponent;
  let fixture: ComponentFixture<BranchviewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ BranchviewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(BranchviewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
