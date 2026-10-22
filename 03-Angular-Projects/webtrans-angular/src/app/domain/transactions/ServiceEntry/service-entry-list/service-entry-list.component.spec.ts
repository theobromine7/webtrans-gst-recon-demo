import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ServiceEntryListComponent } from './service-entry-list.component';

describe('ServiceEntryListComponent', () => {
  let component: ServiceEntryListComponent;
  let fixture: ComponentFixture<ServiceEntryListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ServiceEntryListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ServiceEntryListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
