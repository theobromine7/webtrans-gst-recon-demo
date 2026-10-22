import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PendingforunloadingComponent } from './pendingforunloading.component';

describe('PendingforunloadingComponent', () => {
  let component: PendingforunloadingComponent;
  let fixture: ComponentFixture<PendingforunloadingComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PendingforunloadingComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PendingforunloadingComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
