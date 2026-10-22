import { ComponentFixture, TestBed } from '@angular/core/testing';

import { TdsEntryComponent } from './tds-entry.component';

describe('TdsEntryComponent', () => {
  let component: TdsEntryComponent;
  let fixture: ComponentFixture<TdsEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ TdsEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(TdsEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
