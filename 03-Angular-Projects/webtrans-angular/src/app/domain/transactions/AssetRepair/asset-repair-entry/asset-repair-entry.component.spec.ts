import { ComponentFixture, TestBed } from '@angular/core/testing';

import { AssetRepairEntryComponent } from './asset-repair-entry.component';

describe('AssetRepairEntryComponent', () => {
  let component: AssetRepairEntryComponent;
  let fixture: ComponentFixture<AssetRepairEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ AssetRepairEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(AssetRepairEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
