import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LedgersEntryComponent } from './ledgers-entry.component';

describe('LedgersEntryComponent', () => {
  let component: LedgersEntryComponent;
  let fixture: ComponentFixture<LedgersEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LedgersEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LedgersEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
