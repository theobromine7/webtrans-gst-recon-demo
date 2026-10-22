import { ComponentFixture, TestBed } from '@angular/core/testing';

import { CostCenterViewlistComponent } from './cost-center-viewlist.component';

describe('CostCenterViewlistComponent', () => {
  let component: CostCenterViewlistComponent;
  let fixture: ComponentFixture<CostCenterViewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ CostCenterViewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(CostCenterViewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
