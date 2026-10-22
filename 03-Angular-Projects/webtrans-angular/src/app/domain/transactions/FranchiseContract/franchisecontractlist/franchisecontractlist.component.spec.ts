import { ComponentFixture, TestBed } from '@angular/core/testing';

import { FranchisecontractlistComponent } from './franchisecontractlist.component';

describe('FranchisecontractlistComponent', () => {
  let component: FranchisecontractlistComponent;
  let fixture: ComponentFixture<FranchisecontractlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ FranchisecontractlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(FranchisecontractlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
