import { ComponentFixture, TestBed } from '@angular/core/testing';

import { RFQTransEntryComponent } from './rfq-trans-entry.component';

describe('RFQTransEntryComponent', () => {
  let component: RFQTransEntryComponent;
  let fixture: ComponentFixture<RFQTransEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ RFQTransEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(RFQTransEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
