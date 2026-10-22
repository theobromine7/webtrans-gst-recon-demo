import { ComponentFixture, TestBed } from '@angular/core/testing';

import { ReceivableoutstandingComponent } from './receivableoutstanding.component';

describe('ReceivableoutstandingComponent', () => {
  let component: ReceivableoutstandingComponent;
  let fixture: ComponentFixture<ReceivableoutstandingComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ ReceivableoutstandingComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(ReceivableoutstandingComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
