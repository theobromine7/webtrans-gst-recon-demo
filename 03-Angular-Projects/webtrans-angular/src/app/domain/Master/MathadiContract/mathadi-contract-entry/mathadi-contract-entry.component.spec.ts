import { ComponentFixture, TestBed } from '@angular/core/testing';

import { MathadiContractEntryComponent } from './mathadi-contract-entry.component';

describe('MathadiContractEntryComponent', () => {
  let component: MathadiContractEntryComponent;
  let fixture: ComponentFixture<MathadiContractEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ MathadiContractEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(MathadiContractEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
