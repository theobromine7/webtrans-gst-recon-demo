import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PodforwardinglistComponent } from './podforwardinglist.component';

describe('PodforwardinglistComponent', () => {
  let component: PodforwardinglistComponent;
  let fixture: ComponentFixture<PodforwardinglistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PodforwardinglistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PodforwardinglistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
