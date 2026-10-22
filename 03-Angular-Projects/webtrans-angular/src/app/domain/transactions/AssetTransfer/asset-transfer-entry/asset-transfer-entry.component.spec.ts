import { ComponentFixture, TestBed } from '@angular/core/testing';

import { AssetTransferEntryComponent } from './asset-transfer-entry.component';

describe('AssetTransferEntryComponent', () => {
  let component: AssetTransferEntryComponent;
  let fixture: ComponentFixture<AssetTransferEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ AssetTransferEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(AssetTransferEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
