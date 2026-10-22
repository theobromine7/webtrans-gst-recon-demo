import { ComponentFixture, TestBed } from '@angular/core/testing';

import { LrtransactionhistoryComponent } from './lrtransactionhistory.component';

describe('LrtransactionhistoryComponent', () => {
  let component: LrtransactionhistoryComponent;
  let fixture: ComponentFixture<LrtransactionhistoryComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ LrtransactionhistoryComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(LrtransactionhistoryComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
