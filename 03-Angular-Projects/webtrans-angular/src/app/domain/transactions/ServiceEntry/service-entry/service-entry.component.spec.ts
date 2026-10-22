import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ServiceEntryComponent } from './service-entry.component';

describe('ServiceEntryComponent', () => {
  let component: ServiceEntryComponent;
  let fixture: ComponentFixture<ServiceEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ServiceEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ServiceEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
