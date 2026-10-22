import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ReportManagerViewListComponent } from './report-manager-view-list.component';

describe('ReportManagerViewListComponent', () => {
  let component: ReportManagerViewListComponent;
  let fixture: ComponentFixture<ReportManagerViewListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ReportManagerViewListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ReportManagerViewListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
