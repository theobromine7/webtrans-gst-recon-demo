import { ComponentFixture, TestBed } from '@angular/core/testing';

import { AssetRepairViewListComponent } from './asset-repair-view-list.component';

describe('AssetRepairViewListComponent', () => {
  let component: AssetRepairViewListComponent;
  let fixture: ComponentFixture<AssetRepairViewListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ AssetRepairViewListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(AssetRepairViewListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
