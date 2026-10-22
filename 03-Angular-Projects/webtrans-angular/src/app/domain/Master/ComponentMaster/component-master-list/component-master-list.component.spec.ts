import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ComponentMasterListComponent } from './component-master-list.component';

describe('ComponentMasterListComponent', () => {
  let component: ComponentMasterListComponent;
  let fixture: ComponentFixture<ComponentMasterListComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ComponentMasterListComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ComponentMasterListComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
