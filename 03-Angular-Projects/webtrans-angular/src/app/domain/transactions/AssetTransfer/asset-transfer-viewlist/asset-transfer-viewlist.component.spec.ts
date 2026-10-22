
import { ComponentFixture, TestBed } from '@angular/core/testing';

import { AssetTransferViewlistComponent } from './asset-transfer-viewlist.component';

describe('AssetTransferViewlistComponent', () => {
  let component: AssetTransferViewlistComponent;
  let fixture: ComponentFixture<AssetTransferViewlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ AssetTransferViewlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(AssetTransferViewlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
