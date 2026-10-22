import { ComponentFixture, TestBed } from '@angular/core/testing';

import { RFQEntryComponent } from './rfq-entry.component';

describe('RFQEntryComponent', () => {
  let component: RFQEntryComponent;
  let fixture: ComponentFixture<RFQEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ RFQEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(RFQEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
