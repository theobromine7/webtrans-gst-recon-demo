import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LoadingSheetEntryComponent } from './loading-sheet-entry.component';

describe('LoadingSheetEntryComponent', () => {
  let component: LoadingSheetEntryComponent;
  let fixture: ComponentFixture<LoadingSheetEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LoadingSheetEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LoadingSheetEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
