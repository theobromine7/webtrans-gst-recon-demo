import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PendingforlastmileComponent } from './pendingforlastmile.component';

describe('PendingforlastmileComponent', () => {
  let component: PendingforlastmileComponent;
  let fixture: ComponentFixture<PendingforlastmileComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PendingforlastmileComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PendingforlastmileComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
