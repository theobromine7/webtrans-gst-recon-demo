import { ComponentFixture, TestBed } from '@angular/core/testing';

import { PendingformanifestComponent } from './pendingformanifest.component';

describe('PendingformanifestComponent', () => {
  let component: PendingformanifestComponent;
  let fixture: ComponentFixture<PendingformanifestComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [ PendingformanifestComponent ]
    })
    .compileComponents();
  });

  beforeEach(() => {
    fixture = TestBed.createComponent(PendingformanifestComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});
