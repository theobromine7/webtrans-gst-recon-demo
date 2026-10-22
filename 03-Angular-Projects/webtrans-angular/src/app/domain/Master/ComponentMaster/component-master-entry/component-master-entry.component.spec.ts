import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ComponentMasterEntryComponent } from './component-master-entry.component';

describe('ComponentMasterEntryComponent', () => {
  let component: ComponentMasterEntryComponent;
  let fixture: ComponentFixture<ComponentMasterEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ComponentMasterEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ComponentMasterEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
