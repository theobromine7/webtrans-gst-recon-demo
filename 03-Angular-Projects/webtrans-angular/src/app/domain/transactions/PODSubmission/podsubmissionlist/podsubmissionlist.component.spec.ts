import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PodsubmissionlistComponent } from './podsubmissionlist.component';

describe('PodsubmissionlistComponent', () => {
  let component: PodsubmissionlistComponent;
  let fixture: ComponentFixture<PodsubmissionlistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PodsubmissionlistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PodsubmissionlistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
