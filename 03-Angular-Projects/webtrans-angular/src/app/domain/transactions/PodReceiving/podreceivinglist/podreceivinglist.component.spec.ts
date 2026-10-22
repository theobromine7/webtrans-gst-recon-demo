import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PodreceivinglistComponent } from './podreceivinglist.component';

describe('PodreceivinglistComponent', () => {
  let component: PodreceivinglistComponent;
  let fixture: ComponentFixture<PodreceivinglistComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PodreceivinglistComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PodreceivinglistComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
