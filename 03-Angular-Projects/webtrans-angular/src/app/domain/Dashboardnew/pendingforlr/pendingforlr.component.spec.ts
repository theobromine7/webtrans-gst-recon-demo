import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PendingforlrComponent } from './pendingforlr.component';

describe('PendingforlrComponent', () => {
  let component: PendingforlrComponent;
  let fixture: ComponentFixture<PendingforlrComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PendingforlrComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PendingforlrComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
