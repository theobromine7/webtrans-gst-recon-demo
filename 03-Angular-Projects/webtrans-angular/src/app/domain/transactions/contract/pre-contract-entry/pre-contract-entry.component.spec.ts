import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PreContractEntryComponent } from './pre-contract-entry.component';

describe('PreContractEntryComponent', () => {
  let component: PreContractEntryComponent;
  let fixture: ComponentFixture<PreContractEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PreContractEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PreContractEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
