import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LoadingSheetViewListComponent } from './loading-sheet-view-list.component';

describe('LoadingSheetViewListComponent', () => {
  let component: LoadingSheetViewListComponent;
  let fixture: ComponentFixture<LoadingSheetViewListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LoadingSheetViewListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LoadingSheetViewListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
