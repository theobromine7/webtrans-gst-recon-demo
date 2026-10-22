import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TDSNatureEntryComponent } from './tdsnature-entry.component';

describe('TDSNatureEntryComponent', () => {
  let component: TDSNatureEntryComponent;
  let fixture: ComponentFixture<TDSNatureEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ TDSNatureEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(TDSNatureEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
