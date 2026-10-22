import { ComponentFixture, TestBed } from '@angular/core/testing';

import { StationryMasterEntryComponent } from './stationry-master-entry.component';

describe('StationryMasterEntryComponent', () => {
  let component: StationryMasterEntryComponent;
  let fixture: ComponentFixture<StationryMasterEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ StationryMasterEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(StationryMasterEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
