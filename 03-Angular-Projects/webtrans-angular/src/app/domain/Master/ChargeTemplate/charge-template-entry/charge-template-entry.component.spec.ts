import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ChargeTemplateEntryComponent } from './charge-template-entry.component';

describe('ChargeTemplateEntryComponent', () => {
  let component: ChargeTemplateEntryComponent;
  let fixture: ComponentFixture<ChargeTemplateEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ChargeTemplateEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ChargeTemplateEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
