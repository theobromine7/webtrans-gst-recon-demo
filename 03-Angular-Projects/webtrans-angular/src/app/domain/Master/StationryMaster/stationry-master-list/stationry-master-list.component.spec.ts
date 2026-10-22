import { ComponentFixture, TestBed } from '@angular/core/testing';

import { StationryMasterListComponent } from './stationry-master-list.component';

describe('StationryMasterListComponent', () => {
  let component: StationryMasterListComponent;
  let fixture: ComponentFixture<StationryMasterListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ StationryMasterListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(StationryMasterListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
