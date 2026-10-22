import { ComponentFixture, TestBed } from '@angular/core/testing';

import { RepairReceiveEntryComponent } from './repair-receive-entry.component';

describe('RepairReceiveEntryComponent', () => {
  let component: RepairReceiveEntryComponent;
  let fixture: ComponentFixture<RepairReceiveEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ RepairReceiveEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(RepairReceiveEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
