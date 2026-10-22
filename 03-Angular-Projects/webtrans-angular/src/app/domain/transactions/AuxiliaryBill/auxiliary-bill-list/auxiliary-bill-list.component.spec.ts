import { ComponentFixture, TestBed } from '@angular/core/testing';

import { AuxiliaryBillListComponent } from './auxiliary-bill-list.component';

describe('AuxiliaryBillListComponent', () => {
  let component: AuxiliaryBillListComponent;
  let fixture: ComponentFixture<AuxiliaryBillListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ AuxiliaryBillListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(AuxiliaryBillListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
