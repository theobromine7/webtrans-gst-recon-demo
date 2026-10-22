import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ReceivableoutstandingcustomComponent } from './receivableoutstandingcustom.component';

describe('ReceivableoutstandingcustomComponent', () => {
  let component: ReceivableoutstandingcustomComponent;
  let fixture: ComponentFixture<ReceivableoutstandingcustomComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ReceivableoutstandingcustomComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ReceivableoutstandingcustomComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
