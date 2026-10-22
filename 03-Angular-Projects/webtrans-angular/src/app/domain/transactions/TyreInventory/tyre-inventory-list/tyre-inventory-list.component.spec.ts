import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TyreInventoryListComponent } from './tyre-inventory-list.component';

describe('TyreInventoryListComponent', () => {
  let component: TyreInventoryListComponent;
  let fixture: ComponentFixture<TyreInventoryListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ TyreInventoryListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(TyreInventoryListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
