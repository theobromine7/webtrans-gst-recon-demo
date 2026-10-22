import { ComponentFixture, TestBed } from '@angular/core/testing';

import { CostCategoryrEntryComponent } from './cost-categoryr-entry.component';

describe('CostCategoryrEntryComponent', () => {
  let component: CostCategoryrEntryComponent;
  let fixture: ComponentFixture<CostCategoryrEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ CostCategoryrEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(CostCategoryrEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
