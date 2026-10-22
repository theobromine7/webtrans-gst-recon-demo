import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PodEntryComponent } from './pod-entry.component';

describe('PodEntryComponent', () => {
  let component: PodEntryComponent;
  let fixture: ComponentFixture<PodEntryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PodEntryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PodEntryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
