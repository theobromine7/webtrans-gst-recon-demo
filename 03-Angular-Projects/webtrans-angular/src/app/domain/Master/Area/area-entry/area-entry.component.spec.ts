import { ComponentFixture, TestBed } from '@angular/core/testing';

import { AreaEntryComponent } from './area-entry.component';

describe('AreaEntryComponent', () => {
  let component: AreaEntryComponent;
  let fixture: ComponentFixture<AreaEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ AreaEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(AreaEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
