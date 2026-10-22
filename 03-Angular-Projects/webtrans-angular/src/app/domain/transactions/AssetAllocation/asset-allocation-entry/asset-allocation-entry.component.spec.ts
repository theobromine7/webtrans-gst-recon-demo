import { ComponentFixture, TestBed } from '@angular/core/testing';

import { AssetAllocationEntryComponent } from './asset-allocation-entry.component';

describe('AssetAllocationEntryComponent', () => {
  let component: AssetAllocationEntryComponent;
  let fixture: ComponentFixture<AssetAllocationEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ AssetAllocationEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(AssetAllocationEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
