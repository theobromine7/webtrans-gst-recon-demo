import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TyreInventoryEntryComponent } from './tyre-inventory-entry.component';

describe('TyreInventoryEntryComponent', () => {
  let component: TyreInventoryEntryComponent;
  let fixture: ComponentFixture<TyreInventoryEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ TyreInventoryEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(TyreInventoryEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
