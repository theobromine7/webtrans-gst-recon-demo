import { ComponentFixture, TestBed } from '@angular/core/testing';

import { AssetAllocationViewlistComponent } from './asset-allocation-viewlist.component';

describe('AssetAllocationViewlistComponent', () => {
  let component: AssetAllocationViewlistComponent;
  let fixture: ComponentFixture<AssetAllocationViewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ AssetAllocationViewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(AssetAllocationViewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
