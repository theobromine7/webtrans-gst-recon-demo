import { ComponentFixture, TestBed } from '@angular/core/testing';

import { MathadiContractListComponent } from './mathadi-contract-list.component';

describe('MathadiContractListComponent', () => {
  let component: MathadiContractListComponent;
  let fixture: ComponentFixture<MathadiContractListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ MathadiContractListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(MathadiContractListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
